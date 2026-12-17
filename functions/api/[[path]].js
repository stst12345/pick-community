// ⚖️ 픽! 결정소 — Cloudflare Pages Functions API (D1)
// 라우트: /api/*  (functions/api/[[path]].js)
// 로컬 검증은 local_server.py(SQLite)의 동일 계약 구현으로 수행한다.

const SITE_URL = 'https://pick.1yeol.com';
const ADSENSE_CLIENT = 'ca-pub-3132562341790872';
const CATEGORY_LABELS = {
  shopping: '🛒 쇼핑·가전',
  subscription: '💳 구독·요금제',
  living: '🏠 자취·공간',
  gift: '🎁 선물·진로',
  relations: '💞 연애·친구·가족',
};
const CATEGORY_KEYS = Object.keys(CATEGORY_LABELS);
const REASONS = ['spam', 'abuse', 'false', 'other'];
const BAD_WORDS = [
  '시발', '씨발', '병신', '개새끼', '꺼져', '좆', '미친년', '미친놈',
  'fuck', 'shit', 'bitch', '카지노', '바카라', '토토사이트', '도박사이트',
  '불법대출', '성인광고', '비아그라',
];
const BAD_PATTERNS = [
  /https?:\/\//i,
  /www\./i,
  /t\.me\//i,
  /open\.kakao\.com/i,
  /(카톡|텔레그램|오픈채팅)\s*(문의|주소|아이디)/i,
];
const VOTER_RE = /^[A-Za-z0-9_-]{8,64}$/;
const PASSWORD_RE = /^\d{4}$/;

const JSON_HEADERS = {
  'Content-Type': 'application/json; charset=utf-8',
  'Cache-Control': 'no-store',
  'X-Content-Type-Options': 'nosniff',
  'Referrer-Policy': 'strict-origin-when-cross-origin',
};

const QUESTION_SELECT = `
SELECT q.*,
  (SELECT COUNT(*) FROM votes v WHERE v.question_id = q.id AND v.choice = 'A') AS votes_a,
  (SELECT COUNT(*) FROM votes v WHERE v.question_id = q.id AND v.choice = 'B') AS votes_b,
  (SELECT COUNT(*) FROM votes v WHERE v.question_id = q.id) AS total_votes,
  (SELECT COUNT(*) FROM comments c WHERE c.question_id = q.id AND c.is_hidden = 0) AS comment_count
FROM questions q
`;

function json(data, status = 200) {
  return new Response(JSON.stringify(data), { status, headers: JSON_HEADERS });
}

function jsonError(status, code, message, extra = {}) {
  return json({ ok: false, error: code, message, ...extra }, status);
}

function pct(votesA, votesB) {
  const total = votesA + votesB;
  if (total <= 0) return [50, 50];
  const a = Math.round((votesA * 100) / total);
  return [a, 100 - a];
}

function categoryLabel(key) {
  return CATEGORY_LABELS[key] || key;
}

function commentJson(row) {
  return {
    id: row.id,
    questionId: row.question_id,
    choice: row.choice,
    body: row.body,
    authorNick: row.author_nick,
    likes: Number(row.likes),
    createdAt: row.created_at,
  };
}

function finalJson(row) {
  if (!row) return null;
  return {
    choice: row.choice,
    body: row.body,
    createdAt: row.created_at,
    updatedAt: row.updated_at,
  };
}

function utcNow() {
  return new Date().toISOString();
}

function utcIsoBefore(seconds) {
  return new Date(Date.now() - seconds * 1000).toISOString();
}

async function dbAll(env, sql, params = []) {
  const stmt = env.DB.prepare(sql);
  const bound = params.length ? stmt.bind(...params) : stmt;
  const result = await bound.all();
  return result.results || [];
}

async function dbFirst(env, sql, params = []) {
  const stmt = env.DB.prepare(sql);
  const bound = params.length ? stmt.bind(...params) : stmt;
  return await bound.first();
}

async function dbRun(env, sql, params = []) {
  const stmt = env.DB.prepare(sql);
  const bound = params.length ? stmt.bind(...params) : stmt;
  return await bound.run();
}

function placeholders(n) {
  return Array.from({ length: n }, () => '?').join(',');
}

async function hashPassword(password, salt) {
  const bytes = new TextEncoder().encode(`${salt}:${password}`);
  const digest = await crypto.subtle.digest('SHA-256', bytes);
  return Array.from(new Uint8Array(digest), (b) => b.toString(16).padStart(2, '0')).join('');
}

function randomSalt() {
  const bytes = crypto.getRandomValues(new Uint8Array(8));
  return Array.from(bytes, (b) => b.toString(16).padStart(2, '0')).join('');
}

function cleanLine(value, maxLen, minLen = 0) {
  if (typeof value !== 'string') return null;
  const text = value.replace(/\s+/g, ' ').trim();
  if (text.length < minLen || text.length > maxLen) return null;
  return text;
}

function cleanMemo(value, maxLen) {
  if (value === null || value === undefined) return '';
  if (typeof value !== 'string') return null;
  let text = value.replace(/\r\n/g, '\n').replace(/\r/g, '\n');
  text = text.split('\n').map((line) => line.replace(/[ \t]+/g, ' ').trim()).join('\n');
  text = text.replace(/\n{3,}/g, '\n\n').trim();
  if (text.length > maxLen) return null;
  return text;
}

function textIsBanned(...values) {
  const joined = values.filter(Boolean).join('\n').toLowerCase();
  if (BAD_WORDS.some((word) => joined.includes(word.toLowerCase()))) return true;
  return BAD_PATTERNS.some((re) => re.test(joined));
}

function validVoter(value) {
  if (typeof value === 'string' && VOTER_RE.test(value.trim())) return value.trim();
  return null;
}

async function clientKey(request, voter) {
  const ip = request.headers.get('CF-Connecting-IP') || 'local';
  const raw = `${ip}|${voter || '-'}`;
  const digest = await crypto.subtle.digest('SHA-256', new TextEncoder().encode(raw));
  return Array.from(new Uint8Array(digest), (b) => b.toString(16).padStart(2, '0')).join('').slice(0, 32);
}

async function checkRate(env, key, action, limit, windowSec) {
  const row = await dbFirst(
    env,
    'SELECT COUNT(*) AS n FROM rate_events WHERE client_key = ? AND action = ? AND created_at >= ?',
    [key, action, utcIsoBefore(windowSec)],
  );
  return Number(row ? row.n : 0) < limit;
}

async function recordRate(env, key, action) {
  await dbRun(env, 'INSERT INTO rate_events (client_key, action, created_at) VALUES (?, ?, ?)', [key, action, utcNow()]);
}

async function checkTurnstile(request, env, body) {
  if (!env.TURNSTILE_SECRET_KEY) return null;
  const token = typeof body.turnstileToken === 'string' ? body.turnstileToken.trim() : '';
  if (!token) return jsonError(400, 'turnstile_failed', '자동 등록 방지 인증을 완료해 주세요.');
  const verifyUrl = env.TURNSTILE_VERIFY_URL || 'https://challenges.cloudflare.com/turnstile/v0/siteverify';
  try {
    const form = new URLSearchParams();
    form.set('secret', env.TURNSTILE_SECRET_KEY);
    form.set('response', token);
    form.set('remoteip', request.headers.get('CF-Connecting-IP') || '');
    const res = await fetch(verifyUrl, { method: 'POST', body: form });
    const data = await res.json();
    if (!data || !data.success) {
      return jsonError(400, 'turnstile_failed', '자동 등록 방지 인증에 실패했어요. 다시 시도해 주세요.');
    }
  } catch (err) {
    return jsonError(503, 'turnstile_unavailable', '자동 등록 방지 확인에 실패했어요. 잠시 후 다시 시도해 주세요.');
  }
  return null;
}

