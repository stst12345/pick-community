# ⚖️ 픽! 결정소 — A vs B 커뮤니티 (pick.1yeol.com)

> 고민은 1초, 대신 골라줘!  
> 로그인 없이 A/B를 누르면 **실시간 퍼센트 막대 + 베스트 이유 댓글**이 바로 펼쳐지고, 질문자가 **✅ 최종 선택 후기**를 남기는 한국형 집단지성 결정 커뮤니티.

- 작업 위치: `work/pick-community/`
- 예정 주소: **https://pick.1yeol.com**
- 스택: 정적 프론트엔드 + **Cloudflare Pages Functions(Workers API)** + **Cloudflare D1(SQLite)** + **Cloudflare Turnstile** + Google AdSense(placeholder 3슬롯)
- 서버비: **0원** (Cloudflare 무료 티어 전제, 상시 서버·별도 DB 없음)
- **현재 상태: 라이브 배포 완료 (2026-12-17 12:35 KST)** — https://pick.1yeol.com
  - GitHub `stst12345/pick-community` (공개) → Cloudflare Pages `pick-community` (Git 자동 배포, production=main)
  - Cloudflare D1 `pick-community-db` (`a2aec16e-e119-43c7-ab77-8f12f5d8fee3`) — schema+seed 적용 후 2026-12-17 13시 `migrate_relations.sql`·`seed_relations.sql` 추가 적용(질문 58·투표 17,899·댓글 177·최종후기 51)
  - Turnstile 위젯 `pick-community (pick.1yeol.com)` — 사이트 키는 `wrangler.toml [vars]`, 비밀 키는 Pages production secret
  - 애드센스 실슬롯: 상단 `4749390953` · 인아티클 `9646494416` · 멀티플렉스 `8199670470`
  - 서치콘솔 `sc-domain:1yeol.com`에 `https://pick.1yeol.com/sitemap.xml` 제출(30 URL 발견) 및 `/` 색인 생성 요청 완료 (2026-12-17 13시 연애·친구·가족 30개 추가로 sitemap 60 URL)

---

## 1. 완성된 기능

| 요구사항 | 구현 내용 |
|---|---|
| 실제 DB CRUD | 질문 등록·조회·수정·삭제(소프트 삭제), 투표, 댓글, 댓글 공감, 최종 후기 등록·수정·삭제, 질문/댓글 신고 — 모두 D1(SQLite) `schema.sql` + API 왕복 |
| 로그인 없는 1초 참여 | 브라우저가 만든 익명 참여 키(`X-Voter-Id`, localStorage)만 사용. 회원가입·로그인·이메일 없음. 투표 유니크 제약으로 중복 방지 |
| 투표 직후 피드백 | A/B 누르는 순간 선택 강조 + **퍼센트 막대 애니메이션 + 숫자 카운트업**, 베스트 이유 2개 + 질문자 최종 후기 미리보기 + 한 줄 이유 입력칸이 카드 안에 펼쳐짐 |
| 질문 작성 3칸 폼 | ① 한 줄 질문(+카테고리) ② A/B 카드(이름 + 가격·핵심 조건 1줄) ③ 짧은 상황 메모 + **4자리 숫자 비밀번호** |
| 질문자 도구 | 4자리 비밀번호로 확인 후 수정·삭제·**✅ 최종 선택 후기** 작성/수정/삭제. 비밀번호는 salt + SHA-256 해시로 저장하고 원문은 저장하지 않음 |
| 스팸 방지 | Cloudflare Turnstile 연동 구조(질문 작성에 적용) + 금칙어·링크 필터 + 허니팟 + 연속 등록 제한 + 신고 버튼 |
| 첫 화면 = VS 카드 피드 | 컴팩트 히어로 아래에 바로 VS 카드 피드. 데스크톱 1440×1000에서 첫 카드 전체가 첫 화면 안에 들어옴(테스트 검증) |
| 카테고리 필터 | `전체` · `🛒 쇼핑·가전` · `💳 구독·요금제` · `🏠 자취·공간` · `🎁 선물·진로` · `💞 연애·친구·가족` + 인기순/최신순 |
| 공유 | `공유` 버튼 → `/q/:id` 링크 클립보드 복사 + 토스트. `/q/:id`는 질문별 OG/Twitter 메타를 가진 공유 카드 HTML을 반환하고 사람은 `/?q=id` 상세 모달로 이동 |
| SEO/GEO | `privacy.html`, `robots.txt`, `sitemap.xml`(질문 58개 URL 포함), `ads.txt`, `og-image.png`(1200×630), JSON-LD `WebApplication` + `FAQPage`, 화면 FAQ 6문항 |
| 애드센스 3슬롯 분리 | 상단 디스플레이 `0000000001` · 투표 결과와 댓글 사이 인아티클 `0000000002` · 하단 멀티플렉스 `0000000003`, 모두 `ca-pub-3132562341790872` placeholder |
| 씨앗 데이터 | 기존 4개 카테고리 × 7개 = 28개 + **💞 연애·친구·가족 30개** = **질문 58개**, 초기 투표 **17,899표**, 이유 댓글 **177개**, 최종 후기 **51개** (`seed.sql` / 신규만 `seed_relations.sql`) |

