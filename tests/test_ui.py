#!/usr/bin/env python3
"""픽! 결정소 실제 Chromium UI 종단 테스트 + 대표 스크린샷.

실행:
    LD_LIBRARY_PATH=/workspace/.libs/usr/lib/x86_64-linux-gnu python3 tests/test_ui.py
"""
from __future__ import annotations

import pathlib
import sys
import tempfile
import threading
import time
import json
import urllib.request

ROOT = pathlib.Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT))

from local_server import create_server  # noqa: E402
from playwright.sync_api import sync_playwright  # noqa: E402

SHOTS = ROOT / "screenshots"
PREVIEW = ROOT.parents[1] / "attachments" / "2026-12-17" / "pick-community-preview.png"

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


def wait_toast(page, text, timeout=6000):
    page.locator(".toast", has_text=text).first.wait_for(timeout=timeout)


AD_URL_MARKERS = (
    "googlesyndication.com",
    "doubleclick.net",
    "googleadservices.com",
    "adservice.google.com",
    "fundingchoicesmessages.google.com",
)


def block_ad_requests(context):
    """UI 테스트는 실제 애드센스 광고 로딩 없이 결정적으로 돌린다(광고 iframe이 클릭을 가로채는 문제 방지)."""
    def handler(route):
        url = route.request.url
        if any(marker in url for marker in AD_URL_MARKERS):
            route.abort()
            return
        route.continue_()
    context.route("**/*", handler)


def post_json(url, payload, headers=None):
    data = json.dumps(payload).encode("utf-8")
    h = {"Content-Type": "application/json"}
    h.update(headers or {})
    req = urllib.request.Request(url, data=data, headers=h, method="POST")
    with urllib.request.urlopen(req, timeout=8) as resp:
        return resp.status, json.loads(resp.read().decode("utf-8"))