async function passwordMatches(row, password) {
  if (typeof password !== 'string' || !PASSWORD_RE.test(password)) return false;
  if (row.password_hash === 'seed-account-disabled') return false;
  const hash = await hashPassword(password, row.password_salt);
  return hash === row.password_hash;
}

function questionObj(row, myVote = null, finalReview = null, topComments = []) {
  const va = Number(row.votes_a || 0);
  const vb = Number(row.votes_b || 0);
  const [pa, pb] = pct(va, vb);
  return {
    id: Number(row.id),
    question: row.question,
    category: row.category,
    categoryLabel: categoryLabel(row.category),
    optionA: { name: row.option_a_name, detail: row.option_a_detail },
    optionB: { name: row.option_b_name, detail: row.option_b_detail },
    context: row.context,
    createdAt: row.created_at,
    updatedAt: row.updated_at,
    votesA: va,
    votesB: vb,
    totalVotes: va + vb,
    pctA: pa,
    pctB: pb,
    commentCount: Number(row.comment_count || 0),
    myVote,
    finalReview,
    topComments,
  };
}

async function topCommentsMap(env, ids, limit = 2) {
  const map = {};
  ids.forEach((id) => { map[id] = []; });
  if (!ids.length) return map;
  const rows = await dbAll(
    env,
    `SELECT * FROM comments WHERE question_id IN (${placeholders(ids.length)}) AND is_hidden = 0 ORDER BY likes DESC, created_at ASC, id ASC`,
    ids,
  );
  rows.forEach((row) => {
    const bucket = map[row.question_id] || (map[row.question_id] = []);
    if (bucket.length < limit) bucket.push(commentJson(row));
  });
  return map;
}

async function finalMap(env, ids) {
  const map = {};
  if (!ids.length) return map;
  const rows = await dbAll(
    env,
    `SELECT * FROM final_reviews WHERE question_id IN (${placeholders(ids.length)})`,
    ids,
  );
  rows.forEach((row) => { map[row.question_id] = finalJson(row); });
  return map;
}

async function myVotesMap(env, voterId, ids) {
  const map = {};
  if (!voterId || !ids.length) return map;
  const rows = await dbAll(
    env,
    `SELECT question_id, choice FROM votes WHERE voter_key = ? AND question_id IN (${placeholders(ids.length)})`,
    [voterId, ...ids],
  );
  rows.forEach((row) => { map[row.question_id] = row.choice; });
  return map;
}

async function fetchQuestionList(env, category, sort, voterId, limit) {
  let where = "q.status = 'active'";
  const params = [];
  if (category && category !== 'all') {
    where += ' AND q.category = ?';
    params.push(category);
  }
  const order = sort === 'new'
    ? 'q.created_at DESC, q.id DESC'
    : '(total_votes + comment_count * 6) DESC, q.created_at DESC, q.id DESC';
  const lim = Math.max(1, Math.min(Number(limit) || 60, 60));
  const rows = await dbAll(
    env,
    `${QUESTION_SELECT} WHERE ${where} ORDER BY ${order} LIMIT ?`,
    [...params, lim],
  );
  const ids = rows.map((r) => Number(r.id));
  const comments = await topCommentsMap(env, ids, 2);
  const finals = await finalMap(env, ids);
  const mine = await myVotesMap(env, voterId, ids);
  return rows.map((r) => questionObj(
    r,
    mine[r.id] || null,
    finals[r.id] || null,
    comments[r.id] || [],
  ));
}

async function fetchQuestionRow(env, qid) {
  return await dbFirst(env, `${QUESTION_SELECT} WHERE q.id = ? AND q.status = 'active'`, [qid]);
}

async function fetchQuestionDetail(env, qid, voterId) {
  const row = await fetchQuestionRow(env, qid);
  if (!row) return null;
  const comments = await dbAll(
    env,
    'SELECT * FROM comments WHERE question_id = ? AND is_hidden = 0 ORDER BY likes DESC, created_at ASC, id ASC',
    [qid],
  );
  const mine = await myVotesMap(env, voterId, [qid]);
  const finals = await finalMap(env, [qid]);
  const commentsJson = comments.map(commentJson);
  const obj = questionObj(row, mine[qid] || null, finals[qid] || null, commentsJson.slice(0, 2));
  obj.comments = commentsJson;
  return obj;
}

async function voteSummary(env, qid, voterId) {
  const row = await fetchQuestionRow(env, qid);
  const va = Number(row.votes_a || 0);
  const vb = Number(row.votes_b || 0);
  const [pa, pb] = pct(va, vb);
  const comments = await topCommentsMap(env, [qid], 2);
  const finals = await finalMap(env, [qid]);
  const mine = await myVotesMap(env, voterId, [qid]);
  return {
    totalVotes: va + vb,
    votesA: va,
    votesB: vb,
    pctA: pa,
    pctB: pb,
    commentCount: Number(row.comment_count || 0),
    topComments: comments[qid] || [],
    finalReview: finals[qid] || null,
    myVote: mine[qid] || null,
  };
}

async function statsObj(env) {
  const row = await dbFirst(
    env,
    `SELECT
      (SELECT COUNT(*) FROM questions WHERE status = 'active') AS question_count,
      (SELECT COUNT(*) FROM votes v JOIN questions q ON q.id = v.question_id WHERE q.status = 'active') AS vote_count,
      (SELECT COUNT(*) FROM comments c JOIN questions q ON q.id = c.question_id WHERE q.status = 'active' AND c.is_hidden = 0) AS comment_count`,
  );
  return {
    questionCount: Number(row.question_count),
    voteCount: Number(row.vote_count),
    commentCount: Number(row.comment_count),
  };
}

function validateQuestionPayload(body) {
  const errors = {};
  const question = cleanLine(body.question, 100, 8);
  if (question === null) errors.question = '질문은 8~100자로 적어 주세요.';
  const category = body.category;
  if (!CATEGORY_KEYS.includes(category)) errors.category = '카테고리를 골라 주세요.';
  const optionAName = cleanLine(body.optionAName, 24, 1);
  if (optionAName === null) errors.optionAName = 'A 선택지 이름을 1~24자로 적어 주세요.';
  const optionBName = cleanLine(body.optionBName, 24, 1);
  if (optionBName === null) errors.optionBName = 'B 선택지 이름을 1~24자로 적어 주세요.';
  const optionADetail = cleanLine(body.optionADetail, 60, 1);
  if (optionADetail === null) errors.optionADetail = 'A 카드에 가격·조건을 한 줄 적어 주세요.';
  const optionBDetail = cleanLine(body.optionBDetail, 60, 1);
  if (optionBDetail === null) errors.optionBDetail = 'B 카드에 가격·조건을 한 줄 적어 주세요.';
  const context = cleanMemo(body.context, 240);
  if (context === null) errors.context = '상황 메모는 240자 이하로 적어 주세요.';
  const password = body.password;
  if (typeof password !== 'string' || !PASSWORD_RE.test(password)) errors.password = '숫자 4자리 비밀번호를 입력해 주세요.';
  if (!Object.keys(errors).length && textIsBanned(question, optionAName, optionADetail, optionBName, optionBDetail, context)) {
    return { code: 'banned_word', errors: { content: '광고·비속어·링크는 등록할 수 없어요.' }, data: null, message: '광고·비속어·링크는 등록할 수 없어요.' };
  }
  if (Object.keys(errors).length) {
    return { code: 'validation', errors, data: null, message: Object.values(errors)[0] };
  }
  return {
    code: 'ok', errors: null, message: '',
    data: { question, category, optionAName, optionADetail, optionBName, optionBDetail, context, password },
  };
}

