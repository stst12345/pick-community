// ⚖️ 픽! 결정소 — 질문별 공유 카드 페이지 (/q/:id)
// SNS 크롤러에는 질문별 OG 메타를, 사람에게는 /?q=:id 로의 즉시 이동을 제공한다.

const SITE_URL = 'https://pick.1yeol.com';

function esc(value) {
  return String(value == null ? '' : value)
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;')
    .replace(/'/g, '&#39;');
}

function htmlResponse(body, status = 200) {
  return new Response(body, {
    status,
    headers: {
      'Content-Type': 'text/html; charset=utf-8',
      'Cache-Control': 'public, max-age=300',
      'X-Content-Type-Options': 'nosniff',
      'Referrer-Policy': 'strict-origin-when-cross-origin',
    },
  });
}

export async function onRequest(context) {
  const { request, env, params } = context;
  const url = new URL(request.url);
  const rawId = Array.isArray(params.id) ? params.id[0] : params.id;
  const qid = Number(rawId || (url.pathname.match(/\/q\/(\d+)/) || [])[1]);
  if (!Number.isInteger(qid) || qid <= 0) {
    return htmlResponse("<!doctype html><meta charset='utf-8'><title>질문을 찾을 수 없어요</title><p><a href='/'>결정소로 돌아가기</a></p>", 404);
  }
  if (!env.DB) {
    return htmlResponse("<!doctype html><meta charset='utf-8'><title>준비 중 | 픽! 결정소</title><p>서비스 준비 중이에요.</p>", 503);
  }
  let row = null;
  try {
    row = await env.DB.prepare(
      `SELECT q.*,
        (SELECT COUNT(*) FROM votes v WHERE v.question_id = q.id) AS total_votes
       FROM questions q WHERE q.id = ? AND q.status = 'active'`,
    ).bind(qid).first();
  } catch (err) {
    console.error('share page db error', err);
  }
  if (!row) {
    return htmlResponse("<!doctype html><html lang='ko'><meta charset='utf-8'><meta name='viewport' content='width=device-width,initial-scale=1'><title>질문을 찾을 수 없어요 | 픽! 결정소</title><body style='font-family:sans-serif;padding:40px;text-align:center'><h1>질문을 찾을 수 없어요</h1><p><a href='/'>결정소로 돌아가기</a></p></body></html>", 404);
  }
  const title = `${row.question} — A vs B | 픽! 결정소`;
  const desc = `A ${row.option_a_name} (${row.option_a_detail}) vs B ${row.option_b_name} (${row.option_b_detail}) · 지금 ${Number(row.total_votes || 0).toLocaleString('ko-KR')}명이 투표했어요. 당신의 한 표를 보태 주세요!`;
  const canonical = `${SITE_URL}/q/${qid}`;
  const target = `/?q=${qid}`;
  const page = `<!doctype html>
<html lang="ko"><head>
<meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>${esc(title)}</title>
<meta name="description" content="${esc(desc)}">
<link rel="canonical" href="${esc(canonical)}">
<meta property="og:type" content="website">
<meta property="og:site_name" content="픽! 결정소">
<meta property="og:locale" content="ko_KR">
<meta property="og:title" content="${esc(title)}">
<meta property="og:description" content="${esc(desc)}">
<meta property="og:url" content="${esc(canonical)}">
<meta property="og:image" content="${SITE_URL}/og-image.png">
<meta property="og:image:width" content="1200">
<meta property="og:image:height" content="630">
<meta name="twitter:card" content="summary_large_image">
<meta name="twitter:title" content="${esc(title)}">
<meta name="twitter:description" content="${esc(desc)}">
<meta name="twitter:image" content="${SITE_URL}/og-image.png">
<meta http-equiv="refresh" content="0;url=${esc(target)}">
<script>location.replace(${JSON.stringify(target)});</script>
</head><body style="font-family:sans-serif;padding:40px;text-align:center">
<h1>${esc(row.question)}</h1>
<p><a href="${esc(target)}">픽! 결정소에서 투표하기 →</a></p>
</body></html>`;
  return htmlResponse(page, 200);
}
