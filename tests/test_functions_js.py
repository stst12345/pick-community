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
    py_src = (ROOT / "local_server.py").read_text(encoding="utf-8")

    print("\n[1. JS 문법 검사 — QuickJS]")
    ctx = quickjs.Context()
    for name, src in [("app.js", app_src), ("functions/api/[[path]].js", api_src), ("functions/q/[id].js", share_src)]:
        cleaned = re.sub(r"^export\s+", "", src, flags=re.M)
        try:
            ctx.eval("(function(){ 'use strict';\n" + cleaned + "\n})")
            check_true(f"{name} 문법", True)
        except Exception as e:
            check_true(f"{name} 문법", False, str(e))

    print("\n[2. Functions 공통 검증 헬퍼]")
    fctx = quickjs.Context()
    fn_src = re.sub(r"^export\s+", "", api_src, flags=re.M)
    wrapped = "(function(){\n" + fn_src + "\nreturn { pct, cleanLine, cleanMemo, textIsBanned, validVoter, validateQuestionPayload, validateComment, categoryLabel, passwordMatches };\n})()"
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
        "ca-pub-3132562341790872", "0000000001", "0000000002", "0000000003",
    ]
    for token in required:
        check_true(f"JS Functions에 {token}", token in api_src)
        check_true(f"local_server.py에 {token}", token in py_src)
    check_true("JS route questions/:id", r"\/api\/questions\/(\d+)" in api_src)
    check_true("JS route comments/:id", r"\/api\/comments\/(\d+)" in api_src)
    check_true("JS Functions는 enabled:false placeholder 설정", "enabled: false" in api_src)
    check_true("index.html은 enabled:false placeholder 설정", "enabled: false" in html_src)
    check_true("index.html에 광고 슬롯 3개", all(f'data-ad-slot="{s}"' in html_src for s in ["0000000001", "0000000002", "0000000003"]))
    check_true("index.html에 Turnstile 컨테이너", 'id="create-turnstile"' in html_src)
    check_true("index.html에 허니팟", 'id="f-website"' in html_src)
    check_true("app.js ad request 가드", "function cfgSlotEnabled" in app_src and "function activateAd" in app_src)
    check_true("app.js 클립보드 공유", "navigator.clipboard" in app_src and "/q/${id}" in app_src)
    check_true("privacy.html AdSense·Turnstile 고지", "AdSense" in (ROOT / "public/privacy.html").read_text(encoding="utf-8") and "Turnstile" in (ROOT / "public/privacy.html").read_text(encoding="utf-8"))
    check_true("wrangler.toml D1 binding DB", 'binding = "DB"' in (ROOT / "wrangler.toml").read_text(encoding="utf-8"))
    check_true("seed.sql 질문 28개", sum(1 for line in (ROOT / "seed.sql").read_text(encoding="utf-8").splitlines() if line.startswith("INSERT OR IGNORE INTO questions")) == 28)

    print(f"\n{'='*52}\n총 {passes + len(fails)}건 — PASS {passes} / FAIL {len(fails)}")
    if fails:
        print("실패:", ", ".join(fails))
        sys.exit(1)


if __name__ == "__main__":
    main()