function validateComment(body) {
  const text = cleanLine(body.body, 120, 2);
  if (text === null) return { code: 'validation', message: '이유는 2~120자로 적어 주세요.' };
  let choice = body.choice;
  if (!['A', 'B', null, undefined, ''].includes(choice)) {
    return { code: 'validation', message: '선택지는 A 또는 B만 가능해요.' };
  }
  choice = choice || null;
  if (textIsBanned(text)) return { code: 'banned_word', message: '광고·비속어·링크는 등록할 수 없어요.' };
  return { code: 'ok', data: { body: text, choice } };
}

function getVoter(request, url, body) {
  return validVoter(request.headers.get('X-Voter-Id'))
    || validVoter(url.searchParams.get('vid'))
    || (body ? validVoter(body.voterId) : null);
}

async function readBody(request) {
  try {
    const text = await request.text();
    if (!text) return { ok: true, data: {} };
    if (text.length > 30000) return { ok: false, response: jsonError(413, 'too_large', '요청이 너무 커요.') };
    const data = JSON.parse(text);
    if (!data || typeof data !== 'object' || Array.isArray(data)) {
      return { ok: false, response: jsonError(400, 'invalid_json', '요청 형식이 올바르지 않아요.') };
    }
    return { ok: true, data };
  } catch (err) {
    return { ok: false, response: jsonError(400, 'invalid_json', '요청 형식이 올바르지 않아요.') };
  }
}

// ───────────────────────────── GET ─────────────────────────────

async function handleGet(request, env, url, path) {
  const voter = getVoter(request, url, null);

  if (path === '/api/health') {
    await dbFirst(env, 'SELECT 1 AS ok');
    return json({ ok: true, db: 'ok', runtime: 'cloudflare-pages-d1' });
  }

  if (path === '/api/config') {
    return json({
      ok: true,
      siteUrl: SITE_URL,
      turnstileEnabled: !!env.TURNSTILE_SECRET_KEY,
      turnstileSiteKey: env.TURNSTILE_SITE_KEY || '',
      adsense: {
        client: ADSENSE_CLIENT,
        enabled: true,
        slots: { top: '4749390953', mid: '9646494416', bottom: '8199670470' },
      },
      categories: CATEGORY_KEYS.map((key) => ({ key, label: CATEGORY_LABELS[key] })),
    });
  }

  if (path === '/api/questions') {
    const category = url.searchParams.get('category') || 'all';
    if (!['all', ...CATEGORY_KEYS].includes(category)) {
      return jsonError(400, 'invalid_category', '없는 카테고리예요.');
    }
    const sort = url.searchParams.get('sort') || 'hot';
    if (!['hot', 'new'].includes(sort)) {
      return jsonError(400, 'invalid_sort', '정렬 기준이 올바르지 않아요.');
    }
    const limit = Number(url.searchParams.get('limit') || 60);
    const questions = await fetchQuestionList(env, category, sort, voter, limit);
    return json({ ok: true, questions, stats: await statsObj(env), category, sort });
  }

  let m = path.match(/^\/api\/questions\/(\d+)$/);
  if (m) {
    const qid = Number(m[1]);
    const question = await fetchQuestionDetail(env, qid, voter);
    if (!question) return jsonError(404, 'not_found', '질문을 찾을 수 없어요. 삭제되었을 수 있어요.');
    return json({ ok: true, question });
  }

  m = path.match(/^\/api\/questions\/(\d+)\/comments$/);
  if (m) {
    const qid = Number(m[1]);
    if (!(await fetchQuestionRow(env, qid))) return jsonError(404, 'not_found', '질문을 찾을 수 없어요.');
    const sort = url.searchParams.get('sort') === 'new' ? 'new' : 'best';
    const order = sort === 'new' ? 'c.created_at DESC, c.id DESC' : 'c.likes DESC, c.created_at ASC, c.id ASC';
    const rows = await dbAll(env, `SELECT c.* FROM comments c WHERE c.question_id = ? AND c.is_hidden = 0 ORDER BY ${order}`, [qid]);
    return json({ ok: true, comments: rows.map(commentJson), commentCount: rows.length });
  }

  return jsonError(404, 'not_found', '없는 API 주소예요.');
}

// ───────────────────────────── 쓰기 핸들러 ─────────────────────────────

async function createQuestion(request, env, url) {
  const parsed = await readBody(request);
  if (!parsed.ok) return parsed.response;
  const body = parsed.data;
  if (body.website) return jsonError(400, 'spam', '등록할 수 없는 요청이에요.');

  const checked = validateQuestionPayload(body);
  if (checked.code !== 'ok') return jsonError(400, checked.code, checked.message, { fields: checked.errors });
  const data = checked.data;

  const voter = getVoter(request, url, body);
  const key = await clientKey(request, voter);
  if (!(await checkRate(env, key, 'question', 3, 600))) {
    return jsonError(429, 'rate_limited', '질문은 10분에 3개까지 올릴 수 있어요. 잠시 후 다시 시도해 주세요.');
  }
  const turnstileError = await checkTurnstile(request, env, body);
  if (turnstileError) return turnstileError;

  const salt = randomSalt();
  const passwordHash = await hashPassword(data.password, salt);
  const now = utcNow();
  const result = await dbRun(
    env,
    `INSERT INTO questions (question, category, option_a_name, option_a_detail, option_b_name, option_b_detail, context, password_hash, password_salt, author_hash, status, created_at, updated_at)
     VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 'active', ?, ?)`,
    [data.question, data.category, data.optionAName, data.optionADetail, data.optionBName, data.optionBDetail, data.context, passwordHash, salt, key, now, now],
  );
  const qid = result.meta && result.meta.last_row_id;
  await recordRate(env, key, 'question');
  const question = await fetchQuestionDetail(env, qid, voter);
  return json({ ok: true, id: Number(qid), question, message: '질문을 올렸어요. 첫 투표를 기다려요!' }, 201);
}

async function updateQuestion(request, env, url, qid) {
  const parsed = await readBody(request);
  if (!parsed.ok) return parsed.response;
  const body = parsed.data;
  if (body.website) return jsonError(400, 'spam', '등록할 수 없는 요청이에요.');
  const row = await fetchQuestionRow(env, qid);
  if (!row) return jsonError(404, 'not_found', '질문을 찾을 수 없어요. 삭제되었을 수 있어요.');
  if (!(await passwordMatches(row, body.password))) return jsonError(403, 'wrong_password', '비밀번호가 맞지 않아요.');

  const checked = validateQuestionPayload(body);
  if (checked.code !== 'ok') return jsonError(400, checked.code, checked.message, { fields: checked.errors });
  const data = checked.data;
  await dbRun(
    env,
    `UPDATE questions SET question=?, category=?, option_a_name=?, option_a_detail=?, option_b_name=?, option_b_detail=?, context=?, updated_at=? WHERE id=?`,
    [data.question, data.category, data.optionAName, data.optionADetail, data.optionBName, data.optionBDetail, data.context, utcNow(), qid],
  );
  const voter = getVoter(request, url, body);
  return json({ ok: true, id: qid, question: await fetchQuestionDetail(env, qid, voter), message: '질문을 수정했어요.' });
}

