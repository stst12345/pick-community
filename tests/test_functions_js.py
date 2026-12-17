#!/usr/bin/env python3
"""Cloudflare Functions JS 문법·공통 로직·정적 패리티 검사 (Node 없이 QuickJS 사용).

실행: python3 tests/test_functions_js.py
"""
from __future__ import annotations

import pathlib
import re
import sys

import quickjs

ROOT = pathlib.Path(__file__).resolve().parent.parent
passes = 0
fails: list[str] = []


def check(name, got, want):
    global passes
    if got == want:
        passes += 1
        print(f"  PASS {name}: {got}")
    else:
        fails.append(name)
        print(f"  FAIL {name}: {got} (기대 {want})")


def check_true(name, cond, detail=""):
    global passes
    if cond:
        passes += 1
        print(f"  PASS {name}" + (f" — {detail}" if detail else ""))
    else:
        fails.append(name)
        print(f"  FAIL {name}" + (f" — {detail}" if detail else ""))


def jsval(ctx, expr):
    return ctx.eval(f"JSON.stringify({expr})")


def parse_json(s):
    import json
    return json.loads(s)


def main():
    api_src = (ROOT / "functions/api/[[path]].js").read_text(encoding="utf-8")
    share_src = (ROOT / "functions/q/[id].js").read_text(encoding="utf-8")
    app_src = (ROOT / "public/app.js").read_text(encoding="utf-8")
    html_src = (ROOT / "public/index.html").read_text(encoding="utf-8")
    admin_js = (ROOT / "public/admin.js").read_text(encoding="utf-8")
    admin_html = (ROOT / "public/admin.html").read_text(encoding="utf-8")
    admin_css = (ROOT / "public/admin.css").read_text(encoding="utf-8")
    py_src = (ROOT / "local_server.py").read_text(encoding="utf-8")

    print("\n[1. JS 문법 검사 — QuickJS]")
    ctx = quickjs.Context()
    for name, src in [("app.js", app_src), ("admin.js", admin_js), ("functions/api/[[path]].js", api_src), ("functions/q/[id].js", share_src)]:
        cleaned = re.sub(r"^export\s+", "", src, flags=re.M)
        try:
            ctx.eval("(function(){ 'use strict';\n" + cleaned + "\n})")
            check_true(f"{name} 문법", True)
        except Exception as e:
            check_true(f"{name} 문법", False, str(e))

    print("\n[2. Functions 공통 검증 헬퍼]")
    fctx = quickjs.Context()
    fn_src = re.sub(r"^export\s+", "", api_src, flags=re.M)
    wrapped = "(function(){\n" + fn_src + "\nreturn { pct, cleanLine, cleanMemo, textIsBanned, validVoter, validateQuestionPayload, validateComment, categoryLabel, CATEGORY_KEYS, CATEGORY_LABELS, passwordMatches, constantTimeEqual, parseCookies, likeTerm, adminConfigured };\n})()"
    try:
        fctx.eval("var P = " + wrapped + ";")
        check("pct(313,128)", parse_json(jsval(fctx, "P.pct(313,128)")), [71, 29])
        check("pct(0,0)", parse_json(jsval(fctx, "P.pct(0,0)")), [50, 50])
        check("pct(1,0)", parse_json(jsval(fctx, "P.pct(1,0)")), [100, 0])
        check("cleanLine 공백 정리", jsval(fctx, "P.cleanLine('  a   b  ', 10)"), '"a b"')
        check("cleanLine 길이 초과 null", jsval(fctx, "P.cleanLine('abcdef', 3)"), "null")
        check("cleanMemo 줄바꿈 정리", jsval(fctx, "P.cleanMemo(' a \\n\\n\\n b ', 10)"), '"a\\n\\nb"')
        check("금칙어 탐지", jsval(fctx, "P.textIsBanned('이건 시발')"), "true")
        check("링크 탐지", jsval(fctx, "P.textIsBanned('https://spam.example')"), "true")
        check("정상 문장 통과", jsval(fctx, "P.textIsBanned('가격과 AS 조건을 비교했어요')"), "false")
        check("voter UUID 허용", jsval(fctx, "P.validVoter('123e4567-e89b-12d3-a456-426614174000')"), '"123e4567-e89b-12d3-a456-426614174000"')
        check("voter 짧은 값 거부", jsval(fctx, "P.validVoter('short')"), "null")
        check("카테고리 라벨", jsval(fctx, "P.categoryLabel('subscription')"), '"💳 구독·요금제"')
        check("카테고리 라벨 relations", jsval(fctx, "P.categoryLabel('relations')"), '"💞 연애·친구·가족"')
        check("카테고리 키 5개", jsval(fctx, "P.CATEGORY_KEYS.length"), "5")
        valid_payload = {
            "question": "커피머신 살까? 카페 갈까?",
            "category": "shopping",
            "optionAName": "커피머신",
            "optionADetail": "12만원",
            "optionBName": "카페",
            "optionBDetail": "하루 4천원",
            "context": "재택 근무",
            "password": "1234",
        }
        js_payload = "JSON.parse(" + repr(__import__("json").dumps(valid_payload, ensure_ascii=False)) + ")"
        # JSON 문자열을 JS 리터럴로 안전하게 전달
        import json as _json
        js_payload = _json.dumps(_json.dumps(valid_payload, ensure_ascii=False))
        check("validateQuestionPayload 정상", parse_json(jsval(fctx, f"P.validateQuestionPayload(JSON.parse({js_payload})).code")), "ok")
        bad_pw = {**valid_payload, "password": "12ab"}
        js_bad = _json.dumps(_json.dumps(bad_pw, ensure_ascii=False))
        check("비밀번호 형식 오류", parse_json(jsval(fctx, f"P.validateQuestionPayload(JSON.parse({js_bad})).code")), "validation")
        check("비밀번호 오류 필드", parse_json(jsval(fctx, f"P.validateQuestionPayload(JSON.parse({js_bad})).errors.password")), "숫자 4자리 비밀번호를 입력해 주세요.")
        banned = {**valid_payload, "question": "이건 시발 광고 질문입니다"}
        js_ban = _json.dumps(_json.dumps(banned, ensure_ascii=False))
        check("질문 금칙어 차단", parse_json(jsval(fctx, f"P.validateQuestionPayload(JSON.parse({js_ban})).code")), "banned_word")
        check("validateComment 정상", parse_json(jsval(fctx, 'P.validateComment({"body":"가격이 더 저렴해요","choice":"A"}).code')), "ok")
        check("validateComment 짧음", parse_json(jsval(fctx, 'P.validateComment({"body":"ㅇ"}).code')), "validation")
        check("validateComment 금칙어", parse_json(jsval(fctx, 'P.validateComment({"body":"시발 그냥 이게 낫지"}).code')), "banned_word")
        check("constantTimeEqual 같음", jsval(fctx, "P.constantTimeEqual(new Uint8Array([1,2,3]), new Uint8Array([1,2,3]))"), "true")
        check("constantTimeEqual 다름", jsval(fctx, "P.constantTimeEqual(new Uint8Array([1,2,3]), new Uint8Array([1,2,4]))"), "false")
        check("constantTimeEqual 길이 다름", jsval(fctx, "P.constantTimeEqual(new Uint8Array([1,2]), new Uint8Array([1,2,3]))"), "false")
        check("parseCookies 분해", parse_json(jsval(fctx, "P.parseCookies('a=1; pick_admin=abc.def; b=2')")),
              {"a": "1", "pick_admin": "abc.def", "b": "2"})
        check("parseCookies 빈 값", parse_json(jsval(fctx, "P.parseCookies('')")), {})
        check("likeTerm 와일드카드 이스케이프", jsval(fctx, "P.likeTerm('50%_a') === '%50\\\\%\\\\_a%'"), "true")
        check("adminConfigured 정상", jsval(fctx, "P.adminConfigured({ADMIN_USERNAME:'fly9496', ADMIN_PASSWORD:'12345678'})"), "true")
        check("adminConfigured 짧은 비밀번호 거부", jsval(fctx, "P.adminConfigured({ADMIN_USERNAME:'fly9496', ADMIN_PASSWORD:'1234'})"), "false")
        check("adminConfigured 아이디 없음 거부", jsval(fctx, "P.adminConfigured({ADMIN_USERNAME:'', ADMIN_PASSWORD:'12345678'})"), "false")
    except Exception as e:
        check_true("Functions 헬퍼 실행", False, str(e))

    print("\n[3. 공유 페이지 JS 이스케이프]")
    sctx = quickjs.Context()
    share_clean = re.sub(r"^export\s+", "", share_src, flags=re.M)
    try:
        sctx.eval("(function(){\n" + share_clean + "\nreturn { esc };\n})()")
        sctx2 = quickjs.Context()
        # 위 IIFE는 반환값을 버리므로 전역으로 받는다
        sctx2.eval("var S = (function(){\n" + share_clean + "\nreturn { esc };\n})();")
        check("HTML 이스케이프", jsval(sctx2, "S.esc('<script>\"x\"&')"), '"&lt;script&gt;&quot;x&quot;&amp;"')
    except Exception as e:
        check_true("공유 페이지 이스케이프 실행", False, str(e))

    print("\n[4. 로컬 서버 ↔ Pages Functions 정적 패리티]")
    required = [
        "/api/health", "/api/config", "/api/questions",
        "verify", "vote", "comments", "final/delete", "report", "like",
        "ca-pub-3132562341790872", "4749390953", "9646494416", "8199670470",
    ]
    for token in required:
        check_true(f"JS Functions에 {token}", token in api_src)
        check_true(f"local_server.py에 {token}", token in py_src)
    check_true("JS route questions/:id", r"\/api\/questions\/(\d+)" in api_src)
    check_true("JS route comments/:id", r"\/api\/comments\/(\d+)" in api_src)
    check_true("JS Functions는 adsense enabled:true 실슬롯", "enabled: true" in api_src)
    check_true("index.html은 adsense enabled:true 실슬롯", "enabled: true" in html_src)
    check_true("index.html에 광고 슬롯 3개", all(f'data-ad-slot="{s}"' in html_src for s in ["4749390953", "9646494416", "8199670470"]))
    check_true("index.html에 Turnstile 컨테이너", 'id="create-turnstile"' in html_src)
    check_true("index.html에 허니팟", 'id="f-website"' in html_src)
    check_true("app.js ad request 가드", "function cfgSlotEnabled" in app_src and "function activateAd" in app_src)
    check_true("app.js 클립보드 공유", "navigator.clipboard" in app_src and "/q/${id}" in app_src)
    check_true("privacy.html AdSense·Turnstile 고지", "AdSense" in (ROOT / "public/privacy.html").read_text(encoding="utf-8") and "Turnstile" in (ROOT / "public/privacy.html").read_text(encoding="utf-8"))
    check_true("wrangler.toml D1 binding DB", 'binding = "DB"' in (ROOT / "wrangler.toml").read_text(encoding="utf-8"))
    check_true("seed.sql 질문 58개", sum(1 for line in (ROOT / "seed.sql").read_text(encoding="utf-8").splitlines() if line.startswith("INSERT OR IGNORE INTO questions")) == 58)
    rel_sql = (ROOT / "seed_relations.sql").read_text(encoding="utf-8")
    check_true("seed_relations.sql 질문 30개", sum(1 for line in rel_sql.splitlines() if line.startswith("INSERT OR IGNORE INTO questions")) == 30)
    rel_q_ids = [int(m.group(1)) for m in re.finditer(r"INSERT OR IGNORE INTO questions .*?VALUES \((\d+), ", rel_sql)]
    check_true("seed_relations.sql은 질문 id 29~58만", rel_q_ids == list(range(29, 59)), str(rel_q_ids[:3]))
    check_true("JS Functions에 relations", "relations: '💞 연애·친구·가족'" in api_src)
    check_true("local_server.py에 relations", '"relations": "💞 연애·친구·가족"' in py_src)
    check_true("app.js에 relations 라벨", "relations: '💞 연애·친구·가족'" in app_src)
    check_true("index.html에 relations 필터 칩", 'data-category="relations"' in html_src)
    check_true("index.html에 relations 작성 선택지", 'name="category" value="relations"' in html_src)
    check_true("style.css에 relations 배지", ".cat-badge.relations" in (ROOT / "public/style.css").read_text(encoding="utf-8"))
    check_true("schema.sql CHECK에 relations", "'relations'" in (ROOT / "schema.sql").read_text(encoding="utf-8"))
    check_true("sitemap.xml 60 URL", (ROOT / "public/sitemap.xml").read_text(encoding="utf-8").count("<url>") == 60)

    print("\n[5. 관리자(/admin) 라우트 · 보안 패리티]")
    admin_routes = [
        "/api/admin/login", "/api/admin/logout", "/api/admin/me", "/api/admin/overview",
        "/api/admin/reports", "/resolve", "/api/admin/questions", "/api/admin/comments",
    ]
    for token in admin_routes:
        check_true(f"JS Functions에 {token}", token in api_src)
        check_true(f"local_server.py에 {token}", token in py_src)
    check_true("JS 관리자 쿠키 HttpOnly·SameSite=Strict", "HttpOnly" in api_src and "SameSite=Strict" in api_src)
    check_true("Python 관리자 쿠키 HttpOnly·SameSite=Strict", '"HttpOnly"' in py_src and '"SameSite=Strict"' in py_src)
    check_true("JS 아이디+비밀번호 검증", "env.ADMIN_USERNAME" in api_src and "env.ADMIN_PASSWORD" in api_src)
    check_true("local_server 아이디+비밀번호 검증", "ADMIN_USERNAME" in py_src and "admin_password_matches" in py_src)
    check_true("JS 401 인증 게이트", "'unauthorized'" in api_src and "adminSession(request, env)" in api_src)
    check_true("Python 401 인증 게이트", '"unauthorized"' in py_src and "def admin_session" in py_src)
    check_true("admin.html noindex,nofollow", 'content="noindex,nofollow,noarchive,nosnippet"' in admin_html)
    check_true("admin.html 애드센스 미포함", "adsbygoogle" not in admin_html and "googlesyndication" not in admin_html)
    check_true("admin.html 아이디·비밀번호 입력칸", 'id="admin-username"' in admin_html and 'id="admin-password"' in admin_html and 'type="password"' in admin_html)
    check_true("admin.html 탭 3개", all(f'data-tab="{t}"' in admin_html for t in ["reports", "questions", "comments"]))
    check_true("admin.js 로그인·로그아웃 API", "/api/admin/login" in admin_js and "/api/admin/logout" in admin_js)
    check_true("admin.js 401 → 로그인 화면", "res.status === 401" in admin_js and "showLogin" in admin_js)
    check_true("admin.js 숨김·복구·삭제 동작", all(k in admin_js for k in ["data-mode", "comment-delete", "'hide'", "'restore'", "DELETE"]))
    check_true("admin.css 존재", len(admin_css) > 1500 and ".login-card" in admin_css and ".stat" in admin_css)
    check_true("robots.txt /admin 차단", "Disallow: /admin" in (ROOT / "public/robots.txt").read_text(encoding="utf-8"))
    check_true("wrangler.toml ADMIN_USERNAME", 'ADMIN_USERNAME = "fly9496"' in (ROOT / "wrangler.toml").read_text(encoding="utf-8"))
    check_true("비밀번호는 코드·정적 파일에 없음", "local-admin-test-pw" not in admin_js and "local-admin-test-pw" not in admin_html)

    print(f"\n{'='*52}\n총 {passes + len(fails)}건 — PASS {passes} / FAIL {len(fails)}")
    if fails:
        print("실패:", ", ".join(fails))
        sys.exit(1)


if __name__ == "__main__":
    main()
