#!/usr/bin/env python3
"""로컬 SQLite D1 에뮬레이션 API 왕복 테스트.

실행: python3 tests/test_api.py
"""
from __future__ import annotations

import json
import pathlib
import sys
import tempfile
import threading
import urllib.error
import urllib.parse
import urllib.request

ROOT = pathlib.Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT))

from local_server import create_server  # noqa: E402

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


class Client:
    def __init__(self, base):
        self.base = base

    def call(self, path, method="GET", body=None, voter=None, headers=None, raw=False):
        h = dict(headers or {})
        if voter:
            h["X-Voter-Id"] = voter
        data = None
        if body is not None:
            data = json.dumps(body).encode("utf-8")
            h["Content-Type"] = "application/json"
        req = urllib.request.Request(self.base + path, data=data, headers=h, method=method)
        try:
            with urllib.request.urlopen(req, timeout=8) as resp:
                raw_body = resp.read()
                status = resp.status
                resp_headers = dict(resp.headers)
        except urllib.error.HTTPError as e:
            raw_body = e.read()
            status = e.code
            resp_headers = dict(e.headers)
        if raw:
            return status, raw_body, resp_headers
        try:
            return status, json.loads(raw_body.decode("utf-8"))
        except Exception:
            return status, raw_body.decode("utf-8", "replace")


def start_server(db_path=None, **kwargs):
    db = db_path or pathlib.Path(tempfile.mktemp(suffix=".db", prefix="pick-api-"))
    srv = create_server(0, db, fresh=True, **kwargs)
    threading.Thread(target=srv.serve_forever, daemon=True).start()
    return srv, Client(f"http://127.0.0.1:{srv.server_address[1]}"), db


VALID_Q = {
    "question": "테스트용 질문: 이번 달에 커피머신 살까?",
    "category": "shopping",
    "optionAName": "커피머신",
    "optionADetail": "12만원, 매일 아메리카노",
    "optionBName": "카페 이용",
    "optionBDetail": "하루 4,500원, 기다리는 시간",
    "context": "재택 근무 주 4일, 하루 두 잔 마셔요.",
    "password": "1234",
}