### 화면 흐름

1. **피드 카드** — 질문, 상황 메모, A/B 카드(이름·조건), 참여자 수. 투표 전에는 결과를 숨겨 호기심을 유발.
2. **A/B 클릭** — `POST /api/questions/:id/vote` → 카드 내부에 결과 막대·퍼센트·표수·베스트 이유·최종 후기·한 줄 이유 폼이 펼쳐짐.
3. **전체 보기 상세 모달** — 큰 VS 결과, 질문자 최종 후기, **인아티클 광고 placeholder**, 베스트/최신 댓글, 댓글 공감·신고, 질문자 도구(비밀번호 잠금 해제 → 수정/삭제/최종 후기).
4. **질문 올리기 모달** — 3단계 섹션(01 질문 / 02 A vs B / 03 상황·비밀번호), 서버 필드 오류 인라인 표시.
5. **신고 모달** — 사유 선택 + 추가 설명, 질문/댓글 모두 가능, 동일 대상 중복 신고 409.

---

## 2. 파일 구성

```
work/pick-community/
├─ public/                       # Cloudflare Pages 정적 출력 디렉터리
│  ├─ index.html                 # 피드·모달·FAQ·JSON-LD·애드센스 3슬롯 placeholder
│  ├─ style.css                  # 반응형 디자인 시스템 (모바일 390px 대응)
│  ├─ app.js                     # 의존성 0 프론트엔드 앱
│  ├─ privacy.html               # 개인정보처리방침 (AdSense·Turnstile·D1 고지)
│  ├─ robots.txt / sitemap.xml   # SEO (질문별 /q/1..58 포함)
│  ├─ ads.txt                    # google.com, pub-3132562341790872, DIRECT
│  ├─ og-image.png               # 1200×630 공유 카드 이미지
│  ├─ admin.html                 # /admin 관리자 페이지 (noindex, 애드센스 없음)
│  ├─ admin.css                  # 관리자 화면 스타일 (모바일·데스크톱)
│  ├─ admin.js                   # 로그인·대시보드·신고/질문/댓글 처리 (의존성 0)
│  ├─ _headers                   # 보안 헤더 (X-Frame-Options 등)
├─ functions/
│  ├─ api/[[path]].js            # Cloudflare Pages Functions API (D1) — 프로덕션용
│  └─ q/[id].js                  # 질문별 공유 카드 메타 + /?q=id 이동
├─ schema.sql                    # D1/SQLite 스키마 (7개 테이블)
├─ seed.sql                      # 씨앗 58문항 데이터 (생성 결과, 전체 재구축용)
├─ seed_relations.sql            # 💞 연애·친구·가족 30문항만 (id 29~58, 라이브 추가 적용용)
├─ migrate_relations.sql         # questions.category CHECK에 relations 추가 (D1 테이블 재구성·기존 데이터 보존)
├─ local_server.py               # 로컬 SQLite D1 에뮬레이션 + 동일 API 계약 서버
├─ tools/build_seed.py           # seed.sql · seed_relations.sql 생성기(구조화 데이터)
├─ tools/make_og.py              # og-image.png 생성기
├─ tests/test_api.py             # 로컬 API 왕복 테스트 235건 (관리자 포함)
├─ tests/test_ui.py              # Chromium UI 종단 테스트 127건 + 스크린샷
├─ tests/test_functions_js.py    # Functions JS 문법·공통 헬퍼·라우트 패리티 검사 116건
├─ docs/seed-research.md         # web_search 조사 메모와 씨앗 주제 표(기존 28 + 관계 30)
├─ wrangler.toml                 # Pages + D1 바인딩 설정 (database_id 교체 필요)
└─ README.md
```