async function deleteQuestion(request, env, qid) {
  const parsed = await readBody(request);
  if (!parsed.ok) return parsed.response;
  const body = parsed.data;
  const row = await fetchQuestionRow(env, qid);
  if (!row) return jsonError(404, 'not_found', '질문을 찾을 수 없어요. 삭제되었을 수 있어요.');
  if (!(await passwordMatches(row, body.password))) return jsonError(403, 'wrong_password', '비밀번호가 맞지 않아요.');
  await dbRun(env, "UPDATE questions SET status='deleted', updated_at=? WHERE id=?", [utcNow(), qid]);
  return json({ ok: true, deleted: true, message: '질문을 삭제했어요.' });
}

async function verifyQuestionPassword(request, env, qid) {
  const parsed = await readBody(request);
  if (!parsed.ok) return parsed.response;
  const row = await fetchQuestionRow(env, qid);
  if (!row) return jsonError(404, 'not_found', '질문을 찾을 수 없어요. 삭제되었을 수 있어요.');
  if (!(await passwordMatches(row, parsed.data.password))) return jsonError(403, 'wrong_password', '비밀번호가 맞지 않아요.');
  return json({ ok: true, unlocked: true });
}

async function voteQuestion(request, env, url, qid) {
  const parsed = await readBody(request);
  if (!parsed.ok) return parsed.response;
  const body = parsed.data;
  const voter = getVoter(request, url, body);
  if (!voter) return jsonError(400, 'invalid_voter', '투표 식별자를 확인할 수 없어요. 새로고침 후 다시 시도해 주세요.');
  const choice = body.choice;
  if (!['A', 'B'].includes(choice)) return jsonError(400, 'invalid_choice', 'A 또는 B를 선택해 주세요.');
  if (!(await fetchQuestionRow(env, qid))) return jsonError(404, 'not_found', '질문을 찾을 수 없어요. 삭제되었을 수 있어요.');

  const existing = await dbFirst(env, 'SELECT choice FROM votes WHERE question_id = ? AND voter_key = ?', [qid, voter]);
  if (existing) {
    return json({ ok: false, error: 'already_voted', message: '이미 투표했어요. 결과를 보여드릴게요.', ...(await voteSummary(env, qid, voter)) }, 409);
  }
  try {
    await dbRun(env, 'INSERT INTO votes (question_id, choice, voter_key, created_at) VALUES (?, ?, ?, ?)', [qid, choice, voter, utcNow()]);
  } catch (err) {
    if (String(err && err.message).includes('UNIQUE')) {
      return json({ ok: false, error: 'already_voted', message: '이미 투표했어요. 결과를 보여드릴게요.', ...(await voteSummary(env, qid, voter)) }, 409);
    }
    throw err;
  }
  return json({ ok: true, added: true, choice, ...(await voteSummary(env, qid, voter)) }, 201);
}

async function createComment(request, env, url, qid) {
  const parsed = await readBody(request);
  if (!parsed.ok) return parsed.response;
  const body = parsed.data;
  if (body.website) return jsonError(400, 'spam', '등록할 수 없는 요청이에요.');
  const voter = getVoter(request, url, body);
  if (!voter) return jsonError(400, 'invalid_voter', '참여 식별자를 확인할 수 없어요. 새로고침 후 다시 시도해 주세요.');
  const checked = validateComment(body);
  if (checked.code !== 'ok') return jsonError(400, checked.code, checked.message);
  if (!(await fetchQuestionRow(env, qid))) return jsonError(404, 'not_found', '질문을 찾을 수 없어요. 삭제되었을 수 있어요.');

  const key = await clientKey(request, voter);
  if (!(await checkRate(env, key, 'comment', 3, 60))) {
    return jsonError(429, 'rate_limited', '댓글은 1분에 3개까지 쓸 수 있어요. 잠시 후 다시 시도해 주세요.');
  }
  // Turnstile은 질문 작성에 적용하고, 1초 참여 댓글은 금칙어·연속 제한·신고로 막는다.

  const data = checked.data;
  const result = await dbRun(
    env,
    "INSERT INTO comments (question_id, choice, body, author_nick, likes, is_hidden, created_at) VALUES (?, ?, ?, '익명', 0, 0, ?)",
    [qid, data.choice, data.body, utcNow()],
  );
  const cid = result.meta && result.meta.last_row_id;
  await recordRate(env, key, 'comment');
  const row = await dbFirst(env, 'SELECT * FROM comments WHERE id = ?', [cid]);
  const countRow = await dbFirst(env, 'SELECT COUNT(*) AS n FROM comments WHERE question_id = ? AND is_hidden = 0', [qid]);
  return json({ ok: true, comment: commentJson(row), commentCount: Number(countRow.n), message: '이유를 남겼어요!' }, 201);
}

async function likeComment(request, env, url, cid) {
  const parsed = await readBody(request);
  if (!parsed.ok) return parsed.response;
  const voter = getVoter(request, url, parsed.data);
  if (!voter) return jsonError(400, 'invalid_voter', '참여 식별자를 확인할 수 없어요.');
  const row = await dbFirst(
    env,
    'SELECT c.*, q.status AS qstatus FROM comments c JOIN questions q ON q.id = c.question_id WHERE c.id = ? AND c.is_hidden = 0',
    [cid],
  );
  if (!row || row.qstatus !== 'active') return jsonError(404, 'not_found', '댓글을 찾을 수 없어요.');
  try {
    await dbRun(env, 'INSERT INTO comment_likes (comment_id, voter_key, created_at) VALUES (?, ?, ?)', [cid, voter, utcNow()]);
  } catch (err) {
    if (String(err && err.message).includes('UNIQUE') || String(err && err.message).includes('PRIMARY')) {
      return json({ ok: false, error: 'already_liked', message: '이미 공감한 댓글이에요.', likes: Number(row.likes) }, 409);
    }
    throw err;
  }
  await dbRun(env, 'UPDATE comments SET likes = likes + 1 WHERE id = ?', [cid]);
  const updated = await dbFirst(env, 'SELECT likes FROM comments WHERE id = ?', [cid]);
  return json({ ok: true, likes: Number(updated.likes) });
}

