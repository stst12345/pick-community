/* 🛡️ 픽! 결정소 — 관리자 페이지 스크립트 (/admin) */
(function () {
  'use strict';

  const state = {
    tab: 'reports',
    reportStatus: 'open',
    questionStatus: 'all',
    questionSearch: '',
    commentStatus: 'all',
    commentSearch: '',
    stats: null,
    busy: false,
  };

  const $ = (sel) => document.querySelector(sel);
  const loginView = $('#login-view');
  const dashView = $('#dash-view');
  const toastEl = $('#toast');
  let toastTimer = null;

  function escapeHtml(value) {
    return String(value == null ? '' : value)
      .replace(/&/g, '&amp;')
      .replace(/</g, '&lt;')
      .replace(/>/g, '&gt;')
      .replace(/"/g, '&quot;')
      .replace(/'/g, '&#39;');
  }

  function num(value) {
    return Number(value || 0).toLocaleString('ko-KR');
  }

  function formatDate(iso) {
    if (!iso) return '';
    const d = new Date(iso);
    if (Number.isNaN(d.getTime())) return String(iso).slice(0, 16).replace('T', ' ');
    const pad = (n) => String(n).padStart(2, '0');
    return `${pad(d.getMonth() + 1)}.${pad(d.getDate())} ${pad(d.getHours())}:${pad(d.getMinutes())}`;
  }

  function toast(message, isError) {
    if (!message) return;
    toastEl.textContent = message;
    toastEl.classList.toggle('is-error', !!isError);
    toastEl.hidden = false;
    clearTimeout(toastTimer);
    toastTimer = setTimeout(() => { toastEl.hidden = true; }, 3200);
  }

  async function api(path, options) {
    const opts = Object.assign({ credentials: 'same-origin', headers: {} }, options || {});
    if (opts.body && typeof opts.body !== 'string') {
      opts.body = JSON.stringify(opts.body);
      opts.headers['Content-Type'] = 'application/json';
    }
    const res = await fetch(path, opts);
    let data = null;
    try { data = await res.json(); } catch (err) { data = null; }
    if (res.status === 401 && path !== '/api/admin/login') {
      showLogin();
      throw new Error('관리자 로그인이 필요해요.');
    }
    if (!res.ok || !data || data.ok === false) {
      throw new Error((data && data.message) || '요청을 처리하지 못했어요.');
    }
    return data;
  }

  // ───────── 화면 전환 ─────────
  function showLogin() {
    dashView.hidden = true;
    loginView.hidden = false;
    const pw = $('#admin-password');
    if (pw) pw.value = '';
  }

  function showDashboard() {
    loginView.hidden = true;
    $('#login-error').hidden = true;
    dashView.hidden = false;
  }

  // ───────── 로그인 ─────────
  const loginForm = $('#login-form');
  loginForm.addEventListener('submit', async (event) => {
    event.preventDefault();
    const errorEl = $('#login-error');
    const submit = $('#login-submit');
    const username = $('#admin-username').value.trim();
    const password = $('#admin-password').value;
    errorEl.hidden = true;
    if (!username || !password) {
      errorEl.textContent = '아이디와 비밀번호를 모두 입력해 주세요.';
      errorEl.hidden = false;
      return;
    }
    submit.disabled = true;
    submit.textContent = '확인 중…';
    try {
      await api('/api/admin/login', { method: 'POST', body: { username, password } });
      $('#admin-password').value = '';
      showDashboard();
      toast('로그인했어요.');
      await refreshAll();
    } catch (err) {
      errorEl.textContent = err.message || '로그인하지 못했어요.';
      errorEl.hidden = false;
      $('#admin-password').value = '';
      $('#admin-password').focus();
    } finally {
      submit.disabled = false;
      submit.textContent = '로그인';
    }
  });

  $('#logout-btn').addEventListener('click', async () => {
    try {
      await api('/api/admin/logout', { method: 'POST', body: {} });
    } catch (err) { /* 이미 만료된 경우도 로그인 화면으로 */ }
    showLogin();
    toast('로그아웃했어요.');
  });

  $('#refresh-btn').addEventListener('click', () => refreshAll(true));

  // ───────── 탭 ─────────
  const tabs = Array.from(document.querySelectorAll('.tab'));
  tabs.forEach((tab) => {
    tab.addEventListener('click', () => {
      const name = tab.dataset.tab;
      if (state.tab === name) return;
      state.tab = name;
      tabs.forEach((t) => {
        const on = t.dataset.tab === name;
        t.classList.toggle('is-active', on);
        t.setAttribute('aria-selected', on ? 'true' : 'false');
      });
      ['reports', 'questions', 'comments'].forEach((key) => {
        const panel = document.getElementById(`panel-${key}`);
        if (panel) panel.hidden = key !== name;
      });
      loadTab();
    });
  });

  // ───────── 요약 ─────────
  function renderStats(stats) {
    const cards = [
      { label: '질문', value: stats.questionCount, sub: `공개 ${num(stats.activeQuestionCount)} · 숨김 ${num(stats.hiddenQuestionCount)} · 삭제 ${num(stats.deletedQuestionCount)}` },
      { label: '투표', value: stats.voteCount, sub: '공개 질문 기준 누적' },
      { label: '댓글', value: stats.commentCount, sub: `숨김 ${num(stats.hiddenCommentCount)} · 최종후기 ${num(stats.finalCount)}` },
      { label: '미처리 신고', value: stats.openReportCount, sub: `처리됨 ${num(stats.doneReportCount)} · 전체 ${num(stats.reportCount)}`, alert: stats.openReportCount > 0 },
    ];
    $('#stats').innerHTML = cards.map((c) => `
      <div class="stat${c.alert ? ' is-alert' : ''}">
        <div class="stat-label">${escapeHtml(c.label)}</div>
        <div class="stat-value">${num(c.value)}</div>
        <div class="stat-sub">${escapeHtml(c.sub)}</div>
      </div>`).join('');
    const reportCount = $('#count-reports');
    reportCount.textContent = num(stats.openReportCount);
    reportCount.dataset.empty = stats.openReportCount > 0 ? 'false' : 'true';
  }

  async function loadStats() {
    const data = await api('/api/admin/overview');
    state.stats = data.stats;
    renderStats(data.stats);
  }

  // ───────── 신고 관리 ─────────
  function renderReports(data) {
    const list = $('#reports-list');
    $('#reports-note').textContent = `미처리 ${num(data.counts.open)} · 처리됨 ${num(data.counts.resolved)} · 전체 ${num(data.counts.all)}`;
    if (!data.reports.length) {
      list.innerHTML = '<div class="empty">해당하는 신고가 없어요. 깨끗한 상태예요 ✨</div>';
      return;
    }
    list.innerHTML = data.reports.map((r) => {
      const open = r.status === 'open';
      const statusBadge = open
        ? '<span class="badge badge-open">미처리</span>'
        : `<span class="badge badge-resolved">${r.status === 'dismissed' ? '무시됨' : '처리됨'}</span>`;
      const targetBadge = `<span class="badge badge-target-${r.targetType}">${escapeHtml(r.targetLabel)} 신고</span>`;
      const quote = r.comment
        ? `<blockquote class="card-quote${r.comment.isHidden ? ' is-hidden' : ''}">
             <span class="card-quote-label">신고된 댓글${r.comment.isHidden ? ' (숨김)' : ''}</span>
             ${escapeHtml(r.comment.body)}
           </blockquote>`
        : '';
      const detail = r.detail ? `<p class="card-detail">신고 내용: ${escapeHtml(r.detail)}</p>` : '';
      const actions = open ? `
        <div class="card-actions">
          <button class="btn btn-sm" type="button" data-action="resolve" data-mode="hide" data-id="${r.id}">
            ${r.targetType === 'comment' ? '댓글 숨기기' : '질문 숨기기'}
          </button>
          <button class="btn btn-sm btn-danger" type="button" data-action="resolve" data-mode="delete" data-id="${r.id}">
            ${r.targetType === 'comment' ? '댓글 삭제' : '질문 삭제'}
          </button>
          <button class="btn btn-sm btn-ghost" type="button" data-action="resolve" data-mode="dismiss" data-id="${r.id}">신고 무시</button>
        </div>` : '';
      const sameTarget = r.reportCount > 1 ? `<span class="card-note">같은 대상 신고 ${num(r.reportCount)}건</span>` : '';
      return `
        <article class="card${open ? '' : ' is-muted'}">
          <div class="card-head">
            ${targetBadge}
            <span class="badge">${escapeHtml(r.reasonLabel)}</span>
            ${statusBadge}
            <span class="card-time">${escapeHtml(formatDate(r.createdAt))}</span>
          </div>
          <h3 class="card-title"><a href="/q/${r.questionId}" target="_blank" rel="noopener">${escapeHtml(r.question.question)}</a></h3>
          ${quote}
          ${detail}
          <div class="card-meta">
            <span>질문 #${r.questionId}</span>
            <span>${escapeHtml(r.question.categoryLabel || '')}</span>
            ${r.question.status !== 'active' ? `<span>질문 상태: ${escapeHtml(r.question.status)}</span>` : ''}
            ${sameTarget}
          </div>
          ${actions}
        </article>`;
    }).join('');
  }

  async function loadReports() {
    const list = $('#reports-list');
    list.innerHTML = '<div class="loading">불러오는 중…</div>';
    const data = await api(`/api/admin/reports?status=${encodeURIComponent(state.reportStatus)}`);
    renderReports(data);
  }

  // ───────── 질문 관리 ─────────
  function renderQuestions(data) {
    const list = $('#questions-list');
    const total = Number.isFinite(data.total) ? data.total : data.questions.length;
    $('#questions-note').textContent = total > data.questions.length
      ? `최근 ${num(data.questions.length)}건 / 전체 ${num(total)}건`
      : `${num(total)}건`;
    if (!data.questions.length) {
      list.innerHTML = '<div class="empty">조건에 맞는 질문이 없어요.</div>';
      return;
    }
    list.innerHTML = data.questions.map((q) => {
      const badge = q.status === 'active'
        ? '<span class="badge badge-active">공개</span>'
        : q.status === 'hidden'
          ? '<span class="badge badge-hidden">숨김</span>'
          : '<span class="badge badge-deleted">삭제</span>';
      const actions = q.status === 'active'
        ? `<button class="btn btn-sm" type="button" data-action="question-status" data-mode="hidden" data-id="${q.id}">숨기기</button>
           <button class="btn btn-sm btn-danger" type="button" data-action="question-status" data-mode="deleted" data-id="${q.id}">삭제</button>`
        : q.status === 'hidden'
          ? `<button class="btn btn-sm" type="button" data-action="question-status" data-mode="active" data-id="${q.id}">복구</button>
             <button class="btn btn-sm btn-danger" type="button" data-action="question-status" data-mode="deleted" data-id="${q.id}">삭제</button>`
          : '<span class="card-note">삭제된 질문은 되살릴 수 없어요</span>';
      const context = q.context ? `<p class="card-detail">${escapeHtml(q.context)}</p>` : '';
      return `
        <article class="card${q.status === 'active' ? '' : ' is-muted'}">
          <div class="card-head">
            <span class="badge">${escapeHtml(q.categoryLabel)}</span>
            ${badge}
            ${q.openReportCount ? `<span class="badge badge-open">신고 ${num(q.openReportCount)}</span>` : ''}
            <span class="card-time">${escapeHtml(formatDate(q.createdAt))}</span>
          </div>
          <h3 class="card-title"><a href="/q/${q.id}" target="_blank" rel="noopener">${escapeHtml(q.question)}</a></h3>
          <div class="card-ab">
            <span class="ab-chip is-a"><b>A</b> ${escapeHtml(q.optionA.name)} · ${escapeHtml(q.optionA.detail)}</span>
            <span class="ab-chip is-b"><b>B</b> ${escapeHtml(q.optionB.name)} · ${escapeHtml(q.optionB.detail)}</span>
          </div>
          ${context}
          <div class="card-meta">
            <span>투표 ${num(q.totalVotes)}</span>
            <span>댓글 ${num(q.commentCount)}${q.hiddenCommentCount ? ` (숨김 ${num(q.hiddenCommentCount)})` : ''}</span>
            <span>질문 #${q.id}</span>
          </div>
          <div class="card-actions">${actions}</div>
        </article>`;
    }).join('');
  }

  async function loadQuestions() {
    const list = $('#questions-list');
    list.innerHTML = '<div class="loading">불러오는 중…</div>';
    const params = new URLSearchParams({ status: state.questionStatus });
    if (state.questionSearch) params.set('search', state.questionSearch);
    const data = await api(`/api/admin/questions?${params.toString()}`);
    renderQuestions(data);
  }

  // ───────── 댓글 관리 ─────────
  function renderComments(data) {
    const list = $('#comments-list');
    const total = Number.isFinite(data.total) ? data.total : data.comments.length;
    $('#comments-note').textContent = total > data.comments.length
      ? `최근 ${num(data.comments.length)}건 / 전체 ${num(total)}건`
      : `${num(total)}건`;
    if (!data.comments.length) {
      list.innerHTML = '<div class="empty">조건에 맞는 댓글이 없어요.</div>';
      return;
    }
    list.innerHTML = data.comments.map((c) => {
      const badge = c.isHidden
        ? '<span class="badge badge-hidden">숨김</span>'
        : '<span class="badge badge-active">공개</span>';
      const actions = c.isHidden
        ? `<button class="btn btn-sm" type="button" data-action="comment-status" data-mode="restore" data-id="${c.id}">복구</button>
           <button class="btn btn-sm btn-danger" type="button" data-action="comment-delete" data-id="${c.id}">삭제</button>`
        : `<button class="btn btn-sm" type="button" data-action="comment-status" data-mode="hide" data-id="${c.id}">숨기기</button>
           <button class="btn btn-sm btn-danger" type="button" data-action="comment-delete" data-id="${c.id}">삭제</button>`;
      const choice = c.choice ? `<span class="badge">${c.choice} 선택</span>` : '';
      return `
        <article class="card${c.isHidden ? ' is-muted' : ''}">
          <div class="card-head">
            ${badge}
            ${choice}
            <span class="card-time">${escapeHtml(formatDate(c.createdAt))}</span>
          </div>
          <p class="card-title" style="font-weight:700">${escapeHtml(c.body)}</p>
          <div class="card-meta">
            <span>질문: ${escapeHtml(c.question)}</span>
            <span>공감 ${num(c.likes)}</span>
            <span>댓글 #${c.id}</span>
            ${c.questionStatus !== 'active' ? `<span>질문 상태: ${escapeHtml(c.questionStatus)}</span>` : ''}
          </div>
          <div class="card-actions">${actions}</div>
        </article>`;
    }).join('');
  }

  async function loadComments() {
    const list = $('#comments-list');
    list.innerHTML = '<div class="loading">불러오는 중…</div>';
    const params = new URLSearchParams({ status: state.commentStatus });
    if (state.commentSearch) params.set('search', state.commentSearch);
    const data = await api(`/api/admin/comments?${params.toString()}`);
    renderComments(data);
  }

  // ───────── 로딩 ─────────
  function loadTab() {
    const jobs = {
      reports: loadReports,
      questions: loadQuestions,
      comments: loadComments,
    };
    const job = jobs[state.tab] || loadReports;
    return job().catch((err) => {
      if (err && err.message === '관리자 로그인이 필요해요.') return;
      toast(err.message || '목록을 불러오지 못했어요.', true);
    });
  }

  async function refreshAll(announce) {
    try {
      await loadStats();
      await loadTab();
      if (announce) toast('최신 상태로 새로고침했어요.');
    } catch (err) {
      if (err && err.message === '관리자 로그인이 필요해요.') return;
      toast(err.message || '불러오지 못했어요.', true);
    }
  }

  // ───────── 동작 ─────────
  async function runAction(btn) {
    if (state.busy) return;
    const action = btn.dataset.action;
    const id = btn.dataset.id;
    const mode = btn.dataset.mode;
    let path = '';
    let method = 'POST';
    let body = {};
    if (action === 'resolve') {
      path = `/api/admin/reports/${id}/resolve`;
      body = { action: mode };
      if (mode === 'delete' && !window.confirm('신고된 대상을 삭제할까요? 되돌릴 수 없어요.')) return;
    } else if (action === 'question-status') {
      if (mode === 'deleted') {
        path = `/api/admin/questions/${id}`;
        method = 'DELETE';
        if (!window.confirm('이 질문을 삭제할까요? 공개 목록에서 영구히 빠져요.')) return;
      } else {
        path = `/api/admin/questions/${id}/${mode === 'hidden' ? 'hide' : 'restore'}`;
      }
    } else if (action === 'comment-status') {
      path = `/api/admin/comments/${id}/${mode}`;
    } else if (action === 'comment-delete') {
      path = `/api/admin/comments/${id}`;
      method = 'DELETE';
      if (!window.confirm('이 댓글을 삭제할까요? 되돌릴 수 없어요.')) return;
    } else {
      return;
    }
    state.busy = true;
    btn.disabled = true;
    try {
      const data = await api(path, { method, body });
      toast(data.message || '처리했어요.');
      await refreshAll();
    } catch (err) {
      if (err && err.message !== '관리자 로그인이 필요해요.') toast(err.message || '처리하지 못했어요.', true);
    } finally {
      state.busy = false;
      btn.disabled = false;
    }
  }

  ['#reports-list', '#questions-list', '#comments-list'].forEach((sel) => {
    document.querySelector(sel).addEventListener('click', (event) => {
      const btn = event.target.closest('button[data-action]');
      if (btn) runAction(btn);
    });
  });

  // ───────── 필터 · 검색 ─────────
  document.querySelectorAll('[data-report-status]').forEach((btn) => {
    btn.addEventListener('click', () => {
      state.reportStatus = btn.dataset.reportStatus;
      document.querySelectorAll('[data-report-status]').forEach((b) => b.classList.toggle('is-active', b === btn));
      loadTab();
    });
  });

  document.querySelectorAll('[data-question-status]').forEach((btn) => {
    btn.addEventListener('click', () => {
      state.questionStatus = btn.dataset.questionStatus;
      document.querySelectorAll('[data-question-status]').forEach((b) => b.classList.toggle('is-active', b === btn));
      loadTab();
    });
  });

  document.querySelectorAll('[data-comment-status]').forEach((btn) => {
    btn.addEventListener('click', () => {
      state.commentStatus = btn.dataset.commentStatus;
      document.querySelectorAll('[data-comment-status]').forEach((b) => b.classList.toggle('is-active', b === btn));
      loadTab();
    });
  });

  let searchTimer = null;
  function bindSearch(formSel, inputSel, key) {
    const form = $(formSel);
    const input = $(inputSel);
    form.addEventListener('submit', (event) => {
      event.preventDefault();
      commit();
    });
    input.addEventListener('input', () => {
      clearTimeout(searchTimer);
      searchTimer = setTimeout(commit, 320);
    });
    function commit() {
      state[key] = input.value.trim();
      loadTab();
    }
  }
  bindSearch('#question-search-form', '#question-search', 'questionSearch');
  bindSearch('#comment-search-form', '#comment-search', 'commentSearch');

  // ───────── 시작 ─────────
  async function boot() {
    try {
      await api('/api/admin/me');
      showDashboard();
      await refreshAll();
    } catch (err) {
      showLogin();
      if (err && err.message && err.message !== '관리자 로그인이 필요해요.') {
        toast(err.message, true);
      }
    }
  }

  boot();
})();