스크린샷:
- **대표**: `attachments/2026-12-17/pick-community-preview.png` (투표 후 결과·베스트 이유가 펼쳐진 데스크톱 피드)
- 부가: `work/pick-community/screenshots/01-desktop-voted.png`, `04-mobile-voted.png`

---

## 3. 로컬 실행 · 테스트

```bash
cd work/pick-community

# 1) 로컬 서버 (SQLite D1 에뮬레이션, http://127.0.0.1:8788)
python3 local_server.py --port 8788 --fresh

# 2) API 왕복 테스트
python3 tests/test_api.py

# 3) Functions JS 정적/헬퍼 테스트
python3 tests/test_functions_js.py

# 4) 실제 Chromium UI 테스트 + 대표 스크린샷 생성
LD_LIBRARY_PATH=/workspace/.libs/usr/lib/x86_64-linux-gnu python3 tests/test_ui.py
```

### 검증 결과 (2026-12-17)

| 테스트 | 결과 | 범위 |
|---|---:|---|
| `tests/test_api.py` | **235 / 235 PASS** | health/config(카테고리 5개), 씨앗 58개·카테고리 7×4+관계 30·정렬, 상세, 투표·중복 409, 댓글·금칙어·링크·연속 제한 429, 공감·중복, 신고·중복, 질문 검증·허니팟·비밀번호 해시, 연속 등록 3/10분 제한, 수정·최종 후기 저장/수정/삭제, 질문 삭제 후 피드/상세/투표 차단, 공유 페이지 OG 메타, 정적 파일·애드센스 3슬롯·sitemap 60 URL, Turnstile 게이트 + **관리자 로그인(아이디+비밀번호)·세션 쿠키·401 보호·신고 처리(숨김/삭제/무시)·질문 숨김/복구/삭제·댓글 숨김/복구/삭제·로그아웃·미설정 503** |
| `tests/test_ui.py` | **127 / 127 PASS** | 문서·SEO·JSON-LD·광고 슬롯, 1초 투표 후 71%/29% 막대·베스트 이유·최종 후기, 새로고침 유지, **연애·친구·가족 필터 30개**, 필터·정렬, 상세 모달·댓글 공감·공유·신고, 3칸 질문 작성, 질문자 잠금 해제·수정·삭제, 모바일 390px + **관리자 로그인 화면·틀린 비밀번호 오류·대시보드 요약·신고 처리·질문 숨김/복구·검색·댓글 숨김/복구·로그아웃·모바일 390px 오버플로 0** |
| `tests/test_functions_js.py` | **116 / 116 PASS** | Functions JS 문법(QuickJS), 공통 검증/금칙어/퍼센트/이스케이프/쿠키/상수시간 비교 헬퍼, Python 로컬 서버와 엔드포인트 패리티, **relations 카테고리 라벨·seed_relations.sql 30문항(id 29~58)·CHECK 제약·sitemap 60 URL**, **관리자 라우트·noindex·애드센스 미포함·robots 차단 패리티** |

> **검증 범위**: 2026-12-17 라이브 배포 후 `https://pick.1yeol.com/api/health`·`/api/questions`로 실제 D1 반영을 확인했다. 로컬 검증은 `local_server.py`(동일 SQL·동일 응답 계약의 SQLite 에뮬레이션)와 QuickJS 패리티 검사로 수행했고, 라이브 반영 후에는 `https://pick.1yeol.com`에서 `💞 연애·친구·가족` 필터·신규 질문 표시를 스크린샷으로 확인했다(2026-12-17).

---

## 4. DB 스키마 (`schema.sql`)