async function saveFinal(request, env, qid) {
  const parsed = await readBody(request);
  if (!parsed.ok) return parsed.response;
  const body = parsed.data;
  const row = await fetchQuestionRow(env, qid);
  if (!row) return jsonError(404, 'not_found', '질문을 찾을 수 없어요. 삭제되었을 수 있어요.');
  if (!(await passwordMatches(row, body.password))) return jsonError(403, 'wrong_password', '질문자 비밀번호가 맞지 않아요.');
  if (!['A', 'B'].includes(body.choice)) {
    return jsonError(400, 'validation', '최종 선택을 A 또는 B로 골라 주세요.', { fields: { finalChoice: '최종 선택을 골라 주세요.' } });
  }
  const text = cleanMemo(body.body, 250);
  if (text === null || text.length < 5) {
    return jsonError(400, 'validation', '최종 후기는 5~250자로 적어 주세요.', { fields: { finalBody: '최종 후기는 5~250자로 적어 주세요.' } });
  }
  if (textIsBanned(text)) return jsonError(400, 'banned_word', '광고·비속어·링크는 등록할 수 없어요.');
  const now = utcNow();
  await dbRun(
    env,
    `INSERT INTO final_reviews (question_id, choice, body, created_at, updated_at) VALUES (?, ?, ?, ?, ?)
     ON CONFLICT(question_id) DO UPDATE SET choice = excluded.choice, body = excluded.body, updated_at = excluded.updated_at`,
    [qid, body.choice, text, now, now],
  );
  const final = await dbFirst(env, 'SELECT * FROM final_reviews WHERE question_id = ?', [qid]);
  return json({ ok: true, finalReview: finalJson(final), message: '✅ 최종 후기를 남겼어요!' });
}

async function deleteFinal(request, env, qid) {
  const parsed = await readBody(request);
  if (!parsed.ok) return parsed.response;
  const row = await fetchQuestionRow(env, qid);
  if (!row) return jsonError(404, 'not_found', '질문을 찾을 수 없어요. 삭제되었을 수 있어요.');
  if (!(await passwordMatches(row, parsed.data.password))) return jsonError(403, 'wrong_password', '질문자 비밀번호가 맞지 않아요.');
  await dbRun(env, 'DELETE FROM final_reviews WHERE question_id = ?', [qid]);
  return json({ ok: true, deleted: true, message: '최종 후기를 삭제했어요.' });
}

async function submitReport(request, env, url, qid, cid) {
  const parsed = await readBody(request);
  if (!parsed.ok) return parsed.response;
  const body = parsed.data;
  const voter = getVoter(request, url, body);
  if (!voter) return jsonError(400, 'invalid_voter', '참여 식별자를 확인할 수 없어요.');
  if (!REASONS.includes(body.reason)) return jsonError(400, 'validation', '신고 사유를 골라 주세요.');
  let detail = cleanMemo(body.detail, 200);
  if (detail === null) return jsonError(400, 'validation', '신고 내용은 200자 이하로 적어 주세요.');
  detail = detail || '';
  if (detail && textIsBanned(detail)) return jsonError(400, 'banned_word', '광고·비속어·링크는 입력할 수 없어요.');
  if (!(await fetchQuestionRow(env, qid))) return jsonError(404, 'not_found', '질문을 찾을 수 없어요.');
  if (cid !== null) {
    const crow = await dbFirst(env, 'SELECT id FROM comments WHERE id = ? AND question_id = ? AND is_hidden = 0', [cid, qid]);
    if (!crow) return jsonError(404, 'not_found', '댓글을 찾을 수 없어요.');
  }
  const key = await clientKey(request, voter);
  if (!(await checkRate(env, key, 'report', 5, 600))) return jsonError(429, 'rate_limited', '신고는 10분에 5건까지 접수할 수 있어요.');
  try {
    await dbRun(
      env,
      'INSERT INTO reports (question_id, comment_id, reason, detail, reporter_key, created_at) VALUES (?, ?, ?, ?, ?, ?)',
      [qid, cid, body.reason, detail, voter, utcNow()],
    );
  } catch (err) {
    if (String(err && err.message).includes('UNIQUE')) {
      return json({ ok: false, error: 'already_reported', message: '이미 신고한 내용이에요.' }, 409);
    }
    throw err;
  }
  await recordRate(env, key, 'report');
  return json({ ok: true, message: '신고를 접수했어요. 검토 후 조치할게요.' }, 201);
}

// ───────────────────────────── 관리자(/admin) ─────────────────────────────
// 비밀번호는 Pages production secret ADMIN_PASSWORD 로만 두고,
// 로그인하면 그 값으로 서명한 HttpOnly 세션 쿠키를 발급한다(서버 저장소 없음).

const ADMIN_COOKIE = 'pick_admin';
const ADMIN_SESSION_TTL = 60 * 60 * 12; // 12시간
const REPORT_REASON_LABELS = {
  spam: '광고·스팸',
  abuse: '욕설·비방',
  false: '허위·오해',
  other: '기타',
};

const ADMIN_QUESTION_SELECT = `
SELECT q.*,
  (SELECT COUNT(*) FROM votes v WHERE v.question_id = q.id AND v.choice = 'A') AS votes_a,
  (SELECT COUNT(*) FROM votes v WHERE v.question_id = q.id AND v.choice = 'B') AS votes_b,
  (SELECT COUNT(*) FROM votes v WHERE v.question_id = q.id) AS total_votes,
  (SELECT COUNT(*) FROM comments c WHERE c.question_id = q.id AND c.is_hidden = 0) AS comment_count,
  (SELECT COUNT(*) FROM comments c WHERE c.question_id = q.id AND c.is_hidden = 1) AS hidden_comment_count,
  (SELECT COUNT(*) FROM reports r WHERE r.question_id = q.id AND r.status = 'open') AS open_report_count
FROM questions q
`;