def main():
    srv, c, db = start_server()
    V = lambda tag: f"test-voter-{tag}-12345678"

    print("\n[1. health · config]")
    s, d = c.call("/api/health")
    check("health 200", s, 200)
    check("health db ok", d.get("db"), "ok")
    s, d = c.call("/api/config")
    check("config adsense client", d["adsense"]["client"], "ca-pub-3132562341790872")
    check("config top placeholder", d["adsense"]["slots"]["top"], "0000000001")
    check("config mid placeholder", d["adsense"]["slots"]["mid"], "0000000002")
    check("config bottom placeholder", d["adsense"]["slots"]["bottom"], "0000000003")
    check("config turnstile disabled locally", d["turnstileEnabled"], False)
    check("config 4 categories", len(d["categories"]), 4)

    print("\n[2. 씨앗 피드 · 카테고리 · 정렬]")
    s, d = c.call("/api/questions")
    check("목록 200", s, 200)
    check("씨앗 질문 28개", len(d["questions"]), 28)
    check("통계 질문 28", d["stats"]["questionCount"], 28)
    check("통계 투표 8945", d["stats"]["voteCount"], 8945)
    check("통계 댓글 85", d["stats"]["commentCount"], 85)
    check("인기순 1위 = 알뜰폰 질문(id 8)", d["questions"][0]["id"], 8)
    check_true("모든 질문 초기 투표 200~500표", all(200 <= q["totalVotes"] <= 500 for q in d["questions"]),
               f"min={min(q['totalVotes'] for q in d['questions'])} max={max(q['totalVotes'] for q in d['questions'])}")
    check_true("모든 질문 댓글 2개 이상", all(q["commentCount"] >= 2 for q in d["questions"]))
    check_true("최종 후기 있는 씨앗 26개", sum(1 for q in d["questions"] if q["finalReview"]) == 26)
    check_true("퍼센트 합 100", all(q["pctA"] + q["pctB"] == 100 for q in d["questions"]))
    check_true("카테고리 라벨 포함", all(q["categoryLabel"] for q in d["questions"]))
    for cat, expected in [("shopping", 7), ("subscription", 7), ("living", 7), ("gift", 7)]:
        s, fd = c.call(f"/api/questions?category={cat}")
        check(f"카테고리 {cat} = {expected}", len(fd["questions"]), expected)
        check_true(f"카테고리 {cat} 전부 일치", all(q["category"] == cat for q in fd["questions"]))
    s, d = c.call("/api/questions?category=invalid")
    check("잘못된 카테고리 400", s, 400)
    s, nd = c.call("/api/questions?sort=new&limit=5")
    check("최신순 5개", len(nd["questions"]), 5)
    check("최신순 첫 질문 id 1", nd["questions"][0]["id"], 1)
    check_true("최신순 날짜 내림차순", all(
        nd["questions"][i]["createdAt"] >= nd["questions"][i + 1]["createdAt"] for i in range(4)))

    print("\n[3. 상세 조회]")
    s, d = c.call("/api/questions/1")
    q1 = d["question"]
    check("상세 200", s, 200)
    check("id 1 댓글 3개", len(q1["comments"]), 3)
    check("id 1 최종 후기 A", q1["finalReview"]["choice"], "A")
    check_true("상세 댓글 좋아요 내림차순", q1["comments"][0]["likes"] >= q1["comments"][1]["likes"] >= q1["comments"][2]["likes"])
    check("id 1 topComments 2개", len(q1["topComments"]), 2)
    s, d = c.call("/api/questions/99999")
    check("없는 질문 404", s, 404)

    print("\n[4. 투표 · 중복 방지]")
    s, d = c.call("/api/questions/1/vote", "POST", {"choice": "B"}, voter=V("vote1"))
    check("투표 201", s, 201)
    check("투표 후 total 311", d["totalVotes"], 311)
    check("B표 +1 = 127", d["votesB"], 127)
    check("myVote B", d["myVote"], "B")
    check_true("투표 후 퍼센트 합 100", d["pctA"] + d["pctB"] == 100, f"{d['pctA']}/{d['pctB']}")
    check_true("투표 응답에 best 댓글 포함", len(d["topComments"]) == 2)
    s, d = c.call("/api/questions/1/vote", "POST", {"choice": "A"}, voter=V("vote1"))
    check("중복 투표 409", s, 409)
    check("중복 오류 코드", d.get("error"), "already_voted")
    check("중복 시 기존 선택 유지", d.get("myVote"), "B")
    s, d = c.call("/api/questions/1/vote", "POST", {"choice": "C"}, voter=V("vote2"))
    check("잘못된 선택 400", s, 400)
    s, d = c.call("/api/questions/1/vote", "POST", {"choice": "A"})
    check("참여 키 없음 400", s, 400)
    s, d = c.call("/api/questions/1?vid=" + V("vote1"))
    check("상세에 내 투표 반영", d["question"]["myVote"], "B")

    print("\n[5. 댓글 · 금칙어 · 연속 제한]")
    s, d = c.call("/api/questions/1/comments", "POST", {"body": "저도 B로 갔어요. 관리비 생각하면 이게 편해요.", "choice": "B"}, voter=V("cmt1"))
    check("댓글 작성 201", s, 201)
    check("댓글 작성자 익명", d["comment"]["authorNick"], "익명")
    check("댓글 수 4로 증가", d["commentCount"], 4)
    cid = d["comment"]["id"]
    s, d = c.call("/api/questions/1", voter=V("cmt1"))
    check_true("상세 댓글에 새 댓글 반영", any(x["id"] == cid for x in d["question"]["comments"]))
    s, d = c.call("/api/questions/1/comments", "POST", {"body": "이건 시발 광고예요"}, voter=V("cmt2"))
    check("금칙어 댓글 400", s, 400)
    check("금칙어 코드", d.get("error"), "banned_word")
    s, d = c.call("/api/questions/1/comments", "POST", {"body": "이 링크 보세요 https://spam.example"}, voter=V("cmt2"))
    check("링크 댓글 400", s, 400)
    s, d = c.call("/api/questions/1/comments", "POST", {"body": "ㅇ"}, voter=V("cmt2"))
    check("너무 짧은 댓글 400", s, 400)
    s, d = c.call("/api/questions/1/comments", "POST", {"body": "괜찮은 선택이에요", "choice": "X"}, voter=V("cmt2"))
    check("잘못된 댓글 선택 400", s, 400)
    for i in range(3):
        s, d = c.call("/api/questions/2/comments", "POST", {"body": f"연속 댓글 테스트 {i}번째 이유입니다", "choice": "A"}, voter=V("cmt3"))
        check(f"연속 댓글 {i+1} 통과", s, 201)
    s, d = c.call("/api/questions/2/comments", "POST", {"body": "네 번째 댓글은 제한되어야 합니다", "choice": "A"}, voter=V("cmt3"))
    check("연속 댓글 4번째 429", s, 429)
    check("연속 제한 코드", d.get("error"), "rate_limited")
    s, d = c.call("/api/questions/2/comments?sort=new")
    check("댓글 최신순 API", s, 200)
    check_true("최신 댓글 먼저", d["comments"][0]["createdAt"] >= d["comments"][-1]["createdAt"])

    print("\n[6. 댓글 공감 · 신고]")
    s, before = c.call("/api/questions/1")
    old_likes = next(x["likes"] for x in before["question"]["comments"] if x["id"] == 1)
    s, d = c.call("/api/comments/1/like", "POST", {}, voter=V("like1"))
    check("공감 200", s, 200)
    check("좋아요 +1", d["likes"], old_likes + 1)
    s, d = c.call("/api/comments/1/like", "POST", {}, voter=V("like1"))
    check("중복 공감 409", s, 409)
    check("중복 공감 좋아요 유지", d["likes"], old_likes + 1)
    s, d = c.call("/api/questions/1/report", "POST", {"reason": "spam", "detail": "광고 같아요"}, voter=V("rep1"))
    check("질문 신고 201", s, 201)
    s, d = c.call("/api/questions/1/report", "POST", {"reason": "spam"}, voter=V("rep1"))
    check("질문 중복 신고 409", s, 409)
    check("중복 신고 코드", d.get("error"), "already_reported")
    s, d = c.call("/api/comments/1/report", "POST", {"reason": "abuse"}, voter=V("rep1"))
    check("댓글 신고 201", s, 201)
    s, d = c.call("/api/comments/1/report", "POST", {"reason": "abuse"}, voter=V("rep1"))
    check("댓글 중복 신고 409", s, 409)
    s, d = c.call("/api/questions/1/report", "POST", {"reason": "nonsense"}, voter=V("rep2"))
    check("잘못된 신고 사유 400", s, 400)

    print("\n[7. 질문 작성 · 비밀번호 검증 · 수정]")
    s, d = c.call("/api/questions", "POST", {**VALID_Q, "question": "짧음"}, voter=V("author1"))
    check("짧은 질문 400", s, 400)
    check_true("필드 오류 반환", "question" in d.get("fields", {}))
    s, d = c.call("/api/questions", "POST", {**VALID_Q, "password": "12ab"}, voter=V("author1"))
    check("숫자 4자리 아닌 비밀번호 400", s, 400)
    check_true("password 필드 오류", "password" in d.get("fields", {}))
    s, d = c.call("/api/questions", "POST", {**VALID_Q, "optionADetail": "www.spam.com"}, voter=V("author1"))
    check("카드 문구 링크 400", s, 400)
    check("금칙어 코드", d.get("error"), "banned_word")
    s, d = c.call("/api/questions", "POST", {**VALID_Q, "website": "http://bot.example"}, voter=V("author1"))
    check("허니팟 400", s, 400)
    check("허니팟 코드", d.get("error"), "spam")

    s, d = c.call("/api/questions", "POST", VALID_Q, voter=V("author1"))
    check("질문 작성 201", s, 201)
    new_id = d["id"]
    check("새 질문 id 29", new_id, 29)
    check("새 질문 초기 투표 0", d["question"]["totalVotes"], 0)
    check("새 질문 초기 50/50", (d["question"]["pctA"], d["question"]["pctB"]), (50, 50))
    check_true("비밀번호 해시 미노출", "password" not in d["question"] and "passwordHash" not in d["question"])
    s, d = c.call("/api/questions", "POST", {**VALID_Q, "question": "두 번째 질문은 무엇을 살까요?"}, voter=V("author1"))
    check("같은 작성자 두 번째 질문 201", s, 201)
    second_id = d["id"]
    s, d = c.call("/api/questions", "POST", {**VALID_Q, "question": "세 번째 질문은 무엇을 살까요?"}, voter=V("author1"))
    check("같은 작성자 세 번째 질문 201", s, 201)
    s, d = c.call("/api/questions", "POST", {**VALID_Q, "question": "네 번째 질문은 제한되어야 합니다"}, voter=V("author1"))
    check("질문 연속 작성 4번째 429", s, 429)

    s, d = c.call(f"/api/questions/{new_id}/verify", "POST", {"password": "9999"}, voter=V("author1"))
    check("틀린 비밀번호 403", s, 403)
    check("비밀번호 오류 코드", d.get("error"), "wrong_password")
    s, d = c.call(f"/api/questions/{new_id}/verify", "POST", {"password": "1234"}, voter=V("author1"))
    check("맞는 비밀번호 200", s, 200)
    s, d = c.call(f"/api/questions/{new_id}", "PUT", {**VALID_Q, "question": "수정된 질문: 커피머신 살까 말까?", "password": "0000"}, voter=V("author1"))
    check("틀린 비밀번호 수정 403", s, 403)
    s, d = c.call(f"/api/questions/{new_id}", "PUT", {**VALID_Q, "question": "수정된 질문: 커피머신 살까 말까?", "password": "1234"}, voter=V("author1"))
    check("질문 수정 200", s, 200)
    check("수정 질문 반영", d["question"]["question"], "수정된 질문: 커피머신 살까 말까?")
    check("수정 후 투표 0 유지", d["question"]["totalVotes"], 0)

    print("\n[8. 투표 · 최종 후기 · 삭제]")
    s, d = c.call(f"/api/questions/{new_id}/vote", "POST", {"choice": "A"}, voter=V("vote9"))
    check("새 질문 첫 투표 201", s, 201)
    check("첫 투표 100/0", (d["pctA"], d["pctB"]), (100, 0))
    s, d = c.call(f"/api/questions/{new_id}/final", "POST", {"password": "9999", "choice": "A", "body": "커피머신 샀는데 만족합니다."}, voter=V("author1"))
    check("틀린 비번 최종후기 403", s, 403)
    s, d = c.call(f"/api/questions/{new_id}/final", "POST", {"password": "1234", "choice": "A", "body": "커피머신 샀는데 만족합니다."}, voter=V("author1"))
    check("최종 후기 저장 200", s, 200)
    check("최종 선택 A", d["finalReview"]["choice"], "A")
    s, d = c.call(f"/api/questions/{new_id}/final", "POST", {"password": "1234", "choice": "B", "body": "결국 카페로 갔어요. 돈도 아끼고 좋습니다."}, voter=V("author1"))
    check("최종 후기 수정 200", s, 200)
    check("최종 선택 B로 변경", d["finalReview"]["choice"], "B")
    s, detail = c.call(f"/api/questions/{new_id}")
    check("상세에 최종 후기 반영", detail["question"]["finalReview"]["choice"], "B")
    s, d = c.call("/api/questions", "GET")
    check_true("피드에 최종픽 칩 데이터", any(q["id"] == new_id and q["finalReview"]["choice"] == "B" for q in d["questions"]))
    s, d = c.call(f"/api/questions/{new_id}/final/delete", "POST", {"password": "0000"}, voter=V("author1"))
    check("틀린 비번 최종후기 삭제 403", s, 403)
    s, d = c.call(f"/api/questions/{new_id}/final/delete", "POST", {"password": "1234"}, voter=V("author1"))
    check("최종 후기 삭제 200", s, 200)
    s, detail = c.call(f"/api/questions/{new_id}")
    check("최종 후기 null", detail["question"]["finalReview"], None)

    s, d = c.call(f"/api/questions/{new_id}", "DELETE", {"password": "0000"}, voter=V("author1"))
    check("틀린 비번 질문 삭제 403", s, 403)
    s, d = c.call(f"/api/questions/{new_id}", "DELETE", {"password": "1234"}, voter=V("author1"))
    check("질문 삭제 200", s, 200)
    check("삭제 플래그", d.get("deleted"), True)
    s, d = c.call(f"/api/questions/{new_id}")
    check("삭제 질문 상세 404", s, 404)
    s, d = c.call("/api/questions")
    check_true("삭제 질문 피드에서 제외", all(q["id"] != new_id for q in d["questions"]))
    check("삭제 후 질문 수 30 (28+2)", d["stats"]["questionCount"], 30)
    s, d = c.call(f"/api/questions/{new_id}/vote", "POST", {"choice": "A"}, voter=V("vote10"))
    check("삭제 질문 투표 404", s, 404)
    # 정리: 두 번째·세 번째 테스트 질문도 삭제해 씨앗 상태로 되돌린다
    for qid in (second_id,):
        c.call(f"/api/questions/{qid}", "DELETE", {"password": "1234"}, voter=V("author1"))
    # 세 번째 질문 id로도 삭제
    s, fd = c.call("/api/questions?sort=new&limit=5")
    for q in fd["questions"]:
        if q["id"] not in range(1, 29):
            c.call(f"/api/questions/{q['id']}", "DELETE", {"password": "1234"}, voter=V("author1"))

    print("\n[9. 공유 페이지 · 정적 파일 · SEO]")
    s, raw, headers = c.call("/q/1", raw=True)
    html = raw.decode("utf-8")
    check("공유 페이지 200", s, 200)
    check_true("공유 og:title 질문별", "로봇청소기, 일시불로 살까? 구독할까?" in html and 'property="og:title"' in html)
    check_true("공유 og:image", "https://pick.1yeol.com/og-image.png" in html)
    check_true("공유 canonical /q/1", 'rel="canonical" href="https://pick.1yeol.com/q/1"' in html)
    check_true("공유 페이지 ?q=1 이동", "/?q=1" in html)
    s, raw, _ = c.call("/q/99999", raw=True)
    check("없는 공유 질문 404", s, 404)

    s, raw, headers = c.call("/", raw=True)
    index = raw.decode("utf-8")
    check("홈 200", s, 200)
    for slot in ("0000000001", "0000000002", "0000000003"):
        check_true(f"홈에 광고 슬롯 {slot}", f'data-ad-slot="{slot}"' in index)
    check_true("애드센스 게시자 메타", 'ca-pub-3132562341790872' in index)
    check_true("JSON-LD WebApplication", '"@type": "WebApplication"' in index)
    check_true("JSON-LD FAQPage", '"@type": "FAQPage"' in index)
    check_true("공유 OG 이미지 메타", 'property="og:image" content="https://pick.1yeol.com/og-image.png"' in index)
    s, raw, _ = c.call("/robots.txt", raw=True)
    check_true("robots sitemap", "Sitemap: https://pick.1yeol.com/sitemap.xml" in raw.decode())
    s, raw, _ = c.call("/sitemap.xml", raw=True)
    sm = raw.decode()
    check_true("sitemap 28 질문 URL", all(f"https://pick.1yeol.com/q/{i}" in sm for i in range(1, 29)))
    s, raw, _ = c.call("/ads.txt", raw=True)
    check("ads.txt 내용", raw.decode().strip(), "google.com, pub-3132562341790872, DIRECT, f08c47fec0942fa0")
    s, raw, _ = c.call("/privacy.html", raw=True)
    check("개인정보처리방침 200", s, 200)
    check_true("방침에 AdSense·Turnstile 고지", "AdSense" in raw.decode() and "Turnstile" in raw.decode())
    s, raw, headers = c.call("/og-image.png", raw=True)
    check("og-image 200", s, 200)
    check_true("og-image PNG", raw[:8] == b"\x89PNG\r\n\x1a\n" and len(raw) > 10000)

    srv.shutdown()
    srv.server_close()

    print("\n[10. Turnstile 게이트 구조]")
    srv2, c2, db2 = start_server(turnstile_secret="test-secret", turnstile_site_key="test-site-key")
    s, d = c2.call("/api/config")
    check("Turnstile 활성 config", d["turnstileEnabled"], True)
    check("Turnstile site key 반환", d["turnstileSiteKey"], "test-site-key")
    s, d = c2.call("/api/questions", "POST", VALID_Q, voter=V("turnstile1"))
    check("토큰 없는 질문 작성 400", s, 400)
    check("Turnstile 실패 코드", d.get("error"), "turnstile_failed")
    srv2.shutdown()
    srv2.server_close()

    for p in (db, db2):
        for suffix in ("", "-wal", "-shm"):
            pathlib.Path(str(p) + suffix).unlink(missing_ok=True)

    print(f"\n{'='*52}\n총 {passes + len(fails)}건 — PASS {passes} / FAIL {len(fails)}")
    if fails:
        print("실패:", ", ".join(fails))
        sys.exit(1)


if __name__ == "__main__":
    main()