| 테이블 | 역할 | 주요 제약 |
|---|---|---|
| `questions` | 질문·A/B 카드·상황 메모·비밀번호 해시·상태 | `category IN (shopping, subscription, living, gift, relations)`, `status IN (active, hidden, deleted)` |
| `votes` | 투표 | `UNIQUE(question_id, voter_key)` — 질문당 1인 1표 |
| `comments` | 한 줄 이유 댓글(선택 A/B) | `likes`, `is_hidden`, `author_nick`(기본 익명) |
| `comment_likes` | 댓글 공감 | `PRIMARY KEY(comment_id, voter_key)` |
| `final_reviews` | 질문자의 최종 선택 후기 | `question_id UNIQUE` (질문당 1개, upsert) |
| `reports` | 신고 | 질문/댓글 각각 `reporter_key` 부분 유니크 인덱스로 중복 방지 |
| `rate_events` | 연속 등록 제한 기록 | `(client_key, action, created_at)` 인덱스 |

- 질문 작성: 10분에 3개 (`question`)
- 댓글 작성: 1분에 3개 (`comment`)
- 신고: 10분에 5건 (`report`)
- `client_key` = SHA-256(접속 IP + 익명 참여 키) 앞 32자 — 원문 IP를 별도 저장하지 않음.

### 씨앗 데이터

- `tools/build_seed.py` → `seed.sql`(58개 질문: 기존 7×4 + 관계 30)과 `seed_relations.sql`(관계 30개, id 29~58) 재생성. 합계 17,899표, 177댓글, 51최종후기.
- 라이브 D1에는 `migrate_relations.sql`(category CHECK에 relations 추가, 기존 데이터 백업·복원) → `seed_relations.sql` 순서로만 추가 적용해 기존 28개 질문·투표를 보존했다.
- 모든 INSERT는 `INSERT OR IGNORE` + 명시적 id라 `seed.sql`을 다시 실행해도 중복이 생기지 않는다(이미 운영 중인 사용자 글은 건드리지 않음).
- 씨앗 질문은 `password_hash='seed-account-disabled'`로 공개 비밀번호 수정·삭제가 불가능하다.

---

## 5. API 계약 (`/api/*`)

| METHOD | PATH | 설명 |
|---|---|---|
| GET | `/api/health` | DB 연결 확인 `{ok, db:"ok", runtime}` |
| GET | `/api/config` | Turnstile 공개키·활성 여부, 애드센스 placeholder 설정, 카테고리 |
| GET | `/api/questions?category=&sort=hot\|new&limit=` | 피드 목록 + 통계 + `topComments`(2개) + `finalReview` + `myVote` |
| GET | `/api/questions/:id` | 상세 + 전체 댓글(`comments`) + `topComments` + 최종 후기 |
| GET | `/api/questions/:id/comments?sort=best\|new` | 댓글 목록 |
| POST | `/api/questions` | 질문 등록 (Turnstile·rate limit·허니팟·금칙어) → 201 `{id, question}` |
| PUT | `/api/questions/:id` | 비밀번호 확인 후 질문 수정 |
| DELETE | `/api/questions/:id` | 비밀번호 확인 후 소프트 삭제(`status=deleted`) |
| POST | `/api/questions/:id/verify` | 질문자 4자리 비밀번호 확인 |
| POST | `/api/questions/:id/vote` | 투표 `{choice:"A"\|"B"}` → 201. 중복 시 409 `already_voted` + 현재 결과 |
| POST | `/api/questions/:id/comments` | 한 줄 이유 댓글 `{body, choice?}` |
| POST | `/api/questions/:id/final` | 최종 후기 upsert `{choice, body, password}` |
| POST | `/api/questions/:id/final/delete` | 최종 후기 삭제 `{password}` (DELETE body 이슈 회피) |
| POST | `/api/questions/:id/report` | 질문 신고 `{reason, detail?}` |
| POST | `/api/comments/:id/like` | 댓글 공감 (중복 409) |
| POST | `/api/comments/:id/report` | 댓글 신고 (중복 409) |

공통: JSON 응답, `X-Voter-Id` 헤더(익명 참여 키, `[A-Za-z0-9_-]{8,64}`), 오류 `{ok:false, error, message, fields?}`.
HTTP 상태: 400 검증/금칙어/Turnstile, 403 비밀번호 불일치, 404 없음/삭제됨, 409 중복, 429 연속 제한.

---

## 6. 스팸 방지 설계