function b64urlEncodeBytes(bytes) {
  let bin = '';
  for (let i = 0; i < bytes.length; i += 1) bin += String.fromCharCode(bytes[i]);
  return btoa(bin).replace(/\+/g, '-').replace(/\//g, '_').replace(/=+$/, '');
}

function b64urlDecodeBytes(text) {
  const s = String(text).replace(/-/g, '+').replace(/_/g, '/');
  const pad = s.length % 4 ? '='.repeat(4 - (s.length % 4)) : '';
  const bin = atob(s + pad);
  const out = new Uint8Array(bin.length);
  for (let i = 0; i < bin.length; i += 1) out[i] = bin.charCodeAt(i);
  return out;
}

function constantTimeEqual(a, b) {
  if (!a || !b || a.length !== b.length) return false;
  let diff = 0;
  for (let i = 0; i < a.length; i += 1) diff |= a[i] ^ b[i];
  return diff === 0;
}

async function adminSessionKey(env) {
  const raw = new TextEncoder().encode(`${env.ADMIN_USERNAME}|${env.ADMIN_PASSWORD}|pick-admin-session-v1`);
  return crypto.subtle.importKey('raw', raw, { name: 'HMAC', hash: 'SHA-256' }, false, ['sign']);
}

async function createAdminToken(env) {
  const now = Math.floor(Date.now() / 1000);
  const payload = b64urlEncodeBytes(new TextEncoder().encode(JSON.stringify({
    v: 1, sub: 'admin', iat: now, exp: now + ADMIN_SESSION_TTL,
  })));
  const sig = await crypto.subtle.sign('HMAC', await adminSessionKey(env), new TextEncoder().encode(payload));
  return `${payload}.${b64urlEncodeBytes(new Uint8Array(sig))}`;
}

async function verifyAdminToken(env, token) {
  if (typeof token !== 'string' || !token) return null;
  const parts = token.split('.');
  if (parts.length !== 2) return null;
  const [payload, sig] = parts;
  let given;
  try {
    given = b64urlDecodeBytes(sig);
  } catch (err) {
    return null;
  }
  const expected = new Uint8Array(
    await crypto.subtle.sign('HMAC', await adminSessionKey(env), new TextEncoder().encode(payload)),
  );
  if (!constantTimeEqual(expected, given)) return null;
  try {
    const data = JSON.parse(new TextDecoder().decode(b64urlDecodeBytes(payload)));
    if (!data || data.sub !== 'admin') return null;
    if (!Number.isFinite(data.exp) || data.exp * 1000 <= Date.now()) return null;
    return data;
  } catch (err) {
    return null;
  }
}

function adminConfigured(env) {
  return typeof env.ADMIN_USERNAME === 'string' && env.ADMIN_USERNAME.trim().length >= 3
    && typeof env.ADMIN_PASSWORD === 'string' && env.ADMIN_PASSWORD.length >= 8;
}

async function adminCredentialsMatch(env, username, password) {
  if (!adminConfigured(env)) return false;
  if (typeof username !== 'string' || typeof password !== 'string') return false;
  const user = username.trim();
  if (!user || !password) return false;
  const enc = new TextEncoder();
  const [u1, u2, p1, p2] = await Promise.all([
    crypto.subtle.digest('SHA-256', enc.encode(`admin-user:${user}`)),
    crypto.subtle.digest('SHA-256', enc.encode(`admin-user:${env.ADMIN_USERNAME.trim()}`)),
    crypto.subtle.digest('SHA-256', enc.encode(`admin-pass:${password}`)),
    crypto.subtle.digest('SHA-256', enc.encode(`admin-pass:${env.ADMIN_PASSWORD}`)),
  ]);
  const userOk = constantTimeEqual(new Uint8Array(u1), new Uint8Array(u2));
  const passOk = constantTimeEqual(new Uint8Array(p1), new Uint8Array(p2));
  return userOk && passOk;
}

function parseCookies(header) {
  const out = {};
  if (!header) return out;
  header.split(';').forEach((part) => {
    const idx = part.indexOf('=');
    if (idx < 0) return;
    const key = part.slice(0, idx).trim();
    if (!key || key in out) return;
    out[key] = part.slice(idx + 1).trim();
  });
  return out;
}

function adminSetCookie(request, token, maxAge) {
  const url = new URL(request.url);
  const secure = url.protocol === 'https:' || request.headers.get('X-Forwarded-Proto') === 'https';
  const parts = [
    `${ADMIN_COOKIE}=${token}`, 'Path=/', 'HttpOnly', 'SameSite=Strict', `Max-Age=${maxAge}`,
  ];
  if (secure) parts.push('Secure');
  return parts.join('; ');
}

async function adminSession(request, env) {
  const token = parseCookies(request.headers.get('Cookie'))[ADMIN_COOKIE];
  return await verifyAdminToken(env, token);
}

function adminQuestionObj(row) {
  return {
    id: Number(row.id),
    question: row.question,
    category: row.category,
    categoryLabel: categoryLabel(row.category),
    optionA: { name: row.option_a_name, detail: row.option_a_detail },
    optionB: { name: row.option_b_name, detail: row.option_b_detail },
    context: row.context,
    status: row.status,
    createdAt: row.created_at,
    updatedAt: row.updated_at,
    votesA: Number(row.votes_a || 0),
    votesB: Number(row.votes_b || 0),
    totalVotes: Number(row.total_votes || 0),
    commentCount: Number(row.comment_count || 0),
    hiddenCommentCount: Number(row.hidden_comment_count || 0),
    openReportCount: Number(row.open_report_count || 0),
  };
}

function adminCommentObj(row) {
  return {
    id: Number(row.id),
    questionId: Number(row.question_id),
    question: row.q_question || '',
    questionStatus: row.q_status || 'active',
    choice: row.choice,
    body: row.body,
    authorNick: row.author_nick,
    likes: Number(row.likes || 0),
    isHidden: Number(row.is_hidden) === 1,
    createdAt: row.created_at,
  };
}

function adminReportObj(row) {
  const isComment = row.comment_id !== null && row.comment_id !== undefined;
  return {
    id: Number(row.id),
    targetType: isComment ? 'comment' : 'question',
    targetLabel: isComment ? '댓글' : '질문',
    questionId: Number(row.question_id),
    commentId: isComment ? Number(row.comment_id) : null,
    reason: row.reason,
    reasonLabel: REPORT_REASON_LABELS[row.reason] || row.reason,
    detail: row.detail || '',
    status: row.status,
    createdAt: row.created_at,
    question: {
      id: Number(row.question_id),
      question: row.q_question || '',
      status: row.q_status || 'active',
      categoryLabel: row.q_category ? categoryLabel(row.q_category) : '',
    },
    comment: isComment
      ? { id: Number(row.comment_id), body: row.c_body || '', isHidden: Number(row.c_hidden) === 1 }
      : null,
    reportCount: Number(row.same_target_open || 0),
  };
}

function likeTerm(value) {
  return `%${String(value).replace(/[\\%_]/g, (m) => `\\${m}`)}%`;
}

async function adminLogin(request, env, url) {
  if (!adminConfigured(env)) {
    return jsonError(503, 'admin_not_configured', '관리자 계정(아이디·비밀번호)이 아직 설정되지 않았어요.');
  }
  const parsed = await readBody(request);
  if (!parsed.ok) return parsed.response;
  const username = parsed.data.username;
  const password = parsed.data.password;
  if (typeof username !== 'string' || !username.trim() || typeof password !== 'string' || !password) {
    return jsonError(400, 'validation', '아이디와 비밀번호를 모두 입력해 주세요.');
  }
  const key = await clientKey(request, 'admin-login');
  if (!(await checkRate(env, key, 'admin_login', 10, 600))) {
    return jsonError(429, 'rate_limited', '로그인 시도가 너무 많아요. 10분 뒤에 다시 시도해 주세요.');
  }
  if (!(await adminCredentialsMatch(env, username, password))) {
    await recordRate(env, key, 'admin_login');
    return jsonError(401, 'wrong_credentials', '아이디 또는 비밀번호가 맞지 않아요.');
  }
  const token = await createAdminToken(env);
  const res = json({ ok: true, authenticated: true, message: '로그인했어요.' });
  res.headers.set('Set-Cookie', adminSetCookie(request, token, ADMIN_SESSION_TTL));
  return res;
}

async function adminLogout(request) {
  const res = json({ ok: true, authenticated: false, message: '로그아웃했어요.' });
  res.headers.set('Set-Cookie', adminSetCookie(request, '', 0));
  return res;
}

async function adminOverview(env) {
  const row = await dbFirst(
    env,
    `SELECT
      (SELECT COUNT(*) FROM questions) AS question_count,
      (SELECT COUNT(*) FROM questions WHERE status = 'active') AS active_count,
      (SELECT COUNT(*) FROM questions WHERE status = 'hidden') AS hidden_count,
      (SELECT COUNT(*) FROM questions WHERE status = 'deleted') AS deleted_count,
      (SELECT COUNT(*) FROM votes v JOIN questions q ON q.id = v.question_id WHERE q.status = 'active') AS vote_count,
      (SELECT COUNT(*) FROM comments c JOIN questions q ON q.id = c.question_id WHERE c.is_hidden = 0 AND q.status = 'active') AS comment_count,
      (SELECT COUNT(*) FROM comments WHERE is_hidden = 1) AS hidden_comment_count,
      (SELECT COUNT(*) FROM reports WHERE status = 'open') AS open_report_count,
      (SELECT COUNT(*) FROM reports WHERE status IN ('resolved', 'dismissed')) AS done_report_count,
      (SELECT COUNT(*) FROM reports) AS report_count,
      (SELECT COUNT(*) FROM final_reviews) AS final_count`,
  );
  return {
    questionCount: Number(row.question_count),
    activeQuestionCount: Number(row.active_count),
    hiddenQuestionCount: Number(row.hidden_count),
    deletedQuestionCount: Number(row.deleted_count),
    voteCount: Number(row.vote_count),
    commentCount: Number(row.comment_count),
    hiddenCommentCount: Number(row.hidden_comment_count),
    openReportCount: Number(row.open_report_count),
    doneReportCount: Number(row.done_report_count),
    reportCount: Number(row.report_count),
    finalCount: Number(row.final_count),
  };
}

async function adminReports(env, url) {
  const status = url.searchParams.get('status') || 'open';
  const allowed = ['open', 'resolved', 'all', 'dismissed'];
  if (!allowed.includes(status)) {
    return jsonError(400, 'invalid_status', '신고 상태 필터가 올바르지 않아요.');
  }
  let where = '1 = 1';
  if (status === 'open') where = "r.status = 'open'";
  if (status === 'resolved') where = "r.status IN ('resolved', 'dismissed')";
  if (status === 'dismissed') where = "r.status = 'dismissed'";
  const limit = Math.max(1, Math.min(Number(url.searchParams.get('limit')) || 100, 200));
  const rows = await dbAll(
    env,
    `SELECT r.*, q.question AS q_question, q.status AS q_status, q.category AS q_category,
       c.body AS c_body, c.is_hidden AS c_hidden,
       (SELECT COUNT(*) FROM reports r2 WHERE r2.status = 'open'
          AND r2.question_id = r.question_id
          AND COALESCE(r2.comment_id, 0) = COALESCE(r.comment_id, 0)) AS same_target_open
     FROM reports r
     JOIN questions q ON q.id = r.question_id
     LEFT JOIN comments c ON c.id = r.comment_id
     WHERE ${where}
     ORDER BY r.created_at DESC, r.id DESC
     LIMIT ?`,
    [limit],
  );
  const counts = await dbFirst(
    env,
    `SELECT
      (SELECT COUNT(*) FROM reports WHERE status = 'open') AS open_count,
      (SELECT COUNT(*) FROM reports WHERE status IN ('resolved', 'dismissed')) AS done_count,
      (SELECT COUNT(*) FROM reports) AS total_count`,
  );
  return {
    status,
    reports: rows.map(adminReportObj),
    counts: {
      open: Number(counts.open_count),
      resolved: Number(counts.done_count),
      all: Number(counts.total_count),
    },
  };
}

async function resolveReport(request, env, rid) {
  const parsed = await readBody(request);
  if (!parsed.ok) return parsed.response;
  const action = parsed.data.action || 'dismiss';
  if (!['dismiss', 'hide', 'delete'].includes(action)) {
    return jsonError(400, 'invalid_action', '처리 방식을 고를 수 없어요.');
  }
  const report = await dbFirst(env, 'SELECT * FROM reports WHERE id = ?', [rid]);
  if (!report) return jsonError(404, 'not_found', '신고를 찾을 수 없어요.');
  const isComment = report.comment_id !== null && report.comment_id !== undefined;
  const now = utcNow();
  if (action === 'hide') {
    if (isComment) {
      await dbRun(env, 'UPDATE comments SET is_hidden = 1 WHERE id = ?', [report.comment_id]);
    } else {
      await dbRun(env, "UPDATE questions SET status = 'hidden', updated_at = ? WHERE id = ?", [now, report.question_id]);
    }
  }
  if (action === 'delete') {
    if (isComment) {
      await dbRun(env, 'DELETE FROM comments WHERE id = ?', [report.comment_id]);
    } else {
      await dbRun(env, "UPDATE questions SET status = 'deleted', updated_at = ? WHERE id = ?", [now, report.question_id]);
    }
  }
  const nextStatus = action === 'dismiss' ? 'dismissed' : 'resolved';
  await dbRun(env, 'UPDATE reports SET status = ? WHERE id = ?', [nextStatus, rid]);
  if (action !== 'dismiss') {
    // 같은 대상을 가리키는 다른 미처리 신고도 함께 정리한다.
    await dbRun(
      env,
      `UPDATE reports SET status = 'resolved'
       WHERE status = 'open' AND question_id = ? AND COALESCE(comment_id, 0) = COALESCE(?, 0)`,
      [report.question_id, isComment ? report.comment_id : null],
    );
  }
  const messages = {
    dismiss: '신고를 무시하고 닫았어요.',
    hide: isComment ? '댓글을 숨기고 신고를 처리했어요.' : '질문을 숨기고 신고를 처리했어요.',
    delete: isComment ? '댓글을 삭제하고 신고를 처리했어요.' : '질문을 삭제하고 신고를 처리했어요.',
  };
  return json({ ok: true, resolved: true, action, status: nextStatus, message: messages[action] });
}

async function adminQuestions(env, url) {
  const status = url.searchParams.get('status') || 'all';
  if (!['all', 'active', 'hidden', 'deleted'].includes(status)) {
    return jsonError(400, 'invalid_status', '질문 상태 필터가 올바르지 않아요.');
  }
  const search = cleanLine(url.searchParams.get('search') || '', 60) || '';
  const params = [];
  let where = '1 = 1';
  if (status !== 'all') {
    where += ' AND q.status = ?';
    params.push(status);
  }
  if (search) {
    where += " AND (q.question LIKE ? ESCAPE '\\' OR q.option_a_name LIKE ? ESCAPE '\\' OR q.option_b_name LIKE ? ESCAPE '\\' OR q.context LIKE ? ESCAPE '\\')";
    const term = likeTerm(search);
    params.push(term, term, term, term);
  }
  const limit = Math.max(1, Math.min(Number(url.searchParams.get('limit')) || 60, 200));
  const rows = await dbAll(
    env,
    `${ADMIN_QUESTION_SELECT} WHERE ${where} ORDER BY q.created_at DESC, q.id DESC LIMIT ?`,
    [...params, limit],
  );
  const totalRow = await dbFirst(env, `SELECT COUNT(*) AS n FROM questions q WHERE ${where}`, params);
  return { status, search, questions: rows.map(adminQuestionObj), total: Number(totalRow.n), limit };
}

async function setQuestionStatus(env, qid, next) {
  const row = await dbFirst(env, 'SELECT id, status FROM questions WHERE id = ?', [qid]);
  if (!row) return jsonError(404, 'not_found', '질문을 찾을 수 없어요.');
  if (next !== 'deleted' && row.status === 'deleted') {
    return jsonError(409, 'already_deleted', '삭제된 질문은 되살릴 수 없어요.');
  }
  await dbRun(env, 'UPDATE questions SET status = ?, updated_at = ? WHERE id = ?', [next, utcNow(), qid]);
  const messages = { active: '질문을 다시 공개했어요.', hidden: '질문을 숨겼어요.', deleted: '질문을 삭제했어요.' };
  return json({ ok: true, id: qid, status: next, message: messages[next] });
}

async function adminComments(env, url) {
  const status = url.searchParams.get('status') || 'all';
  if (!['all', 'visible', 'hidden'].includes(status)) {
    return jsonError(400, 'invalid_status', '댓글 상태 필터가 올바르지 않아요.');
  }
  const search = cleanLine(url.searchParams.get('search') || '', 60) || '';
  const params = [];
  let where = '1 = 1';
  if (status === 'visible') where += ' AND c.is_hidden = 0';
  if (status === 'hidden') where += ' AND c.is_hidden = 1';
  if (search) {
    where += " AND (c.body LIKE ? ESCAPE '\\' OR q.question LIKE ? ESCAPE '\\')";
    const term = likeTerm(search);
    params.push(term, term);
  }
  const qid = Number(url.searchParams.get('questionId') || 0);
  if (qid > 0) {
    where += ' AND c.question_id = ?';
    params.push(qid);
  }
  const limit = Math.max(1, Math.min(Number(url.searchParams.get('limit')) || 60, 200));
  const rows = await dbAll(
    env,
    `SELECT c.*, q.question AS q_question, q.status AS q_status
     FROM comments c JOIN questions q ON q.id = c.question_id
     WHERE ${where}
     ORDER BY c.created_at DESC, c.id DESC
     LIMIT ?`,
    [...params, limit],
  );
  const totalRow = await dbFirst(
    env,
    `SELECT COUNT(*) AS n FROM comments c JOIN questions q ON q.id = c.question_id WHERE ${where}`,
    params,
  );
  return { status, search, comments: rows.map(adminCommentObj), total: Number(totalRow.n), limit };
}

async function setCommentHidden(env, cid, hidden) {
  const row = await dbFirst(env, 'SELECT id FROM comments WHERE id = ?', [cid]);
  if (!row) return jsonError(404, 'not_found', '댓글을 찾을 수 없어요.');
  await dbRun(env, 'UPDATE comments SET is_hidden = ? WHERE id = ?', [hidden ? 1 : 0, cid]);
  return json({ ok: true, id: cid, isHidden: hidden, message: hidden ? '댓글을 숨겼어요.' : '댓글을 다시 공개했어요.' });
}

async function deleteAdminComment(env, cid) {
  const row = await dbFirst(env, 'SELECT id FROM comments WHERE id = ?', [cid]);
  if (!row) return jsonError(404, 'not_found', '댓글을 찾을 수 없어요.');
  await dbRun(env, 'DELETE FROM comments WHERE id = ?', [cid]);
  return json({ ok: true, id: cid, deleted: true, message: '댓글을 삭제했어요.' });
}

async function handleAdmin(request, env, url, path, method) {
  if (method === 'POST' && path === '/api/admin/login') return await adminLogin(request, env, url);
  if (method === 'POST' && path === '/api/admin/logout') return await adminLogout(request);

  const session = await adminSession(request, env);
  if (!session) return jsonError(401, 'unauthorized', '관리자 로그인이 필요해요.');

  if (method === 'GET' && path === '/api/admin/me') {
    return json({ ok: true, authenticated: true, expiresAt: new Date(session.exp * 1000).toISOString() });
  }
  if (method === 'GET' && path === '/api/admin/overview') {
    return json({ ok: true, stats: await adminOverview(env) });
  }
  if (method === 'GET' && path === '/api/admin/reports') {
    return json({ ok: true, ...(await adminReports(env, url)) });
  }
  let m = path.match(/^\/api\/admin\/reports\/(\d+)\/resolve$/);
  if (m && method === 'POST') return await resolveReport(request, env, Number(m[1]));

  if (method === 'GET' && path === '/api/admin/questions') {
    return json({ ok: true, ...(await adminQuestions(env, url)) });
  }
  m = path.match(/^\/api\/admin\/questions\/(\d+)\/(hide|restore)$/);
  if (m && method === 'POST') {
    return await setQuestionStatus(env, Number(m[1]), m[2] === 'hide' ? 'hidden' : 'active');
  }
  m = path.match(/^\/api\/admin\/questions\/(\d+)$/);
  if (m && method === 'DELETE') return await setQuestionStatus(env, Number(m[1]), 'deleted');

  if (method === 'GET' && path === '/api/admin/comments') {
    return json({ ok: true, ...(await adminComments(env, url)) });
  }
  m = path.match(/^\/api\/admin\/comments\/(\d+)\/(hide|restore)$/);
  if (m && method === 'POST') return await setCommentHidden(env, Number(m[1]), m[2] === 'hide');
  m = path.match(/^\/api\/admin\/comments\/(\d+)$/);
  if (m && method === 'DELETE') return await deleteAdminComment(env, Number(m[1]));

  return jsonError(404, 'not_found', '없는 관리자 API 주소예요.');
}

// ───────────────────────────── 엔트리 ─────────────────────────────

export async function onRequest(context) {
  const { request, env } = context;
  const url = new URL(request.url);
  const path = url.pathname.replace(/\/+$/, '') || '/';
  const method = request.method.toUpperCase();

  if (!env.DB) {
    return jsonError(500, 'db_not_configured', 'D1 데이터베이스 연결이 아직 설정되지 않았어요.');
  }
  try {
    if (method === 'OPTIONS') {
      return new Response(null, {
        status: 204,
        headers: { 'Access-Control-Allow-Methods': 'GET,POST,PUT,DELETE,OPTIONS', 'Access-Control-Allow-Headers': 'Content-Type,X-Voter-Id' },
      });
    }
    if (path === '/api/admin' || path.startsWith('/api/admin/')) {
      return await handleAdmin(request, env, url, path, method);
    }
    if (method === 'GET') return await handleGet(request, env, url, path);

    if (method === 'POST' && path === '/api/questions') return await createQuestion(request, env, url);

    let m = path.match(/^\/api\/questions\/(\d+)$/);
    if (m) {
      const qid = Number(m[1]);
      if (method === 'PUT') return await updateQuestion(request, env, url, qid);
      if (method === 'DELETE') return await deleteQuestion(request, env, qid);
      return jsonError(405, 'method_not_allowed', '허용되지 않는 요청 방식이에요.');
    }

    m = path.match(/^\/api\/questions\/(\d+)\/(verify|vote|comments|final|final\/delete|report)$/);
    if (m && method === 'POST') {
      const qid = Number(m[1]);
      const action = m[2];
      if (action === 'verify') return await verifyQuestionPassword(request, env, qid);
      if (action === 'vote') return await voteQuestion(request, env, url, qid);
      if (action === 'comments') return await createComment(request, env, url, qid);
      if (action === 'final') return await saveFinal(request, env, qid);
      if (action === 'final/delete') return await deleteFinal(request, env, qid);
      if (action === 'report') return await submitReport(request, env, url, qid, null);
    }

    m = path.match(/^\/api\/comments\/(\d+)\/(like|report)$/);
    if (m && method === 'POST') {
      const cid = Number(m[1]);
      if (m[2] === 'like') return await likeComment(request, env, url, cid);
      const crow = await dbFirst(env, 'SELECT question_id FROM comments WHERE id = ?', [cid]);
      if (!crow) return jsonError(404, 'not_found', '댓글을 찾을 수 없어요.');
      return await submitReport(request, env, url, Number(crow.question_id), cid);
    }

    return jsonError(404, 'not_found', '없는 API 주소예요.');
  } catch (err) {
    console.error('pick-community api error', err && err.stack ? err.stack : err);
    return jsonError(500, 'server_error', '서버에서 문제가 생겼어요. 잠시 후 다시 시도해 주세요.');
  }
}
