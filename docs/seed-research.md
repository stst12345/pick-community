# 씨앗 질문 28개 — 2026-12-17 커뮤니티 논의 조사 메모

`web_search`를 **3회**만 사용해(2026-12-17) 한국 커뮤니티에서 실제로 반복되는 현실 결정 고민을 훑고, 그 주제를 바탕으로 **씨앗 질문·선택지·댓글·최종 후기를 새로 작성**했다. 아래 글의 문장을 복사한 것이 아니라, 반복되는 고민 축과 사람들이 실제로 따지는 조건(가격·AS·관리비·보증보험·퇴근 시간·식대·검진 등)을 뽑아 예시 데이터로 재구성했다.

## 사용한 검색 3회

1. `2026 한국 커뮤니티 고민 로봇청소기 건조기 알뜰폰 vs 통신사 논쟁`
   - 다모앙 — 로봇청소기 입문/구독·구매 고민: https://damoang.net/qa/82120
   - 다모앙 — 식세기·건조기 이후 생활패턴, 로봇청소기 고민: https://damoang.net/free/7412895
   - 이토랜드 — 건조기·식기세척기·로봇청소기 중 하나만: https://etoland.co.kr/b/freebbs/view/9621314
   - 디시인사이드 로봇청소기 갤러리 — 예산 50~75만원, 온수세탁·열풍건조·턱 넘기: https://gall.dcinside.com/mgallery/board/view/?id=robotcleaner&no=70269
   - 노피 커뮤니티 — 아이 공폰 알뜰폰 vs 통신사: https://nofee.team/community/8190
2. `2026 자취 전월세 반전세 원룸 선택 고민 커뮤니티`
   - 당근 동네생활 — 전세 vs 월세, 전세대출 이자·관리비 비교: https://www.daangn.com/kr/community/전세-vs-월세-6dr8xfgiybyd/
   - 블라인드 — 사회초년생 첫 자취, 전세·월세·임대주택: https://www.teamblind.com/kr/post/사회초년생-첫-자취-추천-da58jwna
   - 더쿠 — 전세or월세 선택 이유: https://theqoo.net/livingalone/4066703477
   - 디미토리 — 월세 70 vs 전세, 전세사기·보증금 부담: https://www.dmitory.com/index.php?document_srl=431650708&hide_content=1&mid=roommate
   - 인스티즈 — 첫 자취 오피스텔 월세 vs 전세: https://www.instiz.net/name/67602616
   - 루리웹 — 독립 준비 전월세 고민: https://m.ruliweb.com/community/board/300147/read/30584829
3. `2026 직장인 이직 잔류 고민 연봉 vs 워라밸 선물 추천 논쟁`
   - 아하 — 이직 제안, 연봉 20% vs 워라밸: https://www.a-ha.io/questions/4c8831a203d66a57b60eb31870b77acf
   - 잡플래닛 — 연봉 7,300 vs 8,300, 재택·워라밸 비교: https://www.jobplanet.co.kr/community/posts/60336
   - 아무말 — 연봉 vs 워라밸 투표: https://amumal.com/posts/9
   - 뉴스투데이 — 잦은 이직 후회, "이직병 치료제는 돈?" 댓글 공방: https://news2day.co.kr/article/20261210500221
   - 링커리어 — 연봉 vs 워라밸: https://community.linkareer.com/jayuu/5082636
   - 링커리어 — 월급 250·칼퇴 vs 월급 400·야근: https://community.linkareer.com/jayuu/5835445

## 4개 카테고리 × 7개 = 28개 구성

| 카테고리 | 씨앗 질문 |
|---|---|
| 🛒 쇼핑·가전 (7) | 로봇청소기 일시불 vs 구독 · 1인 가구 건조기 vs 식세척기 · 로봇청소기 국산 vs 중국 · 무선청소기 vs 로봇청소기 · 에어프라이어 vs 미니 오븐 · 초음파 vs 기화식 가습기 · 로봇청소기 직수 vs 물통형 |
| 💳 구독·요금제 (7) | 알뜰폰 vs 통신사 · 넷플릭스 vs 디즈니+ · 유튜브 프리미엄 vs 광고 · 쿠팡 와우 vs 네이버 멤버십 · 정수기 구독 vs 생수 · 밀리의 서재 vs 교보 eBook · IPTV 결합 vs 인터넷+OTT |
| 🏠 자취·공간 (7) | 월세 70 vs 전세 2억 · 오피스텔 vs 빌라 원룸 · 이케아 새것 vs 당근 중고 · 미니 세탁기 vs 코인빨래방 · 남향 vs 역세권 · 지금 독립 vs 1년 더 본가 · 스타일러 vs 건조기 |
| 🎁 선물·진로 (7) | 이직 연봉 20% vs 워라밸 · 부모님 환갑 현금 vs 건강검진 · 친구 결혼 축의금 10 vs 15만원 · 첫차 신차 할부 vs 3년 중고 · 100일 커플링 vs 2박 여행 · 집들이 실용세트 vs 인테리어 선물 · 명절 부모님 용돈 30 vs 50만원 |

## 데이터 규모 (`seed.sql`)

- 질문 **28개** (카테고리별 7개)
- 초기 투표 **8,945표** (질문당 228~440표, 결정론적 익명 씨앗 키)
- 이유 댓글 **85개** (질문당 2~4개, 좋아요 순 정렬용 `likes` 포함)
- 질문자 최종 선택 후기 **26개** (나머지 2개는 "아직 최종 선택 전" 상태)
- 씨앗 질문은 `password_hash='seed-account-disabled'`라 일반 공개 비밀번호로 수정·삭제할 수 없다(운영자 DB에서만 관리).