- **Cloudflare Turnstile (질문 작성)**: 위젯 컨테이너 `#create-turnstile`. `/api/config`가 `TURNSTILE_SITE_KEY`를 내려주면 프론트가 explicit 위젯을 렌더링하고, 서버(Pages Function)는 `TURNSTILE_SECRET_KEY`로 `siteverify` 검증한다. 로컬은 키가 없으면 자동 비활성(`turnstileEnabled:false`), 비밀키가 설정된 상태에서 토큰이 없으면 400 `turnstile_failed`(테스트 검증).
  - 1초 참여가 핵심인 댓글은 Turnstile 챌린지를 붙이지 않고, **금칙어·링크 필터 + 1분 3개 제한 + 신고**로 막는다. (질문 작성은 10분 3개 제한)
- **금칙어·링크 필터**: 욕설·도박·불법대출·성인광고 단어 + `http(s)://`, `www.`, `t.me/`, `open.kakao.com`, 카톡/텔레그램 문의 패턴. 질문·선택지·상황 메모·댓글·최종 후기·신고 설명에 공통 적용.
- **허니팟**: 작성 폼의 숨김 `website` 필드에 값이 있으면 400 `spam`.
- **연속 등록 제한**: `rate_events` 테이블 기반, IP+참여키 해시 단위.
- **신고**: 질문·댓글 모두 신고 모달, 사유 4종 + 상세 200자, 동일 대상 중복 신고 409.
- **비밀번호**: 4자리 숫자 검증, 랜덤 16-hex salt + SHA-256. 평문 저장·응답 노출 없음.

---

## 7. 애드센스 3슬롯 placeholder

게시자: `ca-pub-3132562341790872` · `public/ads.txt` 포함.

| 위치 | DOM | 형식 | placeholder 슬롯 |
|---|---|---|---|
| 상단 디스플레이 | `#ad-top` (피드 상단) | `data-ad-format="auto"`, `data-full-width-responsive="true"` | `0000000001` |
| 인아티클 | `#ad-mid` (**상세 모달의 투표 결과와 댓글 사이**) | `data-ad-format="fluid"`, `data-ad-layout="in-article"` | `0000000002` |
| 하단 멀티플렉스 | `#ad-bottom` (피드 아래) | `data-ad-format="autorelaxed"` | `0000000003` |

- `window.PICK_CONFIG.adsense.enabled`가 `false`이고 슬롯이 `000000000X`인 동안에는 **ad request를 전혀 보내지 않고**(`app.js`의 `cfgSlotEnabled` 가드) 점선 placeholder만 표시한다. 잘못된/미발급 슬롯으로 요청해 광고가 0% 송출되던 이전 사례를 피하려는 구조.
- 실슬롯 발급 후 `public/index.html`의 `window.PICK_CONFIG.adsense`에서 `enabled: true`와 발급된 3개 슬롯 ID만 교체하면 된다. 로더 스크립트(`adsbygoogle.js?client=ca-pub-3132562341790872`)는 이미 포함되어 있다.
- `index.html`의 `<ins class="adsbygoogle">` 3개는 처음부터 DOM에 존재하며, 인아티클 광고는 상세 모달을 처음 열 때 활성화된다.

---

## 8. SEO / GEO

- `<title>`, meta description, keywords, canonical `https://pick.1yeol.com/`, OG/Twitter 카드(`og-image.png` 1200×630).
- JSON-LD `@graph`: `WebApplication` + `FAQPage`(화면 FAQ 6문항과 동일 내용).
- 질문별 공유 페이지 `/q/:id`: `functions/q/[id].js`가 D1에서 질문을 읽어 `og:title`·`og:description`(A/B 이름·조건·투표 수)·`og:url`·`canonical`을 질문별로 생성하고, 사람은 `/?q=id`로 즉시 이동시켜 상세 모달을 연다.
- `sitemap.xml`: 홈·개인정보처리방침·`/q/1..58` 총 60개 URL.
- `robots.txt`: `/api/` 크롤링 차단, sitemap 명시.
- `privacy.html`: 쿠키·Google AdSense 맞춤광고 고지 및 거부 링크, Cloudflare 처리위탁, 4자리 비밀번호 해시, 익명 참여 키, 보관기간, 이용자 권리.

---

## 9. 관리자 페이지 (`/admin`)

로그인한 운영자만 신고·질문·댓글을 처리하는 페이지. 검색엔진에 노출되지 않도록 `noindex,nofollow` + `robots.txt Disallow: /admin` 이며, 애드센스 스크립트를 넣지 않는다.

