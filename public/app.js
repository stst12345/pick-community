/* ⚖️ 픽! 결정소 — 프론트엔드 앱 (의존성 0) */
(() => {
  'use strict';

  const CATEGORY_LABELS = {
    shopping: '🛒 쇼핑·가전',
    subscription: '💳 구독·요금제',
    living: '🏠 자취·공간',
    gift: '🎁 선물·진로',
    relations: '💞 연애·친구·가족',
  };
  const REASON_LABELS = { spam: '스팸·광고', abuse: '욕설·비하', false: '허위·중복', other: '기타' };

  const $ = (sel, root = document) => root.querySelector(sel);
  const $$ = (sel, root = document) => Array.from(root.querySelectorAll(sel));

  const state = {
    category: 'all',
    sort: 'hot',
    questions: [],
    stats: { questionCount: 0, voteCount: 0, commentCount: 0 },
    categoryCounts: {},
    config: null,
    voterId: getVoterId(),
    myVotes: readLS('pick_my_votes', {}),
    likedComments: new Set(readLS('pick_liked_comments', [])),
    unlocked: new Set(),
    secrets: new Map(), // 질문 id -> 4자리 비밀번호 (탭 메모리에만 보관)
    currentDetail: null,
    detailSort: 'best',
    detailCommentChoice: null,
    reportTarget: null,
    editingId: null,
    feedRequestSeq: 0,
    turnstileSiteKey: '',
    turnstileWidgetId: null,
    turnstileToken: '',
    turnstileScriptPromise: null,
  };

  function readLS(key, fallback) {
    try {
      const raw = localStorage.getItem(key);
      return raw ? JSON.parse(raw) : fallback;
    } catch (e) { return fallback; }
  }
  function writeLS(key, value) {
    try { localStorage.setItem(key, JSON.stringify(value)); } catch (e) { /* ignore */ }
  }
  function getVoterId() {
    try {
      let id = localStorage.getItem('pick_voter_id');
      if (!id || !/^[A-Za-z0-9_-]{8,64}$/.test(id)) {
        id = (window.crypto && typeof crypto.randomUUID === 'function')
          ? crypto.randomUUID()
          : 'anon-' + Date.now().toString(36) + '-' + Math.random().toString(36).slice(2, 12);
        localStorage.setItem('pick_voter_id', id);
      }
      return id;
    } catch (e) {
      return 'anon-' + Date.now().toString(36) + '-' + Math.random().toString(36).slice(2, 12);
    }
  }

  function esc(value) {
    return String(value == null ? '' : value)
      .replace(/&/g, '&amp;')
      .replace(/</g, '&lt;')
      .replace(/>/g, '&gt;')
      .replace(/"/g, '&quot;')
      .replace(/'/g, '&#39;');
  }
  function fmt(n) { return new Intl.NumberFormat('ko-KR').format(Number(n) || 0); }
  function timeAgo(iso) {
    const t = new Date(iso).getTime();
    if (!Number.isFinite(t)) return '';
    const diff = Date.now() - t;
    if (diff < 60 * 1000) return '방금 전';
    if (diff < 60 * 60 * 1000) return Math.floor(diff / 60000) + '분 전';
    if (diff < 24 * 60 * 60 * 1000) return Math.floor(diff / 3600000) + '시간 전';
    if (diff < 7 * 24 * 60 * 60 * 1000) return Math.floor(diff / 86400000) + '일 전';
    const d = new Date(iso);
    try {
      return new Intl.DateTimeFormat('ko-KR', { month: 'long', day: 'numeric' }).format(d);
    } catch (e) { return d.toLocaleDateString('ko-KR'); }
  }
  function splitCount(count) {
    const n = Number(count) || 0;
    return n > 999 ? (Math.round(n / 100) / 10).toLocaleString('ko-KR') + '천+' : fmt(n);
  }

  async function api(path, options = {}) {
    const method = options.method || 'GET';
    const headers = { 'X-Voter-Id': state.voterId };
    let body;
    if (options.body !== undefined) {
      headers['Content-Type'] = 'application/json';
      body = JSON.stringify(options.body);
    }
    try {
      const res = await fetch(path, { method, headers, body });
      let data = null;
      try { data = await res.json(); } catch (e) {
        data = { ok: false, error: 'bad_response', message: '응답을 읽지 못했어요. 잠시 후 다시 시도해 주세요.' };
      }
      return { status: res.status, ok: res.ok, data: data || {} };
    } catch (e) {
      return { status: 0, ok: false, data: { ok: false, error: 'network', message: '연결이 불안정해요. 잠시 후 다시 시도해 주세요.' } };
    }
  }

  function toast(message, type = '') {
    const stack = $('#toast-stack');
    if (!stack) return;
    const el = document.createElement('div');
    el.className = 'toast' + (type ? ' ' + type : '');
    el.textContent = message;
    stack.appendChild(el);
    setTimeout(() => {
      el.classList.add('out');
      setTimeout(() => el.remove(), 230);
    }, 2800);
  }

  function syncBodyModalState() {
    const anyOpen = $$('.modal-backdrop').some((m) => !m.hidden);
    document.body.classList.toggle('modal-open', anyOpen);
  }
  function openModal(id) {
    const modal = document.getElementById(id);
    if (!modal) return;
    modal.hidden = false;
    modal.scrollTop = 0;
    syncBodyModalState();
  }
  function closeModal(id) {
    const modal = document.getElementById(id);
    if (!modal) return;
    modal.hidden = true;
    syncBodyModalState();
  }
  function closeAllModals() {
    $$('.modal-backdrop').forEach((m) => { m.hidden = true; });
    syncBodyModalState();
  }

  // ───────────── 광고 / Turnstile 설정 ─────────────
  function initAds() {
    activateAd($('#ad-top'));
    activateAd($('#ad-bottom'));
  }
  function activateAd(el) {
    if (!el || el.dataset.adsActivated === '1') return;
    // 실슬롯이 설정되지 않은 placeholder 상태에서는 절대 ad request를 보내지 않는다.
    if (!cfgSlotEnabled(el.id)) return;
    el.classList.add('ads-enabled');
    el.dataset.adsActivated = '1';
    try {
      (window.adsbygoogle = window.adsbygoogle || []).push({});
    } catch (e) { /* 광고 로더 미준비 시 조용히 무시 */ }
  }
  function cfgSlotEnabled(elId) {
    const cfg = window.PICK_CONFIG && window.PICK_CONFIG.adsense;
    if (!cfg || !cfg.enabled) return false;
    const map = { 'ad-top': cfg.slots.top, 'ad-mid': cfg.slots.mid, 'ad-bottom': cfg.slots.bottom };
    const slot = map[elId];
    return !!(slot && slot.id && /^\d{6,}$/.test(slot.id) && !/^0+$/.test(slot.id));
  }

  function loadTurnstileScript() {
    if (window.turnstile) return Promise.resolve(true);
    if (state.turnstileScriptPromise) return state.turnstileScriptPromise;
    state.turnstileScriptPromise = new Promise((resolve) => {
      const s = document.createElement('script');
      s.src = 'https://challenges.cloudflare.com/turnstile/v0/api.js?render=explicit';
      s.async = true;
      s.defer = true;
      s.onload = () => resolve(true);
      s.onerror = () => resolve(false);
      document.head.appendChild(s);
    });
    return state.turnstileScriptPromise;
  }
  async function ensureTurnstileWidget() {
    if (!state.turnstileSiteKey || !state.turnstileSiteKey.trim()) return;
    const ok = await loadTurnstileScript();
    if (!ok || !window.turnstile) return;
    const container = $('#create-turnstile');
    if (!container) return;
    if (state.turnstileWidgetId !== null) {
      try { window.turnstile.reset(state.turnstileWidgetId); } catch (e) { /* ignore */ }
      return;
    }
    try {
      state.turnstileWidgetId = window.turnstile.render(container, {
        sitekey: state.turnstileSiteKey,
        theme: 'light',
        callback: (token) => { state.turnstileToken = token || ''; },
        'expired-callback': () => { state.turnstileToken = ''; },
        'error-callback': () => { state.turnstileToken = ''; },
      });
    } catch (e) { /* 위젯 로드 실패 시 서버가 최종 판단 */ }
  }
  async function loadConfig() {
    const res = await api('/api/config');
    if (res.data && res.data.ok) {
      state.config = res.data;
      if (res.data.turnstileEnabled && res.data.turnstileSiteKey) {
        state.turnstileSiteKey = res.data.turnstileSiteKey;
      }
    }
  }

  // ───────────── 피드 ─────────────
  async function loadFeed() {
    const seq = ++state.feedRequestSeq;
    const feed = $('#question-feed');
    const errBox = $('#feed-error');
    errBox.hidden = true;
    feed.style.opacity = '0.55';
    const params = new URLSearchParams({ category: state.category, sort: state.sort, limit: '60' });
    const res = await api('/api/questions?' + params.toString());
    if (seq !== state.feedRequestSeq) return;
    feed.style.opacity = '';
    if (!res.data || !res.data.ok) {
      errBox.hidden = false;
      toast((res.data && res.data.message) || '질문을 불러오지 못했어요.', 'error');
      return;
    }
    state.questions = res.data.questions || [];
    state.stats = res.data.stats || state.stats;
    syncVotesFromQuestions();
    if (state.category === 'all') {
      const counts = { shopping: 0, subscription: 0, living: 0, gift: 0, relations: 0 };
      state.questions.forEach((q) => { if (counts[q.category] !== undefined) counts[q.category] += 1; });
      state.categoryCounts = counts;
    }
    renderFeed();
    updateFeedStats();
    updateFilterState();
    updateCategoryCounts();
  }

  function syncVotesFromQuestions() {
    let changed = false;
    state.questions.forEach((q) => {
      if (q.myVote) {
        if (state.myVotes[q.id] !== q.myVote) { state.myVotes[q.id] = q.myVote; changed = true; }
      } else if (state.myVotes[q.id]) {
        delete state.myVotes[q.id];
        changed = true;
      }
    });
    if (changed) writeLS('pick_my_votes', state.myVotes);
  }

  function updateFeedStats() {
    const s = state.stats;
    const hero = $('#hero-stats');
    if (hero) {
      hero.innerHTML = `<b>${fmt(s.questionCount)}</b>개 고민 · <b>${fmt(s.voteCount)}</b>명 투표 · <b>${fmt(s.commentCount)}</b>개 현실 이유`;
    }
    const feedCount = $('#feed-count');
    if (feedCount) {
      feedCount.textContent = state.category === 'all'
        ? `${fmt(state.questions.length)}개의 고민 · ${fmt(s.voteCount)}명 참여`
        : `${CATEGORY_LABELS[state.category] || ''} ${fmt(state.questions.length)}개 고민`;
    }
  }
  function updateCategoryCounts() {
    $$('#category-filters [data-count]').forEach((el) => {
      const k = el.dataset.count;
      const n = k === 'all' ? state.stats.questionCount : state.categoryCounts[k];
      if (typeof n === 'number') el.textContent = `(${n})`;
    });
  }
  function updateFilterState() {
    $$('#category-filters .filter-chip').forEach((btn) => {
      const active = btn.dataset.category === state.category;
      btn.classList.toggle('is-active', active);
      btn.setAttribute('aria-selected', active ? 'true' : 'false');
    });
    $$('.sort-btn').forEach((btn) => btn.classList.toggle('is-active', btn.dataset.sort === state.sort));
  }

  function renderFeed() {
    const feed = $('#question-feed');
    const empty = $('#feed-empty');
    if (!state.questions.length) {
      feed.innerHTML = '';
      empty.hidden = false;
      return;
    }
    empty.hidden = true;
    feed.innerHTML = state.questions.map((q, idx) => renderCard(q, idx)).join('');
  }

  function choiceButtonHtml(q, side, voted) {
    const isA = side === 'A';
    const opt = isA ? q.optionA : q.optionB;
    const picked = voted && q.myVote === side;
    const other = voted && q.myVote !== side;
    const pctVal = isA ? q.pctA : q.pctB;
    const votes = isA ? q.votesA : q.votesB;
    const classes = ['choice-btn', side.toLowerCase()];
    if (picked) classes.push('is-picked');
    if (other) classes.push('is-other');
    return `
      <button type="button" class="${classes.join(' ')}" data-action="vote" data-id="${q.id}" data-choice="${side}"
              ${voted ? 'disabled' : ''} aria-label="${side} ${esc(opt.name)}에 투표하기">
        <span class="choice-fill" style="width:${voted ? pctVal : 0}%"></span>
        <span class="choice-content">
          <span class="choice-top">
            <span class="choice-letter">${side}</span>
            ${picked ? '<span class="picked-tag">내 픽 ✓</span>' : ''}
          </span>
          <span class="choice-name">${esc(opt.name)}</span>
          <span class="choice-detail">${esc(opt.detail)}</span>
          <span class="choice-result">
            <span class="pct-num" data-pct>${pctVal}%</span>
            <small data-votes>${fmt(votes)}표</small>
          </span>
        </span>
      </button>`;
  }

  function bestCommentHtml(c) {
    const side = c.choice ? c.choice.toLowerCase() : 'none';
    return `
      <div class="best-comment">
        <span class="side-tag ${side}">${c.choice ? c.choice : '💬'}</span>
        <p>${esc(c.body)}<span class="best-meta">👍 ${fmt(c.likes)} · ${esc(c.authorNick)}</span></p>
      </div>`;
  }

  function renderReveal(q) {
    const top = (q.topComments || []).slice(0, 2);
    const commentsHtml = top.length
      ? top.map(bestCommentHtml).join('')
      : '<div class="best-comment"><span class="side-tag none">💬</span><p>아직 이유 댓글이 없어요. 첫 번째 이유를 남겨보세요!</p></div>';
    const finalLine = q.finalReview
      ? `<div class="best-comment final-mini"><span class="side-tag none">✅</span><p><b>질문자 최종 선택: ${q.finalReview.choice}</b> — ${esc(q.finalReview.body)}</p></div>`
      : '';
    const side = q.myVote || '';
    return `
      <div class="card-reveal">
        <div class="reveal-head">
          <span class="reveal-title">🏆 베스트 이유</span>
          <span class="reveal-sub">${fmt(q.totalVotes)}명의 선택 · <span data-comment-count>${fmt(q.commentCount)}</span>개 이유</span>
        </div>
        <div class="best-comments">${finalLine}${commentsHtml}</div>
        <form class="quick-comment" data-form="quick-comment" data-id="${q.id}">
          <input type="text" maxlength="120" data-quick-input placeholder="${side === 'A' ? 'A' : side === 'B' ? 'B' : '내'}를 고른 이유 한 줄 (선택)" aria-label="이유 한 줄 입력">
          <button type="submit">이유 남기기</button>
        </form>
        <div class="reveal-cta-row">
          <span class="reveal-sub">💬 댓글 <span data-comment-count>${fmt(q.commentCount)}</span>개</span>
          <button type="button" class="reveal-cta" data-action="detail" data-id="${q.id}">전체 이유 · 최종후기 보기 →</button>
        </div>
      </div>`;
  }

  function renderCard(q, idx = 0) {
    const voted = !!q.myVote;
    const delay = Math.min(idx * 22, 180);
    return `
      <article class="question-card ${voted ? 'is-voted' : ''}" data-id="${q.id}" data-my-vote="${q.myVote || ''}" style="animation-delay:${delay}ms">
        <div class="card-meta">
          <div class="meta-left">
            <span class="cat-badge ${q.category}">${esc(q.categoryLabel)}</span>
            ${q.finalReview ? `<span class="final-chip">✅ 최종픽 ${q.finalReview.choice}</span>` : ''}
          </div>
          <span class="participants"><span data-participants>${fmt(q.totalVotes)}</span>명 참여</span>
        </div>
        <h3 class="card-title" role="button" tabindex="0" data-action="detail" data-id="${q.id}">${esc(q.question)}</h3>
        ${q.context ? `<p class="card-context"><b>상황</b>${esc(q.context)}</p>` : ''}
        <div class="matchup" data-question-id="${q.id}">
          ${choiceButtonHtml(q, 'A', voted)}
          <div class="vs-bubble" aria-hidden="true">VS</div>
          ${choiceButtonHtml(q, 'B', voted)}
        </div>
        <div class="card-foot">
          <span class="comment-count">💬 이유 <span data-comment-count>${fmt(q.commentCount)}</span></span>
          <span class="vote-prompt">👆 A/B를 눌러 결과 보기</span>
          <div class="card-actions">
            <button type="button" class="mini-btn" data-action="share" data-id="${q.id}">🔗 공유</button>
            <button type="button" class="mini-btn danger" data-action="report" data-id="${q.id}" aria-label="질문 신고">🚨</button>
            <button type="button" class="mini-btn primary" data-action="detail" data-id="${q.id}">전체 보기 →</button>
          </div>
        </div>
        ${voted ? renderReveal(q) : ''}
      </article>`;
  }

  function replaceCardInFeed(q) {
    const existing = $(`.question-card[data-id="${q.id}"]`);
    if (!existing) return;
    const tmp = document.createElement('div');
    tmp.innerHTML = renderCard(q, 0).trim();
    const fresh = tmp.firstElementChild;
    fresh.style.animationDelay = '0ms';
    existing.replaceWith(fresh);
  }

  function findFeedQuestion(id) {
    return state.questions.find((q) => Number(q.id) === Number(id));
  }

  function applyVoteData(target, data, choice) {
    if (!target) return;
    if (typeof data.totalVotes === 'number') target.totalVotes = data.totalVotes;
    if (typeof data.votesA === 'number') target.votesA = data.votesA;
    if (typeof data.votesB === 'number') target.votesB = data.votesB;
    if (typeof data.pctA === 'number') target.pctA = data.pctA;
    if (typeof data.pctB === 'number') target.pctB = data.pctB;
    if (typeof data.commentCount === 'number') target.commentCount = data.commentCount;
    target.myVote = data.myVote || choice;
    if (Array.isArray(data.topComments)) target.topComments = data.topComments;
    if (data.finalReview !== undefined) target.finalReview = data.finalReview;
    if (target.myVote) {
      state.myVotes[target.id] = target.myVote;
      writeLS('pick_my_votes', state.myVotes);
    }
  }

  function countUp(el, target, duration, suffix = '') {
    if (!el) return;
    const start = performance.now();
    const from = 0;
    function tick(now) {
      const p = Math.min(1, (now - start) / duration);
      const eased = 1 - Math.pow(1 - p, 3);
      el.textContent = Math.round(from + (target - from) * eased) + suffix;
      if (p < 1) requestAnimationFrame(tick);
    }
    requestAnimationFrame(tick);
  }

  function animateCardVote(card, q, chosen) {
    if (!card) return;
    card.classList.add('is-voted');
    card.dataset.myVote = chosen;
    const matchup = $('.matchup', card);
    if (matchup) matchup.dataset.myVote = chosen;
    $$('.choice-btn', card).forEach((btn) => {
      const side = btn.dataset.choice;
      btn.disabled = true;
      btn.classList.remove('is-loading');
      const isPicked = side === chosen;
      btn.classList.toggle('is-picked', isPicked);
      btn.classList.toggle('is-other', !isPicked);
      const top = $('.choice-top', btn);
      if (top) {
        const old = $('.picked-tag', top);
        if (old) old.remove();
        if (isPicked) top.insertAdjacentHTML('beforeend', '<span class="picked-tag">내 픽 ✓</span>');
      }
      const pctVal = side === 'A' ? q.pctA : q.pctB;
      const votes = side === 'A' ? q.votesA : q.votesB;
      const fill = $('.choice-fill', btn);
      if (fill) fill.style.width = pctVal + '%';
      const pctEl = $('[data-pct]', btn);
      const votesEl = $('[data-votes]', btn);
      countUp(pctEl, pctVal, 900, '%');
      if (votesEl) votesEl.textContent = fmt(votes) + '표';
    });
    const part = $('[data-participants]', card);
    if (part) part.textContent = fmt(q.totalVotes);
    const oldReveal = $('.card-reveal', card);
    if (oldReveal) oldReveal.remove();
    card.insertAdjacentHTML('beforeend', renderReveal(q));
  }

  async function handleVote(id, choice, btn) {
    const numericId = Number(id);
    const inDetail = !!btn.closest('#detail-modal');
    const card = btn.closest('.question-card');
    if (!inDetail && card && card.classList.contains('is-voted')) return;
    if (inDetail && state.currentDetail && state.currentDetail.id === numericId && state.currentDetail.myVote) return;
    const container = btn.closest('.matchup');
    if (container && container.classList.contains('is-voted')) return;
    const buttons = container ? $$('.choice-btn', container) : [btn];
    btn.classList.add('is-loading');
    buttons.forEach((b) => { b.disabled = true; });

    const res = await api(`/api/questions/${numericId}/vote`, { method: 'POST', body: { choice } });
    const data = res.data || {};
    const succeeded = (res.status === 201 && data.ok) || (res.status === 409 && data.error === 'already_voted');
    if (!succeeded) {
      btn.classList.remove('is-loading');
      buttons.forEach((b) => { b.disabled = false; });
      toast(data.message || '투표를 저장하지 못했어요. 잠시 후 다시 시도해 주세요.', 'error');
      return;
    }
    const myChoice = data.myVote || choice;
    if (inDetail) {
      const q = state.currentDetail;
      if (!q || q.id !== numericId) return;
      applyVoteData(q, data, myChoice);
      state.detailCommentChoice = myChoice;
      renderDetailSummary();
      renderComments();
      renderAuthorTools();
      const fq = findFeedQuestion(numericId);
      if (fq) { applyVoteData(fq, data, myChoice); replaceCardInFeed(fq); }
      toast(res.status === 409 ? '이미 투표했어요. 결과를 보여드려요!' : '한 표 행사 완료! 결과를 확인하세요 🎉', 'success');
      return;
    }
    const q = findFeedQuestion(numericId);
    if (!q) return;
    applyVoteData(q, data, myChoice);
    animateCardVote(card, q, myChoice);
    if (state.currentDetail && state.currentDetail.id === numericId) applyVoteData(state.currentDetail, data, myChoice);
    if (res.status === 409) toast('이미 투표했어요. 결과를 보여드려요!');
  }

  // ───────────── 상세 모달 ─────────────
  async function openDetail(id, opts = {}) {
    const numericId = Number(id);
    if (!Number.isFinite(numericId)) return;
    if (state.currentDetail && state.currentDetail.id !== numericId) state.detailSort = 'best';
    const modal = $('#detail-modal');
    openModal('detail-modal');
    const summary = $('#detail-summary');
    const comments = $('#detail-comments');
    const tools = $('#detail-author-tools');
    summary.innerHTML = '<div class="detail-loading">질문 불러오는 중…</div>';
    comments.innerHTML = '';
    tools.innerHTML = '';
    if (opts.updateUrl !== false) {
      try { history.replaceState({ q: numericId }, '', '/?q=' + numericId); } catch (e) { /* ignore */ }
    }
    const res = await api('/api/questions/' + numericId);
    if (!res.data || !res.data.ok) {
      summary.innerHTML = `<div class="detail-loading">${esc((res.data && res.data.message) || '질문을 찾을 수 없어요.')}<br><br><button type="button" class="btn btn-dark" data-action="close-detail">피드로 돌아가기</button></div>`;
      return;
    }
    const q = res.data.question;
    state.currentDetail = q;
    state.detailCommentChoice = q.myVote || null;
    if (q.myVote) { state.myVotes[q.id] = q.myVote; writeLS('pick_my_votes', state.myVotes); }
    const fq = findFeedQuestion(q.id);
    if (fq) {
      // 상세 조회에서 최신 댓글 수·최종 후기까지 동기화
      fq.commentCount = q.commentCount;
      fq.finalReview = q.finalReview;
      fq.myVote = q.myVote || fq.myVote;
    }
    activateAd($('#ad-mid'));
    renderDetailAll();
    const sheet = $('.detail-sheet', modal);
    if (sheet && modal.scrollTop > 0) modal.scrollTop = 0;
  }

  function renderDetailAll() {
    renderDetailSummary();
    renderComments();
    renderAuthorTools();
  }

  function renderDetailSummary() {
    const q = state.currentDetail;
    if (!q) return;
    const voted = !!q.myVote;
    const summary = $('#detail-summary');
    const myPct = q.myVote === 'A' ? q.pctA : q.myVote === 'B' ? q.pctB : null;
    summary.innerHTML = `
      <div class="detail-meta">
        <span class="cat-badge ${q.category}">${esc(q.categoryLabel)}</span>
        ${q.finalReview ? `<span class="final-chip">✅ 최종픽 ${q.finalReview.choice}</span>` : ''}
        <span class="participants">${fmt(q.totalVotes)}명 투표 · <span data-comment-count>${fmt(q.commentCount)}</span>개 이유</span>
      </div>
      <h2 class="detail-title">${esc(q.question)}</h2>
      ${q.context ? `<div class="detail-context"><b>상황 메모</b>${esc(q.context)}</div>` : ''}
      <div class="detail-matchup matchup ${voted ? 'is-voted' : ''}" data-question-id="${q.id}" data-my-vote="${q.myVote || ''}">
        ${choiceButtonHtml(q, 'A', voted)}
        <div class="vs-bubble" aria-hidden="true">VS</div>
        ${choiceButtonHtml(q, 'B', voted)}
      </div>
      <div class="detail-result-note">
        <span>${voted ? `내 픽 <b>${q.myVote}</b> · ${myPct}%가 같은 선택을 했어요` : '👆 A 또는 B를 누르면 바로 결과가 열려요'}</span>
        <span>${q.totalVotes ? fmt(q.totalVotes) + '명 참여' : '첫 투표를 기다리는 중'}</span>
      </div>
      ${q.finalReview ? renderFinalReviewHtml(q.finalReview) : ''}
    `;
  }

  function renderFinalReviewHtml(f) {
    return `
      <div class="final-review">
        <div class="final-review-head">
          <span>✅ 질문자가 최종 선택했어요</span>
          <span class="final-choice-badge">${f.choice} 선택</span>
        </div>
        <p>${esc(f.body)}</p>
        <time datetime="${esc(f.updatedAt || f.createdAt)}">${timeAgo(f.updatedAt || f.createdAt)} 업데이트</time>
      </div>`;
  }

  function commentItemHtml(c, isBest, q) {
    const liked = state.likedComments.has(String(c.id));
    const sideClass = c.choice === 'A' ? 'side-a' : c.choice === 'B' ? 'side-b' : '';
    const initial = (c.authorNick || '익').slice(0, 1);
    return `
      <div class="comment-item ${sideClass}" data-comment-id="${c.id}">
        <span class="comment-avatar" aria-hidden="true">${esc(initial)}</span>
        <div class="comment-main">
          <div class="comment-top">
            <span class="comment-nick">${esc(c.authorNick || '익명')}</span>
            <span class="comment-time">${timeAgo(c.createdAt)}</span>
            ${c.choice ? `<span class="comment-choice ${c.choice === 'A' ? 'a' : 'b'}">${c.choice} 선택</span>` : ''}
            ${isBest ? '<span class="best-badge">BEST</span>' : ''}
          </div>
          <p class="comment-body">${esc(c.body)}</p>
          <div class="comment-actions">
            <button type="button" class="comment-like ${liked ? 'is-liked' : ''}" data-action="like-comment" data-comment-id="${c.id}" data-id="${q.id}" ${liked ? 'disabled' : ''}>👍 공감 ${fmt(c.likes)}</button>
            <button type="button" class="comment-report" data-action="report-comment" data-comment-id="${c.id}" data-id="${q.id}">신고</button>
          </div>
        </div>
      </div>`;
  }

  function renderComments() {
    const q = state.currentDetail;
    if (!q) return;
    const container = $('#detail-comments');
    const list = (q.comments || []).slice();
    if (state.detailSort === 'new') {
      list.sort((a, b) => (a.createdAt < b.createdAt ? 1 : a.createdAt > b.createdAt ? -1 : b.id - a.id));
    } else {
      list.sort((a, b) => (b.likes - a.likes) || (a.createdAt < b.createdAt ? -1 : a.createdAt > b.createdAt ? 1 : a.id - b.id));
    }
    const side = state.detailCommentChoice;
    const commentsHtml = list.length
      ? list.map((c, idx) => commentItemHtml(c, idx === 0 && c.likes >= 20, q)).join('')
      : '<div class="no-comments">아직 이유 댓글이 없어요. 첫 번째 이유를 남겨 주세요!</div>';
    container.innerHTML = `
      <div class="comments-head">
        <h3>💬 이유 댓글 <span>${fmt(q.commentCount)}</span></h3>
        <div class="comment-sorts" role="group" aria-label="댓글 정렬">
          <button type="button" class="${state.detailSort === 'best' ? 'is-active' : ''}" data-sort-comments="best">🏆 베스트</button>
          <button type="button" class="${state.detailSort === 'new' ? 'is-active' : ''}" data-sort-comments="new">🕒 최신</button>
        </div>
      </div>
      <form class="comment-form" data-form="detail-comment" data-id="${q.id}">
        <div class="comment-side-pick">
          <span>내가 고른 쪽 (선택)</span>
          <button type="button" class="side-chip a ${side === 'A' ? 'is-active' : ''}" data-side-choice="A">A에 한 표</button>
          <button type="button" class="side-chip b ${side === 'B' ? 'is-active' : ''}" data-side-choice="B">B에 한 표</button>
          <button type="button" class="side-chip none ${!side ? 'is-active' : ''}" data-side-choice="">이유만</button>
        </div>
        <div class="comment-input-row">
          <input type="text" id="detail-comment-input" maxlength="120" placeholder="한 줄 이유를 남겨 주세요 (2~120자)" aria-label="이유 댓글 입력" autocomplete="off">
          <button type="submit">이유 남기기</button>
        </div>
      </form>
      <div class="comment-list">${commentsHtml}</div>
    `;
  }

  function renderAuthorTools() {
    const q = state.currentDetail;
    if (!q) return;
    const container = $('#detail-author-tools');
    const unlocked = state.unlocked.has(q.id) || state.secrets.has(q.id);
    if (!unlocked) {
      container.innerHTML = `
        <details class="author-tools">
          <summary>🔑 질문자세요? 수정·삭제·최종후기</summary>
          <div class="author-tools-body">
            <p>질문을 올릴 때 정한 4자리 숫자 비밀번호를 입력하면 질문 수정·삭제와 ✅ 최종 선택 후기를 쓸 수 있어요.</p>
            <div class="lock-row">
              <input type="password" inputmode="numeric" maxlength="4" placeholder="••••" id="author-password-${q.id}" aria-label="질문자 비밀번호 4자리" autocomplete="off">
              <button type="button" class="mini-btn primary" data-action="unlock-author" data-id="${q.id}">확인</button>
            </div>
          </div>
        </details>`;
      return;
    }
    const f = q.finalReview;
    container.innerHTML = `
      <details class="author-tools" open>
        <summary>🔑 질문자 도구 (열림)</summary>
        <div class="author-tools-body">
          <p>질문을 올린 사람만 쓸 수 있어요. 비밀번호는 이 탭 메모리에만 잠시 보관됩니다.</p>
          <div class="author-btn-row">
            <button type="button" class="mini-btn" data-action="edit-question" data-id="${q.id}">✏️ 질문 수정</button>
            <button type="button" class="mini-btn danger" data-action="delete-question" data-id="${q.id}">🗑️ 질문 삭제</button>
          </div>
          <form class="author-panel" data-form="final" data-id="${q.id}">
            <h4>✅ 최종 선택 후기</h4>
            <div class="final-choice-row">
              <label><input type="radio" name="final-choice" value="A" ${f && f.choice === 'A' ? 'checked' : ''}><span>A 선택</span></label>
              <label><input type="radio" name="final-choice" value="B" ${f && f.choice === 'B' ? 'checked' : ''}><span>B 선택</span></label>
            </div>
            <textarea data-final-body maxlength="250" placeholder="실제로 무엇을 골랐고, 지금은 어떤가요? (5~250자)">${f ? esc(f.body) : ''}</textarea>
            <p class="field-error" data-error-for="final"></p>
            <div class="author-btn-row">
              <button type="submit" class="mini-btn primary" data-final-submit>${f ? '최종 후기 수정' : '최종 후기 남기기'}</button>
              ${f ? '<button type="button" class="mini-btn danger" data-action="delete-final" data-id="' + q.id + '">최종 후기 삭제</button>' : ''}
            </div>
          </form>
        </div>
      </details>`;
  }

  function closeDetail() {
    closeModal('detail-modal');
    state.currentDetail = null;
    try { history.replaceState({}, '', '/'); } catch (e) { /* ignore */ }
  }

  // ───────────── 댓글 / 좋아요 / 신고 ─────────────
  async function submitDetailComment(form) {
    const q = state.currentDetail;
    if (!q) return;
    const input = $('#detail-comment-input', form);
    const text = (input.value || '').trim();
    if (text.length < 2) { toast('이유를 2자 이상 적어 주세요.', 'error'); input.focus(); return; }
    const btn = $('button[type="submit"]', form);
    btn.disabled = true;
    const res = await api(`/api/questions/${q.id}/comments`, {
      method: 'POST',
      body: { body: text, choice: state.detailCommentChoice || null, turnstileToken: state.turnstileToken || '' },
    });
    btn.disabled = false;
    if (res.status !== 201 || !res.data.ok) {
      toast(res.data.message || '댓글을 남기지 못했어요.', 'error');
      return;
    }
    q.comments = q.comments || [];
    q.comments.push(res.data.comment);
    q.commentCount = res.data.commentCount;
    state.detailSort = 'new';
    const fq = findFeedQuestion(q.id);
    if (fq) {
      fq.commentCount = q.commentCount;
      if (!fq.topComments || fq.topComments.length < 2) {
        fq.topComments = fq.topComments || [];
        fq.topComments.push(res.data.comment);
      }
      replaceCardInFeed(fq);
    }
    renderComments();
    const newInput = $('#detail-comment-input');
    if (newInput) newInput.focus();
    toast(res.data.message || '이유를 남겼어요!', 'success');
  }

  async function submitQuickComment(form) {
    const id = Number(form.dataset.id);
    const q = findFeedQuestion(id);
    if (!q) return;
    const input = $('[data-quick-input]', form);
    const text = (input.value || '').trim();
    if (text.length < 2) { toast('이유를 2자 이상 적어 주세요.', 'error'); input.focus(); return; }
    const btn = $('button[type="submit"]', form);
    btn.disabled = true;
    const res = await api(`/api/questions/${id}/comments`, {
      method: 'POST',
      body: { body: text, choice: q.myVote || null, turnstileToken: state.turnstileToken || '' },
    });
    btn.disabled = false;
    if (res.status !== 201 || !res.data.ok) {
      toast(res.data.message || '댓글을 남기지 못했어요.', 'error');
      return;
    }
    q.commentCount = res.data.commentCount;
    if (!q.topComments || q.topComments.length < 2) {
      q.topComments = q.topComments || [];
      q.topComments.push(res.data.comment);
    }
    if (state.currentDetail && state.currentDetail.id === id) {
      state.currentDetail.commentCount = res.data.commentCount;
      state.currentDetail.comments = state.currentDetail.comments || [];
      state.currentDetail.comments.push(res.data.comment);
    }
    input.value = '';
    const card = form.closest('.question-card');
    if (card) $$('[data-comment-count]', card).forEach((el) => { el.textContent = fmt(q.commentCount); });
    toast(res.data.message || '이유를 남겼어요!', 'success');
  }

  async function likeComment(commentId, questionId) {
    const key = String(commentId);
    if (state.likedComments.has(key)) return;
    const res = await api(`/api/comments/${commentId}/like`, { method: 'POST', body: {} });
    const data = res.data || {};
    if (res.status === 200 || (res.status === 409 && data.error === 'already_liked')) {
      if (typeof data.likes === 'number') {
        const q = state.currentDetail;
        if (q && Number(q.id) === Number(questionId)) {
          const c = (q.comments || []).find((x) => Number(x.id) === Number(commentId));
          if (c) c.likes = data.likes;
        }
        const fq = findFeedQuestion(questionId);
        if (fq && fq.topComments) {
          const c = fq.topComments.find((x) => Number(x.id) === Number(commentId));
          if (c) c.likes = data.likes;
        }
      }
      state.likedComments.add(key);
      writeLS('pick_liked_comments', Array.from(state.likedComments));
      renderComments();
      toast(res.status === 409 ? '이미 공감한 댓글이에요.' : '공감했어요 👍');
    } else {
      toast(data.message || '공감을 저장하지 못했어요.', 'error');
    }
  }

  function openReport(target) {
    state.reportTarget = target;
    const label = $('#report-target-label');
    if (target.type === 'comment') {
      const q = state.currentDetail;
      const c = q && q.comments ? q.comments.find((x) => Number(x.id) === Number(target.commentId)) : null;
      label.textContent = `댓글 신고 · “${(c && c.body ? c.body : '댓글').slice(0, 48)}${c && c.body && c.body.length > 48 ? '…' : ''}”`;
    } else {
      const q = state.currentDetail && Number(state.currentDetail.id) === Number(target.id) ? state.currentDetail : findFeedQuestion(target.id);
      label.textContent = `질문 신고 · “${(q && q.question ? q.question : '질문').slice(0, 48)}${q && q.question && q.question.length > 48 ? '…' : ''}”`;
    }
    const form = $('#report-form');
    form.reset();
    $('#report-detail').value = '';
    openModal('report-modal');
    const first = $('input[name="reason"]', form);
    if (first) first.focus();
  }

  async function submitReportForm(form) {
    const target = state.reportTarget;
    if (!target) return;
    const reason = (form.querySelector('input[name="reason"]:checked') || {}).value || 'spam';
    const detail = ($('#report-detail').value || '').trim();
    const endpoint = target.type === 'comment'
      ? `/api/comments/${target.commentId}/report`
      : `/api/questions/${target.id}/report`;
    const btn = $('#report-submit');
    btn.disabled = true;
    const res = await api(endpoint, { method: 'POST', body: { reason, detail } });
    btn.disabled = false;
    if (res.status === 201 || (res.status === 409 && res.data.error === 'already_reported')) {
      toast(res.data.message || '신고를 접수했어요.', 'success');
      closeModal('report-modal');
    } else {
      toast(res.data.message || '신고를 접수하지 못했어요.', 'error');
    }
  }

  // ───────────── 질문 작성 / 수정 ─────────────
  function clearCreateErrors() {
    $$('#create-form [data-error-for]').forEach((el) => { el.textContent = ''; });
    $$('#create-form .has-error').forEach((el) => el.classList.remove('has-error'));
  }
  const FIELD_INPUT = {
    question: 'f-question',
    optionAName: 'f-a-name',
    optionADetail: 'f-a-detail',
    optionBName: 'f-b-name',
    optionBDetail: 'f-b-detail',
    context: 'f-context',
    password: 'f-password',
  };
  function showCreateErrors(fields) {
    clearCreateErrors();
    if (!fields) return;
    let firstEl = null;
    Object.entries(fields).forEach(([key, message]) => {
      const errEl = $(`#create-form [data-error-for="${key}"]`);
      if (errEl) errEl.textContent = message;
      const inputId = FIELD_INPUT[key];
      if (inputId) {
        const input = document.getElementById(inputId);
        if (input) {
          input.classList.add('has-error');
          if (!firstEl) firstEl = input;
        }
      }
    });
    if (firstEl) firstEl.focus();
  }

  function updateCounters() {
    ['f-question', 'f-context'].forEach((id) => {
      const input = document.getElementById(id);
      const counter = document.querySelector(`[data-counter-for="${id}"]`);
      if (input && counter) counter.textContent = `${input.value.length}/${input.maxLength}`;
    });
  }

  function resetCreateForm() {
    const form = $('#create-form');
    form.reset();
    $('#f-question-id').value = '';
    $('#f-website').value = '';
    $('#f-password').value = '';
    clearCreateErrors();
    updateCounters();
    state.editingId = null;
    state.turnstileToken = '';
    if (state.turnstileWidgetId !== null && window.turnstile) {
      try { window.turnstile.reset(state.turnstileWidgetId); } catch (e) { /* ignore */ }
    }
  }

  function openCreateModal(editQuestion = null) {
    resetCreateForm();
    const form = $('#create-form');
    if (editQuestion) {
      state.editingId = editQuestion.id;
      $('#create-kicker').textContent = 'EDIT QUESTION';
      $('#create-title').textContent = '질문을 수정해요';
      $('#create-submit').textContent = '수정 저장하기';
      $('#f-question-id').value = editQuestion.id;
      $('#f-question').value = editQuestion.question || '';
      const cat = form.querySelector(`input[name="category"][value="${editQuestion.category}"]`);
      if (cat) cat.checked = true;
      $('#f-a-name').value = editQuestion.optionA.name || '';
      $('#f-a-detail').value = editQuestion.optionA.detail || '';
      $('#f-b-name').value = editQuestion.optionB.name || '';
      $('#f-b-detail').value = editQuestion.optionB.detail || '';
      $('#f-context').value = editQuestion.context || '';
      $('#f-password').value = state.secrets.get(editQuestion.id) || '';
      updateCounters();
    } else {
      $('#create-kicker').textContent = 'NEW QUESTION';
      $('#create-title').textContent = '고민을 올려볼까요?';
      $('#create-submit').textContent = '질문 올리기 🚀';
    }
    openModal('create-modal');
    ensureTurnstileWidget();
    const target = $('#f-question');
    if (target) setTimeout(() => target.focus(), 40);
  }

  async function submitCreateForm(form) {
    clearCreateErrors();
    const fd = new FormData(form);
    const payload = {
      question: String(fd.get('question') || '').trim(),
      category: String(fd.get('category') || ''),
      optionAName: String(fd.get('optionAName') || '').trim(),
      optionADetail: String(fd.get('optionADetail') || '').trim(),
      optionBName: String(fd.get('optionBName') || '').trim(),
      optionBDetail: String(fd.get('optionBDetail') || '').trim(),
      context: String(fd.get('context') || '').trim(),
      password: String(fd.get('password') || '').trim(),
      website: String(fd.get('website') || ''),
      turnstileToken: state.turnstileToken || '',
    };
    if (state.turnstileSiteKey && !payload.turnstileToken) {
      toast('자동 등록 방지 인증을 완료해 주세요.', 'error');
      return;
    }
    const btn = $('#create-submit');
    const original = btn.textContent;
    btn.disabled = true;
    btn.textContent = state.editingId ? '저장 중…' : '올리는 중…';
    const isEdit = !!state.editingId;
    const res = isEdit
      ? await api(`/api/questions/${state.editingId}`, { method: 'PUT', body: payload })
      : await api('/api/questions', { method: 'POST', body: payload });
    btn.disabled = false;
    btn.textContent = original;
    const data = res.data || {};
    if (!res.ok || !data.ok) {
      showCreateErrors(data.fields || null);
      toast(data.message || '질문을 저장하지 못했어요. 잠시 후 다시 시도해 주세요.', 'error');
      return;
    }
    const q = data.question;
    if (!isEdit) {
      state.secrets.set(q.id, payload.password);
      state.unlocked.add(q.id);
    }
    closeModal('create-modal');
    if (isEdit) {
      const fq = findFeedQuestion(q.id);
      if (fq) Object.assign(fq, q);
      if (state.currentDetail && Number(state.currentDetail.id) === Number(q.id)) {
        state.currentDetail = q;
        renderDetailAll();
      }
      await loadFeed();
      toast(data.message || '질문을 수정했어요.', 'success');
      return;
    }
    // 새 질문이 바로 보이도록 전체·최신순으로 전환
    state.category = 'all';
    state.sort = 'new';
    updateFilterState();
    await loadFeed();
    const firstCard = $(`.question-card[data-id="${q.id}"]`);
    if (firstCard) {
      firstCard.scrollIntoView({ behavior: 'smooth', block: 'center' });
      firstCard.style.boxShadow = '0 0 0 4px #ffd84d, 4px 5px 0 #221f1a';
      setTimeout(() => { firstCard.style.boxShadow = ''; }, 2200);
    }
    toast(data.message || '질문을 올렸어요!', 'success');
  }

  async function unlockAuthor(id) {
    const pwInput = document.getElementById('author-password-' + id);
    const pw = (pwInput && pwInput.value ? pwInput.value : '').trim();
    if (!/^\d{4}$/.test(pw)) { toast('숫자 4자리 비밀번호를 입력해 주세요.', 'error'); return; }
    const res = await api(`/api/questions/${id}/verify`, { method: 'POST', body: { password: pw } });
    if (res.data && res.data.ok) {
      state.unlocked.add(Number(id));
      state.secrets.set(Number(id), pw);
      renderAuthorTools();
      toast('질문자 도구가 열렸어요 🔓', 'success');
    } else {
      toast(res.data.message || '비밀번호가 맞지 않아요.', 'error');
    }
  }

  async function deleteQuestion(id) {
    const pw = state.secrets.get(Number(id));
    if (!pw) { toast('질문자 비밀번호를 먼저 확인해 주세요.', 'error'); return; }
    if (!window.confirm('정말 이 질문을 삭제할까요?\n삭제하면 피드에서 사라지고 되돌릴 수 없어요.')) return;
    const res = await api(`/api/questions/${id}`, { method: 'DELETE', body: { password: pw } });
    if (res.data && res.data.ok) {
      state.secrets.delete(Number(id));
      state.unlocked.delete(Number(id));
      closeDetail();
      await loadFeed();
      toast('질문을 삭제했어요.');
    } else {
      toast(res.data.message || '질문을 삭제하지 못했어요.', 'error');
    }
  }

  async function saveFinal(form) {
    const id = Number(form.dataset.id);
    const q = state.currentDetail && Number(state.currentDetail.id) === id ? state.currentDetail : findFeedQuestion(id);
    const pw = state.secrets.get(id);
    if (!pw) { toast('질문자 비밀번호를 먼저 확인해 주세요.', 'error'); return; }
    const choiceEl = form.querySelector('input[name="final-choice"]:checked');
    const bodyEl = form.querySelector('[data-final-body]');
    const errEl = form.querySelector('[data-error-for="final"]');
    if (errEl) errEl.textContent = '';
    if (!choiceEl) { if (errEl) errEl.textContent = '최종 선택을 A 또는 B로 골라 주세요.'; return; }
    const text = (bodyEl.value || '').trim();
    if (text.length < 5) { if (errEl) errEl.textContent = '최종 후기는 5자 이상 적어 주세요.'; bodyEl.focus(); return; }
    const submitBtn = form.querySelector('[data-final-submit]');
    if (submitBtn) submitBtn.disabled = true;
    const res = await api(`/api/questions/${id}/final`, { method: 'POST', body: { choice: choiceEl.value, body: text, password: pw } });
    if (submitBtn) submitBtn.disabled = false;
    const data = res.data || {};
    if (!res.ok || !data.ok) {
      if (errEl) errEl.textContent = (data.fields && data.fields.finalBody) || data.message || '최종 후기를 저장하지 못했어요.';
      toast(data.message || '최종 후기를 저장하지 못했어요.', 'error');
      return;
    }
    if (q) q.finalReview = data.finalReview;
    const fq = findFeedQuestion(id);
    if (fq) { fq.finalReview = data.finalReview; replaceCardInFeed(fq); }
    if (state.currentDetail && Number(state.currentDetail.id) === id) {
      state.currentDetail.finalReview = data.finalReview;
      renderDetailSummary();
      renderAuthorTools();
      const commentsEl = $('#detail-comments');
      if (commentsEl) commentsEl.scrollIntoView({ behavior: 'smooth', block: 'nearest' });
    }
    toast(data.message || '✅ 최종 후기를 남겼어요!', 'success');
  }

  async function deleteFinal(id) {
    const pw = state.secrets.get(Number(id));
    if (!pw) { toast('질문자 비밀번호를 먼저 확인해 주세요.', 'error'); return; }
    if (!window.confirm('최종 선택 후기를 삭제할까요?')) return;
    const res = await api(`/api/questions/${id}/final/delete`, { method: 'POST', body: { password: pw } });
    if (res.data && res.data.ok) {
      const q = state.currentDetail;
      if (q && Number(q.id) === Number(id)) q.finalReview = null;
      const fq = findFeedQuestion(id);
      if (fq) { fq.finalReview = null; replaceCardInFeed(fq); }
      if (q) { renderDetailSummary(); renderAuthorTools(); }
      toast('최종 후기를 삭제했어요.');
    } else {
      toast(res.data.message || '최종 후기를 삭제하지 못했어요.', 'error');
    }
  }

  // ───────────── 공유 ─────────────
  async function shareQuestion(id) {
    const url = `${location.origin}/q/${id}`;
    let copied = false;
    try {
      if (navigator.clipboard && navigator.clipboard.writeText) {
        await navigator.clipboard.writeText(url);
        copied = true;
      }
    } catch (e) { copied = false; }
    if (!copied) {
      try {
        const ta = document.createElement('textarea');
        ta.value = url;
        ta.style.position = 'fixed';
        ta.style.opacity = '0';
        document.body.appendChild(ta);
        ta.focus();
        ta.select();
        copied = document.execCommand('copy');
        ta.remove();
      } catch (e) { copied = false; }
    }
    toast(copied ? '🔗 공유 링크를 복사했어요!' : `공유 링크: ${url}`, copied ? 'success' : '');
  }

  // ───────────── 이벤트 바인딩 ─────────────
  function bindEvents() {
    // 필터 / 정렬
    $('#category-filters').addEventListener('click', (e) => {
      const btn = e.target.closest('.filter-chip');
      if (!btn) return;
      state.category = btn.dataset.category || 'all';
      updateFilterState();
      loadFeed();
    });
    $$('.sort-btn').forEach((btn) => {
      btn.addEventListener('click', () => {
        state.sort = btn.dataset.sort || 'hot';
        updateFilterState();
        loadFeed();
      });
    });
    $('#retry-feed').addEventListener('click', loadFeed);

    // 작성 모달 열기
    ['#open-create', '#hero-create'].forEach((sel) => {
      const el = $(sel);
      if (el) el.addEventListener('click', () => openCreateModal());
    });
    const feedEmptyBtn = $('#feed-empty [data-open-create]');
    if (feedEmptyBtn) feedEmptyBtn.addEventListener('click', () => openCreateModal());

    // 모달 닫기 (버튼 / 배경)
    document.addEventListener('click', (e) => {
      const closer = e.target.closest('[data-close-modal]');
      if (closer) {
        closeModal(closer.dataset.closeModal);
        return;
      }
      if (e.target.classList && e.target.classList.contains('modal-backdrop')) {
        closeModal(e.target.id);
      }
    });
    $('#detail-back').addEventListener('click', closeDetail);
    $('#detail-share').addEventListener('click', () => { if (state.currentDetail) shareQuestion(state.currentDetail.id); });
    $('#detail-report').addEventListener('click', () => { if (state.currentDetail) openReport({ type: 'question', id: state.currentDetail.id }); });
    $('#footer-top').addEventListener('click', () => window.scrollTo({ top: 0, behavior: 'smooth' }));

    // 동적 버튼 공통 클릭
    document.addEventListener('click', (e) => {
      const actionEl = e.target.closest('[data-action]');
      if (!actionEl) return;
      const action = actionEl.dataset.action;
      if (action === 'vote') {
        handleVote(actionEl.dataset.id, actionEl.dataset.choice, actionEl);
      } else if (action === 'detail') {
        if (actionEl.classList.contains('card-title') && e.type === 'keydown') e.preventDefault();
        openDetail(actionEl.dataset.id);
      } else if (action === 'share') {
        shareQuestion(actionEl.dataset.id);
      } else if (action === 'report') {
        openReport({ type: 'question', id: Number(actionEl.dataset.id) });
      } else if (action === 'report-comment') {
        openReport({ type: 'comment', commentId: Number(actionEl.dataset.commentId), id: Number(actionEl.dataset.id) });
      } else if (action === 'like-comment') {
        likeComment(actionEl.dataset.commentId, actionEl.dataset.id);
      } else if (action === 'close-detail') {
        closeDetail();
      } else if (action === 'unlock-author') {
        unlockAuthor(actionEl.dataset.id);
      } else if (action === 'edit-question') {
        if (state.currentDetail) openCreateModal(state.currentDetail);
      } else if (action === 'delete-question') {
        deleteQuestion(actionEl.dataset.id);
      } else if (action === 'delete-final') {
        deleteFinal(actionEl.dataset.id);
      }
    });

    // 키보드: role=button 제목, Escape 닫기
    document.addEventListener('keydown', (e) => {
      if (e.key === 'Escape') {
        const open = $$('.modal-backdrop')
          .filter((m) => !m.hidden)
          .sort((a, b) => (Number(getComputedStyle(b).zIndex) || 100) - (Number(getComputedStyle(a).zIndex) || 100))[0];
        if (open) closeModal(open.id);
        return;
      }
      if ((e.key === 'Enter' || e.key === ' ') && e.target.matches && e.target.matches('[role="button"][data-action]')) {
        e.preventDefault();
        e.target.click();
      }
    });

    // 댓글 정렬 / 댓글 쪽 선택 (동적)
    document.addEventListener('click', (e) => {
      const sortBtn = e.target.closest('[data-sort-comments]');
      if (sortBtn) {
        state.detailSort = sortBtn.dataset.sortComments || 'best';
        renderComments();
        return;
      }
      const sideBtn = e.target.closest('[data-side-choice]');
      if (sideBtn) {
        state.detailCommentChoice = sideBtn.dataset.sideChoice || null;
        renderComments();
        const input = $('#detail-comment-input');
        if (input) input.focus();
      }
    });

    // 폼 제출 (동적 포함)
    document.addEventListener('submit', (e) => {
      const form = e.target;
      if (form.id === 'create-form') {
        e.preventDefault();
        submitCreateForm(form);
      } else if (form.dataset.form === 'quick-comment') {
        e.preventDefault();
        submitQuickComment(form);
      } else if (form.dataset.form === 'detail-comment') {
        e.preventDefault();
        submitDetailComment(form);
      } else if (form.dataset.form === 'final') {
        e.preventDefault();
        saveFinal(form);
      } else if (form.id === 'report-form') {
        e.preventDefault();
        submitReportForm(form);
      }
    });

    // 입력 시 에러 지우기 / 글자 수 갱신
    $('#create-form').addEventListener('input', (e) => {
      const input = e.target;
      if (input.classList) input.classList.remove('has-error');
      const key = Object.keys(FIELD_INPUT).find((k) => FIELD_INPUT[k] === input.id);
      if (key) {
        const errEl = $(`#create-form [data-error-for="${key}"]`);
        if (errEl) errEl.textContent = '';
      }
      updateCounters();
    });
    $('#f-password').addEventListener('input', (e) => {
      e.target.value = e.target.value.replace(/[^0-9]/g, '').slice(0, 4);
    });

    // 작성 모달에서 Enter로 textarea가 아닌 input 제출 시 자연스럽게 submit됨
    // 공유 카드 메타(동적 상세 제목은 문서 title에 반영)
  }

  async function init() {
    bindEvents();
    initAds();
    await Promise.allSettled([loadConfig(), loadFeed()]);
    updateCounters();
    const qid = new URLSearchParams(location.search).get('q');
    if (qid && /^\d+$/.test(qid)) openDetail(Number(qid), { updateUrl: false });
  }

  if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', init);
  } else {
    init();
  }

  // 테스트/디버그용 최소 노출 (비밀값 없음)
  window.PickApp = {
    state,
    openDetail,
    closeDetail,
    openCreateModal,
    loadFeed,
  };
})();