def main():
    SHOTS.mkdir(exist_ok=True)
    PREVIEW.parent.mkdir(parents=True, exist_ok=True)
    db = pathlib.Path(tempfile.mktemp(suffix=".db", prefix="pick-ui-"))
    ADMIN_USER = "fly9496"
    ADMIN_PW = "local-admin-test-pw"
    srv = create_server(0, db, fresh=True, turnstile_secret="", turnstile_site_key="",
                        admin_username=ADMIN_USER, admin_password=ADMIN_PW)
    threading.Thread(target=srv.serve_forever, daemon=True).start()
    base = f"http://127.0.0.1:{srv.server_address[1]}"

    errors: list[str] = []
    try:
        with sync_playwright() as p:
            browser = p.chromium.launch()
            ctx = browser.new_context(
                viewport={"width": 1440, "height": 1000},
                locale="ko-KR",
                timezone_id="Asia/Seoul",
            )
            ctx.grant_permissions(["clipboard-read", "clipboard-write"], origin=base)
            block_ad_requests(ctx)
            page = ctx.new_page()
            page.on("pageerror", lambda e: errors.append(str(e)))
            page.goto(base, wait_until="domcontentloaded")
            page.wait_for_function("document.querySelectorAll('.question-card').length === 58", timeout=10000)

            print("\n[1. 문서 · SEO · 첫 화면]")
            check_true("제목에 A vs B 결정소", "A vs B 결정소" in page.title(), page.title())
            check("h1 1개", page.locator("h1").count(), 1)
            check("meta description", page.locator('meta[name="description"]').count(), 1)
            check("canonical pick.1yeol.com", page.get_attribute('link[rel="canonical"]', "href"), "https://pick.1yeol.com/")
            check("OG 이미지 메타", page.get_attribute('meta[property="og:image"]', "content"), "https://pick.1yeol.com/og-image.png")
            ld_types = page.evaluate("""() => {
              const arr = Array.from(document.querySelectorAll('script[type="application/ld+json"]'));
              const out = [];
              arr.forEach(s => { const j = JSON.parse(s.textContent); (j['@graph'] || [j]).forEach(x => out.push(x['@type'])); });
              return out;
            }""")
            check_true("JSON-LD WebApplication", "WebApplication" in ld_types, str(ld_types))
            check_true("JSON-LD FAQPage", "FAQPage" in ld_types)
            slots = page.eval_on_selector_all(".adsbygoogle[data-ad-slot]", "els => els.map(e => e.dataset.adSlot)")
            check_true("광고 슬롯 3곳", all(s in slots for s in ["4749390953", "9646494416", "8199670470"]), str(slots))
            check("애드센스 게시자", page.evaluate("document.querySelector('.adsbygoogle').dataset.adClient"), "ca-pub-3132562341790872")
            check("피드 카드 58개", page.locator(".question-card").count(), 58)
            first = page.locator(".question-card").first
            check("인기순 첫 카드 id 8", first.get_attribute("data-id"), "8")
            hero_stats = page.inner_text("#hero-stats")
            check_true("히어로 통계 반영", all(x in hero_stats for x in ["58", "17,899", "177"]), hero_stats)
            box = first.bounding_box()
            ad_box = page.locator("#ad-top").bounding_box()
            ad_h = ad_box["height"] if ad_box else 0
            check_true("첫 VS 카드가 첫 화면 안에 통째로 보임(상단 광고 높이 제외)",
                       box is not None and box["y"] + box["height"] <= 1010 + ad_h,
                       f"y={box['y']:.0f}, bottom={box['y'] + box['height']:.0f}, ad={ad_h:.0f}" if box else "none")
            check("투표 전 결과 숨김", first.locator(".choice-result").first.evaluate("el => getComputedStyle(el).visibility"), "hidden")
            check("투표 전 베스트 이유 숨김", first.locator(".card-reveal").count(), 0)
            check_true("카테고리 필터 6개", page.locator("#category-filters .filter-chip").count() == 6)
            check("카테고리별 개수 표시", page.locator('#category-filters [data-count="subscription"]').inner_text(), "(7)")

            print("\n[2. 1초 투표 → 퍼센트 애니메이션 + 베스트 이유 펼침]")
            first.locator(".choice-btn.a").click()
            page.wait_for_selector('.question-card[data-id="8"].is-voted .card-reveal', timeout=6000)
            page.wait_for_timeout(1100)
            first = page.locator('.question-card[data-id="8"]')
            check("A 선택 표시", first.locator(".choice-btn.a .picked-tag").inner_text(), "내 픽 ✓")
            check("A 퍼센트 71%", first.locator(".choice-btn.a [data-pct]").inner_text(), "71%")
            check("B 퍼센트 29%", first.locator(".choice-btn.b [data-pct]").inner_text(), "29%")
            check("A 표 313표", first.locator(".choice-btn.a [data-votes]").inner_text(), "313표")
            check("B 표 128표", first.locator(".choice-btn.b [data-votes]").inner_text(), "128표")
            check("A 막대 너비 71%", first.locator(".choice-btn.a .choice-fill").get_attribute("style"), "width: 71%;")
            check("참여자 441명", first.locator("[data-participants]").inner_text(), "441")
            check_true("베스트 이유 2개 이상", first.locator(".best-comment").count() >= 2, str(first.locator(".best-comment").count()))
            check_true("최종 선택 후기 미리보기", "질문자 최종 선택: A" in first.locator(".card-reveal").inner_text())
            check_true("투표 버튼 비활성화(중복 방지)", first.locator(".choice-btn.a").is_disabled() and first.locator(".choice-btn.b").is_disabled())
            # 대표 스크린샷: 투표 후 결과+이유가 펼쳐진 피드
            page.evaluate("window.scrollTo(0, document.querySelector('#feed').offsetTop - 80)")
            page.wait_for_timeout(350)
            page.screenshot(path=str(PREVIEW))
            page.screenshot(path=str(SHOTS / "01-desktop-voted.png"))
            check_true("대표 스크린샷 저장", PREVIEW.exists() and PREVIEW.stat().st_size > 20000, str(PREVIEW))

            print("\n[3. 새로고침 후에도 내 투표·결과 유지]")
            page.reload(wait_until="domcontentloaded")
            page.wait_for_function("document.querySelectorAll('.question-card').length === 58", timeout=10000)
            first = page.locator('.question-card[data-id="8"]')
            check("새로고침 후 is-voted 유지", first.evaluate("el => el.classList.contains('is-voted')"), True)
            check("새로고침 후 71% 유지", first.locator(".choice-btn.a [data-pct]").inner_text(), "71%")
            check("새로고침 후 베스트 이유 펼침", first.locator(".card-reveal").is_visible(), True)
            check("새로고침 후 투표 버튼 잠금", first.locator(".choice-btn.b").is_disabled(), True)

            print("\n[4. 피드에서 한 줄 이유 댓글]")
            quick = first.locator(".quick-comment")
            quick.locator("[data-quick-input]").fill("3년 약정 끝났으면 알뜰폰이 답이에요")
            quick.locator('button[type="submit"]').click()
            wait_toast(page, "이유를 남겼어요")
            page.wait_for_function("document.querySelector('.question-card[data-id=\"8\"] [data-comment-count]').textContent === '4'")
            check("댓글 수 4로 증가", first.locator("[data-comment-count]").first.inner_text(), "4")

            print("\n[5. 카테고리 필터 · 정렬]")
            page.click('#category-filters [data-category="subscription"]')
            page.wait_for_function("document.querySelectorAll('.question-card').length === 7", timeout=8000)
            cats = page.eval_on_selector_all(".question-card .cat-badge", "els => els.map(e => e.textContent)")
            check_true("구독·요금제 7개만", all("구독·요금제" in c for c in cats), str(cats[:2]))
            check_true("필터 활성 표시", page.locator('#category-filters [data-category="subscription"]').evaluate("el => el.classList.contains('is-active')"))
            check_true("피드 카운트 문구", "구독·요금제" in page.inner_text("#feed-count"), page.inner_text("#feed-count"))
            check("연애·친구·가족 카운트", page.locator('#category-filters [data-count="relations"]').inner_text(), "(30)")
            page.click('#category-filters [data-category="relations"]')
            page.wait_for_function("document.querySelectorAll('.question-card').length === 30", timeout=8000)
            rel_cats = page.eval_on_selector_all(".question-card .cat-badge", "els => els.map(e => e.textContent)")
            check_true("연애·친구·가족 30개만", all("연애·친구·가족" in c for c in rel_cats), str(rel_cats[:2]))
            check_true("relations 필터 활성 표시", page.locator('#category-filters [data-category="relations"]').evaluate("el => el.classList.contains('is-active')"))
            check_true("relations 피드 카운트 문구", "연애·친구·가족" in page.inner_text("#feed-count"), page.inner_text("#feed-count"))
            check_true("신규 질문 카드 표시", page.locator('.question-card[data-id="29"]').count() == 1 and page.locator('.question-card[data-id="58"]').count() == 1)
            page.click('#category-filters [data-category="all"]')
            page.wait_for_function("document.querySelectorAll('.question-card').length === 58", timeout=8000)
            page.click('.sort-btn[data-sort="new"]')
            page.wait_for_function("document.querySelector('.question-card')?.dataset.id === '29'", timeout=8000)
            check("최신순 첫 카드 id 29", page.locator(".question-card").first.get_attribute("data-id"), "29")
            page.click('.sort-btn[data-sort="hot"]')
            page.wait_for_function("document.querySelector('.question-card')?.dataset.id === '8'", timeout=8000)
            check("인기순 복귀 첫 카드 id 8", page.locator(".question-card").first.get_attribute("data-id"), "8")

            print("\n[6. 상세 모달 · 인아티클 광고 위치 · 공감 · 공유 · 신고]")
            page.locator('.question-card[data-id="8"] .card-title').click()
            page.wait_for_selector("#detail-modal:not([hidden]) .detail-title", timeout=6000)
            check_true("상세 제목", "알뜰폰" in page.inner_text("#detail-summary .detail-title"))
            check_true("상세 최종 후기 표시", "질문자가 최종 선택했어요" in page.inner_text("#detail-summary"))
            check_true("중간 광고가 결과와 댓글 사이", page.evaluate("""() => {
              const sum = document.querySelector('#detail-summary');
              const ad = document.querySelector('#ad-mid');
              const com = document.querySelector('#detail-comments');
              return !!(sum.compareDocumentPosition(ad) & Node.DOCUMENT_POSITION_FOLLOWING)
                  && !!(ad.compareDocumentPosition(com) & Node.DOCUMENT_POSITION_FOLLOWING);
            }"""))
            check("인아티클 슬롯 9646494416", page.get_attribute("#ad-mid .adsbygoogle", "data-ad-slot"), "9646494416")
            check_true("중간 광고 활성화", "ads-enabled" in (page.get_attribute("#ad-mid", "class") or ""))
            check("상세 댓글 4개", page.locator("#detail-comments .comment-item").count(), 4)
            check_true("BEST 댓글 배지", page.locator("#detail-comments .best-badge").count() >= 1)

            like_btn = page.locator("#detail-comments .comment-like").first
            before_text = like_btn.inner_text()
            before_num = int("".join(ch for ch in before_text if ch.isdigit()))
            like_btn.click()
            page.wait_for_selector("#detail-comments .comment-like.is-liked", timeout=5000)
            after_text = page.locator("#detail-comments .comment-like").first.inner_text()
            after_num = int("".join(ch for ch in after_text if ch.isdigit()))
            check("댓글 공감 +1", after_num, before_num + 1)
            check_true("공감 버튼 잠금", page.locator("#detail-comments .comment-like").first.is_disabled())

            page.click("#detail-share")
            wait_toast(page, "공유 링크를 복사했어요")
            copied = page.evaluate("navigator.clipboard.readText()")
            check("공유 링크 복사", copied, f"{base}/q/8")

            page.locator("#detail-comments .comment-report").first.click()
            page.wait_for_selector("#report-modal:not([hidden])")
            check_true("신고 대상 라벨", "댓글 신고" in page.inner_text("#report-target-label"), page.inner_text("#report-target-label"))
            page.click("#report-submit")
            wait_toast(page, "신고를 접수했어요")
            page.wait_for_selector("#report-modal", state="hidden", timeout=5000)
            check("신고 모달 닫힘", page.locator("#report-modal").is_hidden(), True)

            print("\n[7. 상세 댓글 작성 · 정렬]")
            page.fill("#detail-comment-input", "이동통신사 가족결합이면 유지도 나쁘지 않아요")
            page.locator('.comment-form[data-form="detail-comment"] button[type="submit"]').click()
            wait_toast(page, "이유를 남겼어요")
            page.wait_for_function("document.querySelectorAll('#detail-comments .comment-item').length === 5")
            check("상세 댓글 5개", page.locator("#detail-comments .comment-item").count(), 5)
            check_true("새 댓글이 최신순 맨 위", "가족결합" in page.locator("#detail-comments .comment-item").first.inner_text())
            check_true("새 댓글에 A 선택 표시", "A 선택" in page.locator("#detail-comments .comment-item").first.inner_text())
            page.click('#detail-comments [data-sort-comments="best"]')
            check_true("베스트순 정렬 전환", page.locator('#detail-comments [data-sort-comments="best"]').evaluate("el => el.classList.contains('is-active')"))
            page.click("#detail-back")
            page.wait_for_selector("#detail-modal", state="hidden", timeout=5000)
            check("상세 닫으면 카드 댓글 5개", page.locator('.question-card[data-id="8"] [data-comment-count]').first.inner_text(), "5")
            check_true("상세 닫으면 URL 복귀", "?q=" not in page.url, page.url)

            print("\n[8. 공유 링크(/q/8) → 상세 자동 열림]")
            page.goto(f"{base}/q/8", wait_until="domcontentloaded")
            page.wait_for_function("location.search === '?q=8'", timeout=8000)
            page.wait_for_selector("#detail-modal:not([hidden]) .detail-title", timeout=8000)
            check_true("/q/8 공유 페이지가 상세 모달로 연결", "알뜰폰" in page.inner_text("#detail-summary .detail-title"))
            page.click("#detail-back")
            page.wait_for_selector("#detail-modal", state="hidden", timeout=5000)

            print("\n[9. 로그인 없는 질문 작성 3칸 폼]")
            page.click("#open-create")
            page.wait_for_selector("#create-modal:not([hidden])")
            check("작성 폼 3단계 섹션", page.locator("#create-form .form-step").count(), 3)
            check("A/B 카드 입력 각 2개", page.locator(".ab-form-card").count(), 2)
            check_true("4자리 비밀번호 입력칸", page.locator("#f-password").get_attribute("maxlength") == "4" and page.locator("#f-password").get_attribute("inputmode") == "numeric")
            page.click("#create-submit")
            page.wait_for_function("document.querySelector('[data-error-for=\"question\"]').textContent.length > 0", timeout=5000)
            check_true("빈 제출 시 질문 오류 표시", "8~100" in page.inner_text('[data-error-for="question"]'), page.inner_text('[data-error-for="question"]'))
            check_true("작성 모달 유지", page.locator("#create-modal").is_visible())

            page.fill("#f-question", "테스트: AI 구독료 낼까? 무료로 버틸까?")
            page.click('#f-category-group input[value="subscription"] + span')
            page.fill("#f-a-name", "유료 AI 구독")
            page.fill("#f-a-detail", "월 3만원, 빠른 모델")
            page.fill("#f-b-name", "무료 모델만")
            page.fill("#f-b-detail", "월 0원, 하루 사용 제한")
            page.fill("#f-context", "글쓰기 작업을 매일 2시간 해요.")
            page.fill("#f-password", "2468")
            check("글자 수 카운터", page.inner_text('[data-counter-for="f-question"]'), "24/100")
            page.click("#create-submit")
            wait_toast(page, "질문을 올렸어요")
            page.wait_for_selector("#create-modal", state="hidden", timeout=5000)
            page.wait_for_selector('.question-card[data-id="59"]', timeout=6000)
            new_card = page.locator('.question-card[data-id="59"]')
            check("새 질문 카드 최상단", page.locator(".question-card").first.get_attribute("data-id"), "59")
            check("새 질문 제목", new_card.locator(".card-title").inner_text(), "테스트: AI 구독료 낼까? 무료로 버틸까?")
            check_true("작성 후 전체·최신순 전환", page.locator('#category-filters [data-category="all"]').evaluate("el => el.classList.contains('is-active')") and page.locator('.sort-btn[data-sort="new"]').evaluate("el => el.classList.contains('is-active')"))
            check("새 질문 초기 참여 0", new_card.locator("[data-participants]").inner_text(), "0")
            check("새 질문 최종칩 없음", new_card.locator(".final-chip").count(), 0)

            print("\n[10. 새로고침 후 비밀번호 잠금 해제 → 최종 후기]")
            page.reload(wait_until="domcontentloaded")
            page.wait_for_function("document.querySelectorAll('.question-card').length === 59", timeout=10000)
            page.click('.sort-btn[data-sort="new"]')
            page.wait_for_selector('.question-card[data-id="59"]', timeout=6000)
            page.locator('.question-card[data-id="59"] .card-title').click()
            page.wait_for_selector("#detail-modal:not([hidden]) .detail-title", timeout=6000)
            check_true("질문자 도구 잠김 상태", "질문자세요?" in page.inner_text("#detail-author-tools"))
            page.locator("#detail-author-tools summary").click()
            page.fill("#author-password-59", "0000")
            page.click('[data-action="unlock-author"]')
            wait_toast(page, "비밀번호가 맞지 않아요")
            check("틀린 비밀번호 시 최종후기 폼 없음", page.locator('#detail-author-tools [data-form="final"]').count(), 0)
            page.fill("#author-password-59", "2468")
            page.click('[data-action="unlock-author"]')
            wait_toast(page, "질문자 도구가 열렸어요")
            page.wait_for_selector('#detail-author-tools [data-form="final"]', timeout=5000)
            check_true("맞는 비밀번호로 질문자 도구 열림", "질문자 도구 (열림)" in page.inner_text("#detail-author-tools"))

            page.check('#detail-author-tools input[name="final-choice"][value="B"]')
            page.fill("#detail-author-tools [data-final-body]", "결국 무료 모델로 버텼는데 급할 때만 결제했어요.")
            page.click("#detail-author-tools [data-final-submit]")
            wait_toast(page, "최종 후기를 남겼어요")
            page.wait_for_selector("#detail-summary .final-review", timeout=5000)
            check_true("최종 후기 B 선택 표시", "B 선택" in page.inner_text("#detail-summary .final-review"))
            check_true("최종 후기 본문 표시", "무료 모델로 버텼는데" in page.inner_text("#detail-summary .final-review"))

            print("\n[11. 질문자 수정 · 삭제]")
            page.click('#detail-author-tools [data-action="edit-question"]')
            page.wait_for_selector("#create-modal:not([hidden])")
            check("수정 모달 제목", page.inner_text("#create-title"), "질문을 수정해요")
            check("수정 폼에 기존 질문 채움", page.input_value("#f-question"), "테스트: AI 구독료 낼까? 무료로 버틸까?")
            page.fill("#f-question", "수정: AI 구독료 낼까? 무료로 버틸까?")
            page.click("#create-submit")
            wait_toast(page, "질문을 수정했어요")
            page.wait_for_selector("#create-modal", state="hidden", timeout=5000)
            page.wait_for_function("document.querySelector('#detail-summary .detail-title').textContent.startsWith('수정:')", timeout=6000)
            check("상세 제목 수정 반영", page.inner_text("#detail-summary .detail-title"), "수정: AI 구독료 낼까? 무료로 버틸까?")
            check_true("수정 후 상세 모달 유지", page.locator("#detail-modal").is_visible())

            page.once("dialog", lambda d: d.accept())
            page.click('#detail-author-tools [data-action="delete-question"]')
            wait_toast(page, "질문을 삭제했어요")
            page.wait_for_selector("#detail-modal", state="hidden", timeout=6000)
            page.wait_for_function("!document.querySelector('.question-card[data-id=\"59\"]')", timeout=6000)
            check("삭제 질문 카드 제거", page.locator('.question-card[data-id="59"]').count(), 0)
            check("삭제 후 질문 58개", page.locator(".question-card").count(), 58)
            check_true("삭제 후 URL 복귀", "?q=" not in page.url, page.url)

            print("\n[12. 모바일 390px 반응형]")
            mctx = browser.new_context(viewport={"width": 390, "height": 844}, device_scale_factor=2, is_mobile=True, locale="ko-KR", timezone_id="Asia/Seoul")
            block_ad_requests(mctx)
            mpage = mctx.new_page()
            mpage.on("pageerror", lambda e: errors.append("mobile: " + str(e)))
            mpage.goto(base, wait_until="domcontentloaded")
            mpage.wait_for_function("document.querySelectorAll('.question-card').length === 58", timeout=10000)
            overflow = mpage.evaluate("document.documentElement.scrollWidth - window.innerWidth")
            check_true("모바일 가로 오버플로 없음", overflow <= 1, f"overflow={overflow}")
            card_box = mpage.locator(".question-card").first.bounding_box()
            check_true("모바일 카드 폭 화면 안", card_box is not None and card_box["width"] <= 390, f"w={card_box['width']:.0f}")
            mpage.locator(".question-card").first.locator(".choice-btn.a").click()
            mpage.wait_for_selector(".question-card.is-voted .card-reveal", timeout=6000)
            mpage.wait_for_timeout(1000)
            check_true("모바일 투표 후 이유 펼침", mpage.locator(".card-reveal").first.is_visible())
            mpage.screenshot(path=str(SHOTS / "04-mobile-voted.png"))
            mpage.locator('.question-card[data-id="8"] .card-title').click()
            mpage.wait_for_selector("#detail-modal:not([hidden]) .detail-title", timeout=6000)
            dbox = mpage.locator(".detail-sheet").bounding_box()
            check_true("모바일 상세 모달 화면 안", dbox is not None and dbox["width"] <= 390, f"w={dbox['width']:.0f}")
            mctx.close()

            print("\n[13. 관리자 페이지 /admin — 로그인·대시보드·신고/질문/댓글 처리]")
            post_json(
                f"{base}/api/questions/2/report",
                {"reason": "spam", "detail": "UI 테스트용 신고입니다"},
                {"X-Voter-Id": "ui-admin-reporter-1"},
            )
            apage = ctx.new_page()
            apage.on("pageerror", lambda e: errors.append("admin: " + str(e)))
            apage.goto(f"{base}/admin", wait_until="domcontentloaded")
            apage.wait_for_selector("#login-view", timeout=8000)
            check("관리자 페이지 제목", apage.title(), "관리자 — 픽! 결정소")
            check("관리자 noindex", apage.get_attribute('meta[name="robots"]', "content"), "noindex,nofollow,noarchive,nosnippet")
            check("관리자 페이지 애드센스 미포함", apage.locator("script[src*='adsbygoogle'], .adsbygoogle, script[src*='googlesyndication']").count(), 0)
            check("로그인 화면 표시", apage.locator("#login-view").is_visible(), True)
            check("로그인 전 대시보드 숨김", apage.locator("#dash-view").is_hidden(), True)
            check("아이디·비밀번호 두 칸", apage.locator("#admin-username").count() + apage.locator("#admin-password").count(), 2)
            check("비밀번호 칸 마스킹", apage.get_attribute("#admin-password", "type"), "password")

            apage.fill("#admin-username", ADMIN_USER)
            apage.fill("#admin-password", "wrong-admin-pw")
            apage.click("#login-submit")
            apage.wait_for_selector("#login-error:not([hidden])", timeout=8000)
            check_true("틀린 비밀번호 오류 문구", "맞지 않아요" in apage.inner_text("#login-error"), apage.inner_text("#login-error"))
            check("틀리면 로그인 화면 유지", apage.locator("#login-view").is_visible(), True)
            check("틀리면 대시보드 안 보임", apage.locator("#dash-view").is_hidden(), True)

            apage.fill("#admin-username", ADMIN_USER)
            apage.fill("#admin-password", ADMIN_PW)
            apage.click("#login-submit")
            apage.wait_for_selector("#dash-view:not([hidden])", timeout=9000)
            apage.wait_for_function("document.querySelectorAll('#stats .stat').length === 4", timeout=9000)
            check("로그인 후 대시보드 표시", apage.locator("#dash-view").is_visible(), True)
            check("로그인 후 로그인 화면 숨김", apage.locator("#login-view").is_hidden(), True)
            check("비밀번호 입력칸 사라짐", apage.locator("#admin-password:visible").count(), 0)
            check("요약 카드 4개", apage.locator("#stats .stat").count(), 4)
            check_true("요약 카드 라벨 순서", all(
                label in apage.locator("#stats .stat").nth(i).inner_text()
                for i, label in enumerate(["질문", "투표", "댓글", "미처리 신고"])),
                apage.inner_text("#stats").replace("\n", " | "))
            check_true("요약 숫자 표시", all(
                apage.locator("#stats .stat").nth(i).locator(".stat-value").inner_text().replace(",", "").isdigit()
                for i in range(4)))
            initial_open = int(apage.locator("#stats .stat").nth(3).locator(".stat-value").inner_text().replace(",", ""))
            check_true("미처리 신고 1건 이상", initial_open >= 1, str(initial_open))
            check("탭 3개", apage.locator(".tab").count(), 3)

            apage.wait_for_selector("#reports-list .card", timeout=9000)
            target_card = apage.locator("#reports-list .card", has_text="UI 테스트용 신고").first
            check("UI 신고 카드 존재", target_card.count(), 1)
            check_true("신고 카드에 사유", "광고·스팸" in target_card.inner_text(), target_card.inner_text().replace("\n", " | "))
            check_true("신고 카드에 대상 질문", "가습기" in target_card.inner_text() or "질문 #2" in target_card.inner_text())
            apage.screenshot(path=str(SHOTS / "05-admin-desktop.png"))

            target_card.locator('button[data-action="resolve"][data-mode="hide"]').click()
            wait_toast(apage, "질문을 숨기고 신고를 처리했어요")
            apage.wait_for_function(
                f"document.querySelectorAll('#stats .stat')[3].querySelector('.stat-value').textContent === '{initial_open - 1}'",
                timeout=9000,
            )
            check("미처리 신고 감소", apage.locator("#stats .stat").nth(3).locator(".stat-value").inner_text().replace(",", ""), str(initial_open - 1))
            apage.wait_for_function("!Array.from(document.querySelectorAll('#reports-list .card')).some(c => c.textContent.includes('UI 테스트용 신고'))", timeout=9000)
            check("처리한 신고 카드 사라짐", apage.locator("#reports-list .card", has_text="UI 테스트용 신고").count(), 0)

            apage.click('#tab-btn-questions')
            apage.wait_for_selector("#panel-questions .card", timeout=9000)
            check("질문 관리 탭 표시", apage.locator("#panel-questions").is_visible(), True)
            check_true("질문 목록 58건 이상", apage.locator("#questions-list .card").count() >= 58,
                       str(apage.locator("#questions-list .card").count()))
            apage.click('#panel-questions [data-question-status="hidden"]')
            apage.wait_for_function("document.querySelectorAll('#questions-list .card').length === 1", timeout=8000)
            check_true("숨김 필터에 대상 질문", "숨김" in apage.inner_text("#questions-list .card"))
            apage.locator('#questions-list button[data-mode="active"]').first.click()
            wait_toast(apage, "질문을 다시 공개했어요")
            apage.wait_for_selector("#questions-list .empty", timeout=8000)
            check("복구 후 숨김 목록 비움", apage.locator("#questions-list .card").count(), 0)
            apage.click('#panel-questions [data-question-status="all"]')
            apage.wait_for_function("document.querySelectorAll('#questions-list .card').length >= 58", timeout=8000)
            total_cards = apage.locator("#questions-list .card").count()
            apage.fill("#question-search", "알뜰폰")
            apage.wait_for_function(f"document.querySelectorAll('#questions-list .card').length < {total_cards}", timeout=8000)
            found = apage.locator("#questions-list .card").count()
            check_true("질문 검색 동작", 1 <= found < total_cards, f"{found}/{total_cards}")
            apage.fill("#question-search", "")
            apage.wait_for_function(f"document.querySelectorAll('#questions-list .card').length === {total_cards}", timeout=8000)

            apage.click('#tab-btn-comments')
            apage.wait_for_selector("#comments-list .card", timeout=9000)
            check("댓글 관리 탭 표시", apage.locator("#panel-comments").is_visible(), True)
            comment_cards = apage.locator("#comments-list .card").count()
            check_true("댓글 목록 최대 60건 표시", 1 <= comment_cards <= 60, str(comment_cards))
            apage.locator('#comments-list button[data-mode="hide"]').first.click()
            wait_toast(apage, "댓글을 숨겼어요")
            apage.click('#panel-comments [data-comment-status="hidden"]')
            apage.wait_for_selector("#comments-list .card", timeout=8000)
            check_true("숨김 댓글 목록 표시", "숨김" in apage.inner_text("#comments-list .card"))
            apage.locator('#comments-list button[data-mode="restore"]').first.click()
            wait_toast(apage, "댓글을 다시 공개했어요")
            apage.wait_for_selector("#comments-list .empty", timeout=8000)
            check("댓글 복구 후 숨김 목록 비움", apage.locator("#comments-list .card").count(), 0)

            apage.click("#logout-btn")
            apage.wait_for_selector("#login-view:not([hidden])", timeout=8000)
            check("로그아웃 후 로그인 화면", apage.locator("#login-view").is_visible(), True)
            check("로그아웃 후 대시보드 숨김", apage.locator("#dash-view").is_hidden(), True)
            apage.close()

            print("\n[14. 관리자 페이지 모바일 390px]")
            amctx = browser.new_context(viewport={"width": 390, "height": 844}, device_scale_factor=2, is_mobile=True, locale="ko-KR", timezone_id="Asia/Seoul")
            block_ad_requests(amctx)
            ampage = amctx.new_page()
            ampage.on("pageerror", lambda e: errors.append("admin-mobile: " + str(e)))
            ampage.goto(f"{base}/admin", wait_until="domcontentloaded")
            ampage.wait_for_selector("#login-view", timeout=8000)
            overflow = ampage.evaluate("document.documentElement.scrollWidth - window.innerWidth")
            check_true("관리자 로그인 모바일 오버플로 없음", overflow <= 1, f"overflow={overflow}")
            ampage.fill("#admin-username", ADMIN_USER)
            ampage.fill("#admin-password", ADMIN_PW)
            ampage.click("#login-submit")
            ampage.wait_for_selector("#dash-view:not([hidden])", timeout=9000)
            ampage.wait_for_function("document.querySelectorAll('#stats .stat').length === 4", timeout=9000)
            amoverflow = ampage.evaluate("document.documentElement.scrollWidth - window.innerWidth")
            check_true("관리자 대시보드 모바일 오버플로 없음", amoverflow <= 1, f"overflow={amoverflow}")
            stat_box = ampage.locator("#stats .stat").first.bounding_box()
            check_true("모바일 요약 카드 화면 안", stat_box is not None and stat_box["width"] <= 390, f"w={stat_box['width']:.0f}")
            ampage.screenshot(path=str(SHOTS / "06-admin-mobile.png"))
            amctx.close()

            check("자바스크립트 pageerror 없음", errors, [])
            browser.close()
    finally:
        srv.shutdown()
        srv.server_close()
        for suffix in ("", "-wal", "-shm"):
            pathlib.Path(str(db) + suffix).unlink(missing_ok=True)

    print(f"\n{'='*52}\n총 {passes + len(fails)}건 — PASS {passes} / FAIL {len(fails)}")
    if fails:
        print("실패:", ", ".join(fails))
        sys.exit(1)


if __name__ == "__main__":
    main()