### 9-1. 접근 정보

| 항목 | 값 | 두는 곳 |
|---|---|---|
| 아이디 | `ADMIN_USERNAME` (`fly9496`) | `wrangler.toml [vars]` / Pages Production 변수 |
| 비밀번호 | `ADMIN_PASSWORD` (8자 이상) | **Cloudflare Pages Production Secret** (코드·저장소·README에 저장하지 않음) |

- 두 값 중 하나라도 없으면 `/api/admin/login`은 503 `admin_not_configured`를 돌려주고, 다른 `/api/admin/*`는 401이다.
- 로그인 성공 시 `pick_admin` 쿠키(HttpOnly·SameSite=Strict·Path=/·12시간, https에서 Secure)를 발급한다. 토큰은 `ADMIN_USERNAME|ADMIN_PASSWORD`를 키로 한 HMAC-SHA256 서명이라 서버 세션 저장소가 없다. 비밀번호를 바꾸면 기존 쿠키는 자동으로 무효가 된다.
- 로그인 시도는 IP 기준 10분에 10회로 제한하고, 실패만 카운트한다(`rate_events` 재사용).

### 9-2. 관리자 API

| 메서드 · 경로 | 설명 |
|---|---|
| `POST /api/admin/login` | `{username, password}` 검증 → 세션 쿠키 |
| `POST /api/admin/logout` | 쿠키 삭제 |
| `GET /api/admin/me` | 세션 유효 확인(만료 시각 포함) |
| `GET /api/admin/overview` | 질문(공개/숨김/삭제)·투표·댓글(숨김)·미처리 신고·최종후기 수 |
| `GET /api/admin/reports?status=open\|resolved\|all` | 신고 목록 + 대상 질문·댓글 본문, 같은 대상 신고 건수 |
| `POST /api/admin/reports/:id/resolve` | `{action: "dismiss"\|"hide"\|"delete"}` — 신고 닫기/대상 숨김/대상 삭제(같은 대상의 다른 미처리 신고도 함께 정리) |
| `GET /api/admin/questions?status=all\|active\|hidden\|deleted&search=` | 질문 목록·검색(질문/선택지/메모) |
| `POST /api/admin/questions/:id/hide` · `/restore` · `DELETE /api/admin/questions/:id` | 숨김·복구·삭제(소프트 삭제, 되살릴 수 없음) |
| `GET /api/admin/comments?status=all\|visible\|hidden&search=` | 댓글 목록·검색 |
| `POST /api/admin/comments/:id/hide` · `/restore` · `DELETE /api/admin/comments/:id` | 댓글 숨김·복구·삭제 |

`POST /api/admin/login`(과 로그아웃)을 뺀 모든 `/api/admin/*`는 세션 쿠키가 없거나 위조·만료면 **401**을 돌려준다.

### 9-3. 화면

- 로그인 화면(아이디·비밀번호) → 로그인 후 대시보드(요약 카드 4개 + **신고 관리 / 질문·후기 관리 / 댓글 관리** 탭).
- 신고 탭: 미처리·처리됨·전체 필터, 대상 본문과 신고 사유를 함께 보여주고 `숨기기 / 삭제 / 신고 무시`를 한 번에 처리.
- 질문 탭: 전체·공개·숨김·삭제 필터와 검색, `숨기기 / 복구 / 삭제`.
- 댓글 탭: 전체·공개·숨김 필터와 검색, `숨기기 / 복구 / 삭제`.
- 파괴적 동작(질문·댓글 삭제)은 브라우저 확인창을 한 번 거친다. 390px 모바일에서도 가로 스크롤 없이 동작.

---

## 10. 배포 절차

### 10-1. Cloudflare D1

```bash
cd work/pick-community
npx wrangler d1 create pick-community-db
# 출력된 database_id를 wrangler.toml의 REPLACE_WITH_D1_DATABASE_ID에 교체

npx wrangler d1 execute pick-community-db --remote --file schema.sql
npx wrangler d1 execute pick-community-db --remote --file seed.sql
```

### 10-2. Cloudflare Turnstile

1. Cloudflare Dashboard → Turnstile → 사이트 추가 (`pick.1yeol.com`, `pick-community.pages.dev`).
2. Pages 프로젝트 환경변수(Production):
   - `TURNSTILE_SITE_KEY` = 위젯 사이트 키 (공개)
   - `TURNSTILE_SECRET_KEY` = 비밀 키 (Secret으로 저장)
3. 로컬은 키가 없으면 자동 비활성, 배포 후 `/api/config`의 `turnstileEnabled:true` 확인.

### 10-3. GitHub → Cloudflare Pages

```bash
gh repo create stst12345/pick-community --public --source=. --remote=origin --push
```

Cloudflare Pages 프로젝트 생성:
- Framework preset: **None**
- Build command: 없음 (정적 파일 그대로)
- Build output directory: **`public`**
- Functions directory: 루트의 `functions` 자동 인식 (`wrangler.toml`의 `pages_build_output_dir = "public"`)
- D1 binding: `DB` → `pick-community-db` (Production·Preview 모두)
- 환경변수: `TURNSTILE_SITE_KEY`, `TURNSTILE_SECRET_KEY`

### 10-4. 도메인 연결

- Cloudflare `1yeol.com` DNS에 `pick` CNAME → `<project>.pages.dev` (Proxied)
- Pages Custom domain에 `pick.1yeol.com` 추가 → SSL 활성 → `https://pick.1yeol.com/` HTTP 200 확인.

### 10-5. 애드센스 실슬롯 발급

1. AdSense → 광고 → 광고 단위에서 3종 발급: 디스플레이(반응형), 인아티클, 멀티플렉스.
2. `public/index.html`의 `window.PICK_CONFIG.adsense`에 3개 ID 입력 + `enabled: true`.
3. 배포 후 3곳에서 광고 요청·송출 확인. (placeholder 상태에서는 요청 없음)

### 10-6. 배포 후 스모크 체크

```bash
curl -i https://pick.1yeol.com/api/health
curl -s "https://pick.1yeol.com/api/questions" | head
# 브라우저: 질문 1건 작성 → 새로고침 → 비밀번호로 수정 → 투표 → 댓글 → 최종 후기 → 삭제
# Google Search Console: pick.1yeol.com 속성 추가 + sitemap.xml 제출
```

---

## 11. 승인 요청 시 함께 볼 항목

- 예정 도메인: `pick.1yeol.com`, GitHub 저장소 이름 예시 `stst12345/pick-community`
- 예상 비용: Cloudflare Pages/Workers/D1/Turnstile 무료 한도 내 **0원** (D1 무료: 일일 읽기 500만 행·쓰기 10만 행 수준, 이 서비스 규모에서 충분)
- 발급 필요한 것: Cloudflare D1 database_id, Turnstile site/secret key, AdSense 광고 단위 3개 ID
- 배포 후 사용자가 해야 할 일: 없음 (Search Console·AdSense 연결까지 대행 가능). 단, AdSense 실광고 송출 확인은 승인·전파 시간이 필요할 수 있음.

---

## 12. 알려진 한계 / 후속 아이디어

- 실제 D1 원격 실행·Turnstile 실키 검증·AdSense 송출은 **승인 후 배포 시점에** 확인해야 한다(현재는 로컬 SQLite 에뮬레이션 + JS 문법/헬퍼 테스트).
- 질문 비밀번호를 잊으면 질문자 본인이 수정·삭제할 수 없다(운영자 DB에서만 처리). 비밀번호 재설정용 이메일을 받지 않는 것은 개인정보 최소화 설계의 결과.
- 4자리 비밀번호는 질문 단위 소유권 확인용이며 계정 비밀번호가 아니다. 운영 규모가 커지면 무차별 대입 방지(시도 제한) 또는 6자리 확대를 고려할 수 있다.
- 신고 처리는 `/admin` 관리자 페이지에서 숨김·삭제·무시로 끝낼 수 있다. 관리자 계정은 1개(공용 아이디·비밀번호)이므로, 운영자가 늘면 계정 분리와 감사 로그를 고려한다.
- 씨앗 질문 58개(기존 28 + 💞 연애·친구·가족 30)는 2026-12-17 커뮤니티 논의 주제를 바탕으로 새로 쓴 예시이며, 실제 커뮤니티 글 인용·복제가 아니다. 출처 링크는 `docs/seed-research.md`.
- 모바일·데스크톱 모두 의존성 0, 빌드 단계 없음. 이미지 최적화는 `og-image.png` 하나뿐.
