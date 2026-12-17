-- ⚖️ 픽! 결정소 초기 씨앗 데이터 (질문 28개 · 투표 · 이유 댓글 · 최종 후기)
-- 2026-12-17 한국 커뮤니티 논의(로봇청소기 구독/가성비, 건조기·식세기, 알뜰폰,
--   전월세·오피스텔, 이직 연봉/워라밸, 선물 고민)를 바탕으로 새로 작성한 예시입니다.
-- 적용: wrangler d1 execute pick-community-db --remote --file seed.sql
PRAGMA foreign_keys = ON;

-- [01] shopping — 로봇청소기, 일시불로 살까? 구독할까?
INSERT OR IGNORE INTO questions (id, question, category, option_a_name, option_a_detail, option_b_name, option_b_detail, context, password_hash, password_salt, status, created_at, updated_at) VALUES (1, '로봇청소기, 일시불로 살까? 구독할까?', 'shopping', '일시불 구매', '로보락·드리미 60~90만원대, 내 것', '월 구독', 'LG·삼성 월 3~5만원, AS 포함', '34평, 반려동물 없음. 3년 이상 쓸 것 같아요. 초기 목돈은 부담돼요.', 'seed-account-disabled', 'seed', 'active', '2026-12-16T22:00:00.000Z', '2026-12-16T22:00:00.000Z');
WITH RECURSIVE seq(x) AS (SELECT 1 UNION ALL SELECT x + 1 FROM seq WHERE x < 310) INSERT OR IGNORE INTO votes (question_id, choice, voter_key, created_at) SELECT 1, CASE WHEN x <= 184 THEN 'A' ELSE 'B' END, 'seed-1-' || x, '2026-12-16T22:00:00.000Z' FROM seq;
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (1, 1, 'A', '3년 쓰면 구독료가 본체값을 넘어요. 소모품은 알리에서 사니 월 1만원도 안 들었습니다.', '가성비탐험가', 46, '2026-12-16T22:35:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (2, 1, 'B', 'AS 한 번 받으면 마음 편해요. 고장 나도 새 모델로 바꿔 주니 3년마다 신제품 쓰는 셈.', '고민많은곰', 28, '2026-12-16T23:30:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (3, 1, 'A', '직배수 안 되는 집이면 구독도 설치가 애매한 건 같아요. 일시불 + 물통형이 속 편했습니다.', '방구석전문가', 17, '2026-12-17T00:25:00.000Z');
INSERT OR IGNORE INTO final_reviews (id, question_id, choice, body, created_at, updated_at) VALUES (1, 1, 'A', '일시불로 샀는데 1년 반째 만족합니다. 소모품비가 월 1만원쯤이라 구독보다 덜 나갔어요.', '2026-12-17T02:00:00.000Z', '2026-12-17T02:00:00.000Z');

-- [02] shopping — 1인 가구 첫 가전, 건조기 vs 식기세척기?
INSERT OR IGNORE INTO questions (id, question, category, option_a_name, option_a_detail, option_b_name, option_b_detail, context, password_hash, password_salt, status, created_at, updated_at) VALUES (2, '1인 가구 첫 가전, 건조기 vs 식기세척기?', 'shopping', '건조기', '수건·이불 즉시 뽀송, 80~120만원', '식기세척기', '설거지 30분 절약, 60~100만원', '8평 원룸, 주 4일 집밥. 설거지가 제일 귀찮고 베란다가 좁아요.', 'seed-account-disabled', 'seed', 'active', '2026-12-16T12:00:00.000Z', '2026-12-16T12:00:00.000Z');
WITH RECURSIVE seq(x) AS (SELECT 1 UNION ALL SELECT x + 1 FROM seq WHERE x < 374) INSERT OR IGNORE INTO votes (question_id, choice, voter_key, created_at) SELECT 2, CASE WHEN x <= 210 THEN 'A' ELSE 'B' END, 'seed-2-' || x, '2026-12-16T12:00:00.000Z' FROM seq;
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (4, 2, 'B', '식기세척기는 진짜 삶의 질이 달라져요. 하루 30분을 1년이면 180시간 아낍니다.', '냉장고정리왕', 51, '2026-12-16T12:35:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (5, 2, 'A', '원룸이면 건조기 자리 잡기가 더 어려워요. 설치 여부부터 확인하세요.', '퇴근후취미', 33, '2026-12-16T13:30:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (6, 2, 'B', '국물 묻은 그릇 안 헹구고 넣으면 냄새 납니다. 그래도 설거지보다 훨씬 낫아요.', '신혼3년차', 19, '2026-12-16T14:25:00.000Z');
INSERT OR IGNORE INTO final_reviews (id, question_id, choice, body, created_at, updated_at) VALUES (2, 2, 'B', '식세기 샀는데 설거지 스트레스가 사라졌어요. 건조기는 코인빨래방으로 버티는 중입니다.', '2026-12-16T16:00:00.000Z', '2026-12-16T16:00:00.000Z');

-- [03] shopping — 로봇청소기 100만원 국산 vs 60만원 중국 가성비?
INSERT OR IGNORE INTO questions (id, question, category, option_a_name, option_a_detail, option_b_name, option_b_detail, context, password_hash, password_salt, status, created_at, updated_at) VALUES (3, '로봇청소기 100만원 국산 vs 60만원 중국 가성비?', 'shopping', '국산 플래그십', '삼성·LG 2026년형, AS·직배수 편의', '중국 가성비', '드리미·모바, 물걸레 성능 우선', '물걸레 온수세탁이 꼭 필요하고 AS는 1~2년에 한 번이면 충분해요.', 'seed-account-disabled', 'seed', 'active', '2026-12-16T02:00:00.000Z', '2026-12-16T02:00:00.000Z');
WITH RECURSIVE seq(x) AS (SELECT 1 UNION ALL SELECT x + 1 FROM seq WHERE x < 240) INSERT OR IGNORE INTO votes (question_id, choice, voter_key, created_at) SELECT 3, CASE WHEN x <= 88 THEN 'A' ELSE 'B' END, 'seed-3-' || x, '2026-12-16T02:00:00.000Z' FROM seq;
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (7, 3, 'B', '물걸레 성능만 보면 드리미·모바가 위예요. 국산은 2026년 모델부터 따라왔다는 평이 많고요.', '눈물의영수증', 37, '2026-12-16T02:35:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (8, 3, 'A', 'AS 한 번 보내는 데 2주 걸리면 그 사이 집이 먼지밭입니다. 국산이 편했어요.', '선물포장중', 29, '2026-12-16T03:30:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (9, 3, 'B', '부품이 알리에 많아서 2년마다 배터리·솔 갈아 쓰기 좋아요.', '한달살이', 22, '2026-12-16T04:25:00.000Z');
INSERT OR IGNORE INTO final_reviews (id, question_id, choice, body, created_at, updated_at) VALUES (3, 3, 'B', '드리미로 갔는데 물걸레 냄새가 확 줄었어요. AS는 아직 한 번도 안 받았습니다.', '2026-12-16T06:00:00.000Z', '2026-12-16T06:00:00.000Z');

-- [04] shopping — 무선청소기만 vs 로봇청소기만, 하나만 산다면?
INSERT OR IGNORE INTO questions (id, question, category, option_a_name, option_a_detail, option_b_name, option_b_detail, context, password_hash, password_salt, status, created_at, updated_at) VALUES (4, '무선청소기만 vs 로봇청소기만, 하나만 산다면?', 'shopping', '무선청소기', '20~40만원, 틈새·침구까지 한 번에', '로봇청소기', '70~100만원, 매일 바닥 자동 청소', '24평 아파트, 집에서 일해요. 침구·소파 먼지는 따로 보여요.', 'seed-account-disabled', 'seed', 'active', '2026-12-15T16:00:00.000Z', '2026-12-15T16:00:00.000Z');
WITH RECURSIVE seq(x) AS (SELECT 1 UNION ALL SELECT x + 1 FROM seq WHERE x < 252) INSERT OR IGNORE INTO votes (question_id, choice, voter_key, created_at) SELECT 4, CASE WHEN x <= 114 THEN 'A' ELSE 'B' END, 'seed-4-' || x, '2026-12-15T16:00:00.000Z' FROM seq;
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (10, 4, 'A', '로봇은 바닥만 해요. 소파·침대·틈새는 무선청소기라야 됩니다.', '알뜰왕', 31, '2026-12-15T16:35:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (11, 4, 'B', '매일 돌려 놓으면 발바닥이 다르더라고요. 무선은 한 달에 한 번 꺼내요.', '대학원생', 39, '2026-12-15T17:30:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (12, 4, 'B', '거실이 넓고 바닥 정리가 되어 있으면 로봇이 압승입니다.', '자취3년차', 14, '2026-12-15T18:25:00.000Z');

-- [05] shopping — 에어프라이어 vs 미니 오븐, 자취방에 하나만?
INSERT OR IGNORE INTO questions (id, question, category, option_a_name, option_a_detail, option_b_name, option_b_detail, context, password_hash, password_salt, status, created_at, updated_at) VALUES (5, '에어프라이어 vs 미니 오븐, 자취방에 하나만?', 'shopping', '에어프라이어', '1~3인용 4~6L, 8~15만원', '미니 오븐', '베이킹·그라탕 가능, 20~35만원', '5평 원룸, 냉동식품·토스트 위주. 오븐 토스트도 가끔 먹고 싶어요.', 'seed-account-disabled', 'seed', 'active', '2026-12-15T06:00:00.000Z', '2026-12-15T06:00:00.000Z');
WITH RECURSIVE seq(x) AS (SELECT 1 UNION ALL SELECT x + 1 FROM seq WHERE x < 273) INSERT OR IGNORE INTO votes (question_id, choice, voter_key, created_at) SELECT 5, CASE WHEN x <= 196 THEN 'A' ELSE 'B' END, 'seed-5-' || x, '2026-12-15T06:00:00.000Z' FROM seq;
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (13, 5, 'A', '에어프라이어는 예열이 거의 없어서 냉동만두·닭강정에 압도적이에요.', '첫차초보', 44, '2026-12-15T06:35:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (14, 5, 'B', '토스트·쿠키·그라탕까지 생각하면 미니 오븐이 아쉽지 않아요. 다만 예열이 길어요.', '결정장애', 26, '2026-12-15T07:30:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (15, 5, 'A', '오븐은 10분 예열하는 사이 배가 고파서 결국 에어프라이어를 더 씁니다.', '서른셋', 18, '2026-12-15T08:25:00.000Z');
INSERT OR IGNORE INTO final_reviews (id, question_id, choice, body, created_at, updated_at) VALUES (4, 5, 'A', '에어프라이어로 갔는데 냉동식품 90%는 해결돼요. 토스트는 프라이팬으로 합니다.', '2026-12-15T10:00:00.000Z', '2026-12-15T10:00:00.000Z');

-- [06] shopping — 가습기, 초음파 vs 기화식?
INSERT OR IGNORE INTO questions (id, question, category, option_a_name, option_a_detail, option_b_name, option_b_detail, context, password_hash, password_salt, status, created_at, updated_at) VALUES (6, '가습기, 초음파 vs 기화식?', 'shopping', '초음파', '조용하고 저렴, 3~8만원', '기화식', '물때 덜 생기고 가습량 큼, 8~15만원', '30평대, 수면 중 소음과 관리 편의가 둘 다 중요해요.', 'seed-account-disabled', 'seed', 'active', '2026-12-14T20:00:00.000Z', '2026-12-14T20:00:00.000Z');
WITH RECURSIVE seq(x) AS (SELECT 1 UNION ALL SELECT x + 1 FROM seq WHERE x < 250) INSERT OR IGNORE INTO votes (question_id, choice, voter_key, created_at) SELECT 6, CASE WHEN x <= 104 THEN 'A' ELSE 'B' END, 'seed-6-' || x, '2026-12-14T20:00:00.000Z' FROM seq;
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (16, 6, 'B', '초음파는 물때가 분무돼서 가구에 하얀 가루가 쌓여요. 기화식은 그게 없어요.', '워킹맘', 35, '2026-12-14T20:35:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (17, 6, 'A', '기화식은 필터 갈아야 하고 소리가 있어요. 침실에선 초음파가 조용해요.', '가성비탐험가', 24, '2026-12-14T21:30:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (18, 6, 'B', '아기·반려동물 있으면 기화식이 안전하다는 말에 기화식으로 갔습니다.', '고민많은곰', 18, '2026-12-14T22:25:00.000Z');
INSERT OR IGNORE INTO final_reviews (id, question_id, choice, body, created_at, updated_at) VALUES (5, 6, 'B', '기화식으로 바꾸고 나서 바닥 하얀 가루가 사라졌어요. 필터는 두 달에 한 번 갈아요.', '2026-12-15T00:00:00.000Z', '2026-12-15T00:00:00.000Z');

-- [07] shopping — 로봇청소기, 직수 자동배수 vs 물통형?
INSERT OR IGNORE INTO questions (id, question, category, option_a_name, option_a_detail, option_b_name, option_b_detail, context, password_hash, password_salt, status, created_at, updated_at) VALUES (7, '로봇청소기, 직수 자동배수 vs 물통형?', 'shopping', '직수 자동배수', '설치 필요, 80~120만원', '물통형', '설치 자유, 50~80만원', '신축 오피스텔 18평, 베란다 배수구가 먼 위치라 직수 설치가 애매해요.', 'seed-account-disabled', 'seed', 'active', '2026-12-14T10:00:00.000Z', '2026-12-14T10:00:00.000Z');
WITH RECURSIVE seq(x) AS (SELECT 1 UNION ALL SELECT x + 1 FROM seq WHERE x < 228) INSERT OR IGNORE INTO votes (question_id, choice, voter_key, created_at) SELECT 7, CASE WHEN x <= 96 THEN 'A' ELSE 'B' END, 'seed-7-' || x, '2026-12-14T10:00:00.000Z' FROM seq;
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (19, 7, 'B', '직수는 배관 뚫는 순간 이사 갈 때 골치 아파요. 물통형이면 그냥 들고 가면 됩니다.', '월요병', 33, '2026-12-14T10:35:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (20, 7, 'A', '물통 비우는 거 3일에 한 번인데, 그게 은근히 큰일이에요.', '냉장고정리왕', 27, '2026-12-14T11:30:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (21, 7, 'B', '18평이면 물통으로도 충분해요. 걸레 빨래 횟수만 줄어도 만족합니다.', '퇴근후취미', 16, '2026-12-14T12:25:00.000Z');
INSERT OR IGNORE INTO final_reviews (id, question_id, choice, body, created_at, updated_at) VALUES (6, 7, 'B', '물통형으로 샀습니다. 2~3일에 한 번 비우는데 생각보다 안 귀찮아요.', '2026-12-14T14:00:00.000Z', '2026-12-14T14:00:00.000Z');

-- [08] subscription — 알뜰폰으로 갈아탈까? 통신사 유지할까?
INSERT OR IGNORE INTO questions (id, question, category, option_a_name, option_a_detail, option_b_name, option_b_detail, context, password_hash, password_salt, status, created_at, updated_at) VALUES (8, '알뜰폰으로 갈아탈까? 통신사 유지할까?', 'subscription', '알뜰폰', '월 2~4만원, 약정 없음', '통신사 요금제', '월 6~9만원, 멤버십·기기할인', '데이터 20GB면 충분하고, 약정 끝난 지 1년 됐어요. 매장 지원금도 확인해 봤어요.', 'seed-account-disabled', 'seed', 'active', '2026-12-14T00:00:00.000Z', '2026-12-14T00:00:00.000Z');
WITH RECURSIVE seq(x) AS (SELECT 1 UNION ALL SELECT x + 1 FROM seq WHERE x < 440) INSERT OR IGNORE INTO votes (question_id, choice, voter_key, created_at) SELECT 8, CASE WHEN x <= 312 THEN 'A' ELSE 'B' END, 'seed-8-' || x, '2026-12-14T00:00:00.000Z' FROM seq;
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (22, 8, 'A', '요금제만 보면 알뜰폰이 한 달 4~5만원 아껴요. 1년이면 여행 한 번 값입니다.', '칼퇴희망자', 64, '2026-12-14T00:35:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (23, 8, 'B', '통신사 멤버십·기기 할인·매장 AS 생각하면 차이가 줄어요. 가족 결합이면 더 그렇고요.', '눈물의영수증', 31, '2026-12-14T01:30:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (24, 8, 'A', '알뜰폰도 통신 3사망을 쓰는 요금제가 많아요. 품질 차이 거의 못 느꼈습니다.', '선물포장중', 22, '2026-12-14T02:25:00.000Z');
INSERT OR IGNORE INTO final_reviews (id, question_id, choice, body, created_at, updated_at) VALUES (7, 8, 'A', '알뜰폰 3만원대 요금제로 옮겼는데 6개월째 끊김 없이 잘 씁니다.', '2026-12-14T04:00:00.000Z', '2026-12-14T04:00:00.000Z');

-- [09] subscription — OTT 하나만 유지한다면, 넷플릭스 vs 디즈니+?
INSERT OR IGNORE INTO questions (id, question, category, option_a_name, option_a_detail, option_b_name, option_b_detail, context, password_hash, password_salt, status, created_at, updated_at) VALUES (9, 'OTT 하나만 유지한다면, 넷플릭스 vs 디즈니+?', 'subscription', '넷플릭스', '월 1.7만원(광고형), 지인 공유', '디즈니+', '월 1.1만원, 마블·픽사·시리즈', '주말에 2~3편 몰아보고, 가족 계정이 3명이에요.', 'seed-account-disabled', 'seed', 'active', '2026-12-13T14:00:00.000Z', '2026-12-13T14:00:00.000Z');
WITH RECURSIVE seq(x) AS (SELECT 1 UNION ALL SELECT x + 1 FROM seq WHERE x < 380) INSERT OR IGNORE INTO votes (question_id, choice, voter_key, created_at) SELECT 9, CASE WHEN x <= 248 THEN 'A' ELSE 'B' END, 'seed-9-' || x, '2026-12-13T14:00:00.000Z' FROM seq;
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (25, 9, 'A', '계정 2명이 나눠 쓰면 넷플릭스가 압도적으로 볼 게 많아요.', '동네주민', 38, '2026-12-13T14:35:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (26, 9, 'B', '디즈니+는 아이랑 볼 게 많고 가격이 착해요. 가족이면 이쪽이 낫습니다.', '알뜰왕', 27, '2026-12-13T15:30:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (27, 9, 'A', '디즈니+는 볼 때만 몰아보고 끊기 좋아요. 기본은 넷플릭스로 두고요.', '대학원생', 19, '2026-12-13T16:25:00.000Z');
INSERT OR IGNORE INTO final_reviews (id, question_id, choice, body, created_at, updated_at) VALUES (8, 9, 'A', '넷플릭스 광고형으로 유지 중인데 이번 달 본 게 12편이면 본전 뽑았어요.', '2026-12-13T18:00:00.000Z', '2026-12-13T18:00:00.000Z');

-- [10] subscription — 유튜브 프리미엄 월 1.5만원 vs 광고 참기?
INSERT OR IGNORE INTO questions (id, question, category, option_a_name, option_a_detail, option_b_name, option_b_detail, context, password_hash, password_salt, status, created_at, updated_at) VALUES (10, '유튜브 프리미엄 월 1.5만원 vs 광고 참기?', 'subscription', '프리미엄 구독', '광고 제거 + 백그라운드 재생', '무료로 계속', '월 0원, 광고·화면 켜 둔 채 재생', '출퇴근 왕복 2시간, 요리 영상 틀어놓는 일이 많아요.', 'seed-account-disabled', 'seed', 'active', '2026-12-13T04:00:00.000Z', '2026-12-13T04:00:00.000Z');
WITH RECURSIVE seq(x) AS (SELECT 1 UNION ALL SELECT x + 1 FROM seq WHERE x < 373) INSERT OR IGNORE INTO votes (question_id, choice, voter_key, created_at) SELECT 10, CASE WHEN x <= 275 THEN 'A' ELSE 'B' END, 'seed-10-' || x, '2026-12-13T04:00:00.000Z' FROM seq;
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (28, 10, 'A', '출퇴근 2시간에 광고 30초씩만 찾아도 프리미엄이 남아요. 화면 끄고 듣는 기능이 핵심입니다.', '집은편해야지', 48, '2026-12-13T04:35:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (29, 10, 'B', '광고 스킵은 그냥 습관이라 월 1.5만원은 아깝습니다. 그 돈으로 커피 마셔요.', '첫차초보', 22, '2026-12-13T05:30:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (30, 10, 'A', '요리 영상 틀어놓고 설거지할 때 화면 꺼도 소리 나오는 게 진짜 편해요.', '결정장애', 25, '2026-12-13T06:25:00.000Z');
INSERT OR IGNORE INTO final_reviews (id, question_id, choice, body, created_at, updated_at) VALUES (9, 10, 'A', '프리미엄 4개월째 쓰는데 광고 스트레스가 사라졌어요. 가족 요금제로 나눠 내고 있습니다.', '2026-12-13T08:00:00.000Z', '2026-12-13T08:00:00.000Z');

-- [11] subscription — 쿠팡 와우 vs 네이버플러스 멤버십?
INSERT OR IGNORE INTO questions (id, question, category, option_a_name, option_a_detail, option_b_name, option_b_detail, context, password_hash, password_salt, status, created_at, updated_at) VALUES (11, '쿠팡 와우 vs 네이버플러스 멤버십?', 'subscription', '쿠팡 와우', '월 7,890원, 로켓배송·로켓프레시', '네이버 멤버십', '월 4,900원, 쇼핑 적립·웹툰', '로켓배송을 월 8번, 네이버쇼핑을 월 3번 정도 써요.', 'seed-account-disabled', 'seed', 'active', '2026-12-12T18:00:00.000Z', '2026-12-12T18:00:00.000Z');
WITH RECURSIVE seq(x) AS (SELECT 1 UNION ALL SELECT x + 1 FROM seq WHERE x < 370) INSERT OR IGNORE INTO votes (question_id, choice, voter_key, created_at) SELECT 11, CASE WHEN x <= 218 THEN 'A' ELSE 'B' END, 'seed-11-' || x, '2026-12-12T18:00:00.000Z' FROM seq;
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (31, 11, 'A', '로켓배송 월 8번이면 와우가 무조건이에요. 새벽배송·반품도 편하고요.', '방구석전문가', 43, '2026-12-12T18:35:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (32, 11, 'B', '네이버 멤버십은 웹툰·네이버쇼핑 적립까지 챙기면 월 4,900원이 남아요.', '워킹맘', 34, '2026-12-12T19:30:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (33, 11, 'A', '쿠팡은 로켓프레시 장바구니를 자주 채우면 배송비만으로도 본전이에요.', '가성비탐험가', 18, '2026-12-12T20:25:00.000Z');

-- [12] subscription — 정수기 구독 vs 생수 2L 사다 놓기?
INSERT OR IGNORE INTO questions (id, question, category, option_a_name, option_a_detail, option_b_name, option_b_detail, context, password_hash, password_salt, status, created_at, updated_at) VALUES (12, '정수기 구독 vs 생수 2L 사다 놓기?', 'subscription', '정수기 구독', '월 2~4만원, 냉온수·관리 포함', '생수 구매', '월 1.5~2.5만원, 교체·배달 부담', '1인 가구, 하루 물 2L. 주방 공간이 좁아요.', 'seed-account-disabled', 'seed', 'active', '2026-12-12T08:00:00.000Z', '2026-12-12T08:00:00.000Z');
WITH RECURSIVE seq(x) AS (SELECT 1 UNION ALL SELECT x + 1 FROM seq WHERE x < 346) INSERT OR IGNORE INTO votes (question_id, choice, voter_key, created_at) SELECT 12, CASE WHEN x <= 162 THEN 'A' ELSE 'B' END, 'seed-12-' || x, '2026-12-12T08:00:00.000Z' FROM seq;
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (34, 12, 'A', '정수기 구독은 관리사님이 필터 갈아주시고 냉온수가 나와서 결국 다시 돌아왔습니다.', '신혼3년차', 38, '2026-12-12T08:35:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (35, 12, 'B', '2L 생수 24병이 월 2만원이 안 돼요. 정수기 렌탈료·설치 공간이 아깝습니다.', '월요병', 44, '2026-12-12T09:30:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (36, 12, 'B', '주방 좁으면 정수기보다 생수 한 박스가 답입니다. 배달도 무료예요.', '냉장고정리왕', 21, '2026-12-12T10:25:00.000Z');
INSERT OR IGNORE INTO final_reviews (id, question_id, choice, body, created_at, updated_at) VALUES (10, 12, 'B', '생수로 버틴 지 8개월째. 배달비 포함 월 2만원 초반이라 만족해요.', '2026-12-12T12:00:00.000Z', '2026-12-12T12:00:00.000Z');

-- [13] subscription — 전자책 구독, 밀리의 서재 vs 교보 eBook?
INSERT OR IGNORE INTO questions (id, question, category, option_a_name, option_a_detail, option_b_name, option_b_detail, context, password_hash, password_salt, status, created_at, updated_at) VALUES (13, '전자책 구독, 밀리의 서재 vs 교보 eBook?', 'subscription', '밀리의 서재', '월 7,700원~, 무제한 읽기', '교보 eBook', '월 4,900원~, 신간·크레딧', '한 달 2~3권 읽고, 최신 베스트셀러를 자주 봐요.', 'seed-account-disabled', 'seed', 'active', '2026-12-11T22:00:00.000Z', '2026-12-11T22:00:00.000Z');
WITH RECURSIVE seq(x) AS (SELECT 1 UNION ALL SELECT x + 1 FROM seq WHERE x < 294) INSERT OR IGNORE INTO votes (question_id, choice, voter_key, created_at) SELECT 13, CASE WHEN x <= 138 THEN 'A' ELSE 'B' END, 'seed-13-' || x, '2026-12-11T22:00:00.000Z' FROM seq;
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (37, 13, 'A', '밀리는 무제한이라 한 달에 2권만 읽어도 본전이고요, 가볍게 여러 권 넘겨보기 좋아요.', '한달살이', 29, '2026-12-11T22:35:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (38, 13, 'B', '신간 베스트셀러는 교보가 빨라요. 밀리는 신간이 눈에 띄게 늦습니다.', '칼퇴희망자', 36, '2026-12-11T23:30:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (39, 13, 'B', '교보는 크레딧이 쌓이고 아낀 책은 소장되니까 다시 읽을 책이 있으면 유리해요.', '눈물의영수증', 23, '2026-12-12T00:25:00.000Z');
INSERT OR IGNORE INTO final_reviews (id, question_id, choice, body, created_at, updated_at) VALUES (11, 13, 'B', '교보로 한 달 써 봤는데 신간 2권 보니 만족스러웠어요. 밀리는 가볍게 읽을 때 다시 고려하려고요.', '2026-12-12T02:00:00.000Z', '2026-12-12T02:00:00.000Z');

-- [14] subscription — 집 인터넷, IPTV 결합 vs 인터넷+OTT 2개?
INSERT OR IGNORE INTO questions (id, question, category, option_a_name, option_a_detail, option_b_name, option_b_detail, context, password_hash, password_salt, status, created_at, updated_at) VALUES (14, '집 인터넷, IPTV 결합 vs 인터넷+OTT 2개?', 'subscription', 'IPTV 결합', '월 4~5만원, 실시간 채널', '인터넷+OTT 2개', '월 4~6만원, 보고 싶은 것만', '부모님 거실 TV + 내 방 태블릿. 뉴스·예능 실시간을 자주 봐요.', 'seed-account-disabled', 'seed', 'active', '2026-12-11T12:00:00.000Z', '2026-12-11T12:00:00.000Z');
WITH RECURSIVE seq(x) AS (SELECT 1 UNION ALL SELECT x + 1 FROM seq WHERE x < 318) INSERT OR IGNORE INTO votes (question_id, choice, voter_key, created_at) SELECT 14, CASE WHEN x <= 148 THEN 'A' ELSE 'B' END, 'seed-14-' || x, '2026-12-11T12:00:00.000Z' FROM seq;
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (40, 14, 'A', '부모님은 실시간 뉴스·예능이 편하세요. IPTV가 아니면 리모컨 쓸 때마다 전화 옵니다.', '자취3년차', 34, '2026-12-11T12:35:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (41, 14, 'B', '보고 싶은 OTT 2개 고르면 월 4만원대. 광고 없고 중간에 끊는 것도 자유롭습니다.', '동네주민', 30, '2026-12-11T13:30:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (42, 14, 'A', '인터넷 결합 할인이 커서 실제 부담은 2만원대예요. 가족 전체를 생각하면 IPTV요.', '알뜰왕', 21, '2026-12-11T14:25:00.000Z');
INSERT OR IGNORE INTO final_reviews (id, question_id, choice, body, created_at, updated_at) VALUES (12, 14, 'B', '인터넷 + OTT 2개 조합으로 갔습니다. 부모님은 태블릿으로 뉴스 보시고요.', '2026-12-11T16:00:00.000Z', '2026-12-11T16:00:00.000Z');

-- [15] living — 월세 70만원 vs 전세 2억, 대출까지 계산하면?
INSERT OR IGNORE INTO questions (id, question, category, option_a_name, option_a_detail, option_b_name, option_b_detail, context, password_hash, password_salt, status, created_at, updated_at) VALUES (15, '월세 70만원 vs 전세 2억, 대출까지 계산하면?', 'living', '월세 유지', '보증금 1,000/70, 목돈 안 묶임', '전세 가기', '2억, 전세대출 이자 월 55만원', '서울 30대 1인 가구, 모아 둔 보증금 5천만원. 전세보증보험 가입 가능한 매물만 보고 있어요.', 'seed-account-disabled', 'seed', 'active', '2026-12-11T02:00:00.000Z', '2026-12-11T02:00:00.000Z');
WITH RECURSIVE seq(x) AS (SELECT 1 UNION ALL SELECT x + 1 FROM seq WHERE x < 400) INSERT OR IGNORE INTO votes (question_id, choice, voter_key, created_at) SELECT 15, CASE WHEN x <= 186 THEN 'A' ELSE 'B' END, 'seed-15-' || x, '2026-12-11T02:00:00.000Z' FROM seq;
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (43, 15, 'B', '대출 이자 포함 월 55만원이면 월세 70보다 15만원 싸요. 보증보험 조건 맞는 매물이면 전세가 낫습니다.', '서른셋', 57, '2026-12-11T02:35:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (44, 15, 'A', '전세사기 한 번 걸리면 2년이 아니라 3~4년이 날아가요. 월세 70만원이 보험료라고 생각합니다.', '집은편해야지', 62, '2026-12-11T03:30:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (45, 15, 'B', '보증보험은 임대인 동의가 아니라 조건 충족이면 가입돼요. 등기부·시세를 꼼꼼히 보면 괜찮습니다.', '첫차초보', 35, '2026-12-11T04:25:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (46, 15, 'A', '5천만원을 묶지 않고 투자·비상금으로 쥐고 있는 가치도 무시할 수 없어요.', '결정장애', 28, '2026-12-11T05:20:00.000Z');
INSERT OR IGNORE INTO final_reviews (id, question_id, choice, body, created_at, updated_at) VALUES (13, 15, 'B', '전세대출 + 보증보험 조건 맞는 집으로 갔습니다. 이자 월 51만원이라 월세보다 19만원 덜 나가요.', '2026-12-11T06:55:00.000Z', '2026-12-11T06:55:00.000Z');

-- [16] living — 첫 자취, 오피스텔 vs 빌라 원룸?
INSERT OR IGNORE INTO questions (id, question, category, option_a_name, option_a_detail, option_b_name, option_b_detail, context, password_hash, password_salt, status, created_at, updated_at) VALUES (16, '첫 자취, 오피스텔 vs 빌라 원룸?', 'living', '오피스텔', '보증금 1,000/75, 신축·경비', '빌라 원룸', '보증금 500/55, 넓지만 노후', '월 예산 65만원, 안전과 채광을 우선해요.', 'seed-account-disabled', 'seed', 'active', '2026-12-10T16:00:00.000Z', '2026-12-10T16:00:00.000Z');
WITH RECURSIVE seq(x) AS (SELECT 1 UNION ALL SELECT x + 1 FROM seq WHERE x < 320) INSERT OR IGNORE INTO votes (question_id, choice, voter_key, created_at) SELECT 16, CASE WHEN x <= 172 THEN 'A' ELSE 'B' END, 'seed-16-' || x, '2026-12-10T16:00:00.000Z' FROM seq;
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (47, 16, 'A', '여성 혼자 살면 경비실·CCTV·카드 출입이 있는 오피스텔이 안심돼요. 월 20만원 더 내는 이유가 있어요.', '고민많은곰', 44, '2026-12-10T16:35:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (48, 16, 'B', '빌라 원룸은 같은 돈이면 1~2평 더 넓고 창도 커요. 노후 관리만 확인하면 괜찮습니다.', '방구석전문가', 33, '2026-12-10T17:30:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (49, 16, 'A', '오피스텔은 관리비가 숨은 비용이에요. 실제 월 부담을 꼭 합쳐서 비교하세요.', '워킹맘', 26, '2026-12-10T18:25:00.000Z');
INSERT OR IGNORE INTO final_reviews (id, question_id, choice, body, created_at, updated_at) VALUES (14, 16, 'A', '오피스텔로 갔습니다. 야근하고 늦게 들어와도 출입이 편해서 월세 차이가 아깝지 않아요.', '2026-12-10T20:00:00.000Z', '2026-12-10T20:00:00.000Z');

-- [17] living — 자취 가구, 이케아 새것 vs 당근 중고?
INSERT OR IGNORE INTO questions (id, question, category, option_a_name, option_a_detail, option_b_name, option_b_detail, context, password_hash, password_salt, status, created_at, updated_at) VALUES (17, '자취 가구, 이케아 새것 vs 당근 중고?', 'living', '이케아 새것', '50만원, 배송·조립·AS', '당근 중고', '20만원, 직접 옮기기·상태 랜덤', '5평 원룸, 침대·책상·수납을 한 번에 맞춰야 해요.', 'seed-account-disabled', 'seed', 'active', '2026-12-10T06:00:00.000Z', '2026-12-10T06:00:00.000Z');
WITH RECURSIVE seq(x) AS (SELECT 1 UNION ALL SELECT x + 1 FROM seq WHERE x < 290) INSERT OR IGNORE INTO votes (question_id, choice, voter_key, created_at) SELECT 17, CASE WHEN x <= 119 THEN 'A' ELSE 'B' END, 'seed-17-' || x, '2026-12-10T06:00:00.000Z' FROM seq;
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (50, 17, 'B', '책상·수납장은 당근 중고가 반값이에요. 침대만 새로 사고 나머지는 중고로 채웠습니다.', '퇴근후취미', 41, '2026-12-10T06:35:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (51, 17, 'A', '이케아는 배송·조립·교환이 한 번에 돼요. 초보 자취생은 시간이 돈입니다.', '신혼3년차', 29, '2026-12-10T07:30:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (52, 17, 'B', '중고는 직접 옮기는 게 진짜 일이에요. 엘리베이터 있고 비 오는 날 아니면 괜찮습니다.', '월요병', 17, '2026-12-10T08:25:00.000Z');
INSERT OR IGNORE INTO final_reviews (id, question_id, choice, body, created_at, updated_at) VALUES (15, 17, 'B', '당근으로 책상·수납장 합쳐 16만원에 샀어요. 침대만 새걸로 했습니다.', '2026-12-10T10:00:00.000Z', '2026-12-10T10:00:00.000Z');

-- [18] living — 미니 세탁기 살까? 코인빨래방 갈까?
INSERT OR IGNORE INTO questions (id, question, category, option_a_name, option_a_detail, option_b_name, option_b_detail, context, password_hash, password_salt, status, created_at, updated_at) VALUES (18, '미니 세탁기 살까? 코인빨래방 갈까?', 'living', '미니 세탁기', '15~25만원, 욕실 설치', '코인빨래방', '회당 5,000~8,000원, 건조 포함', '원룸 욕실 1.2평, 주 2회 빨래. 수납 공간이 없어요.', 'seed-account-disabled', 'seed', 'active', '2026-12-09T20:00:00.000Z', '2026-12-09T20:00:00.000Z');
WITH RECURSIVE seq(x) AS (SELECT 1 UNION ALL SELECT x + 1 FROM seq WHERE x < 278) INSERT OR IGNORE INTO votes (question_id, choice, voter_key, created_at) SELECT 18, CASE WHEN x <= 142 THEN 'A' ELSE 'B' END, 'seed-18-' || x, '2026-12-09T20:00:00.000Z' FROM seq;
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (53, 18, 'A', '미니 세탁기는 속옷·수건을 조금씩 돌리기 좋아요. 다만 이불 빨래는 못 합니다.', '선물포장중', 30, '2026-12-09T20:35:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (54, 18, 'B', '코인빨래방은 빨래+건조를 한 번에 끝내요. 퇴근길에 들리면 집에서 빨래 널 일이 없어요.', '한달살이', 34, '2026-12-09T21:30:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (55, 18, 'A', '코인빨래방은 주말마다 줄 서요. 미니 세탁기 사고 나니 스트레스가 줄었습니다.', '칼퇴희망자', 22, '2026-12-09T22:25:00.000Z');
INSERT OR IGNORE INTO final_reviews (id, question_id, choice, body, created_at, updated_at) VALUES (16, 18, 'A', '미니 세탁기로 갔습니다. 이불은 한 달에 두 번 코인빨래방 가지만 평일은 편해요.', '2026-12-10T00:00:00.000Z', '2026-12-10T00:00:00.000Z');

-- [19] living — 자취방 계약, 남향 채광 vs 역세권?
INSERT OR IGNORE INTO questions (id, question, category, option_a_name, option_a_detail, option_b_name, option_b_detail, context, password_hash, password_salt, status, created_at, updated_at) VALUES (19, '자취방 계약, 남향 채광 vs 역세권?', 'living', '남향·채광', '환절기 건조·기분, 출근 15분', '역세권', '출근 5분, 채광은 아쉬움', '재택 주 2회, 아침에 약해요. 두 집 월세는 같아요.', 'seed-account-disabled', 'seed', 'active', '2026-12-09T10:00:00.000Z', '2026-12-09T10:00:00.000Z');
WITH RECURSIVE seq(x) AS (SELECT 1 UNION ALL SELECT x + 1 FROM seq WHERE x < 362) INSERT OR IGNORE INTO votes (question_id, choice, voter_key, created_at) SELECT 19, CASE WHEN x <= 194 THEN 'A' ELSE 'B' END, 'seed-19-' || x, '2026-12-09T10:00:00.000Z' FROM seq;
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (56, 19, 'A', '남향은 겨울만 아니라 습기·빨래까지 해결해요. 재택 근무면 채광이 우선입니다.', '대학원생', 39, '2026-12-09T10:35:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (57, 19, 'B', '출근 10분 차이는 퇴근 후 삶의 질을 바꿔요. 저녁에 집에 들어오면 채광은 별로 상관없어요.', '자취3년차', 35, '2026-12-09T11:30:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (58, 19, 'A', '남향 아니면 겨울에 방이 2~3도 낮아요. 난방비로도 차이가 납니다.', '동네주민', 23, '2026-12-09T12:25:00.000Z');
INSERT OR IGNORE INTO final_reviews (id, question_id, choice, body, created_at, updated_at) VALUES (17, 19, 'A', '남향으로 갔는데 주말에 방에 있는 시간이 훨씬 좋아졌어요. 지하철은 한 정거장 더 탑니다.', '2026-12-09T14:00:00.000Z', '2026-12-09T14:00:00.000Z');

-- [20] living — 독립 시기, 지금 월세 60 vs 1년 더 본가?
INSERT OR IGNORE INTO questions (id, question, category, option_a_name, option_a_detail, option_b_name, option_b_detail, context, password_hash, password_salt, status, created_at, updated_at) VALUES (20, '독립 시기, 지금 월세 60 vs 1년 더 본가?', 'living', '지금 독립', '월세 60+생활비, 자유와 내 공간', '1년 더 본가', '월 0원, 1년에 1,200만원 저축', '28살, 부모님과 사이는 괜찮지만 퇴근 후 갈 곳이 없어요.', 'seed-account-disabled', 'seed', 'active', '2026-12-09T00:00:00.000Z', '2026-12-09T00:00:00.000Z');
WITH RECURSIVE seq(x) AS (SELECT 1 UNION ALL SELECT x + 1 FROM seq WHERE x < 344) INSERT OR IGNORE INTO votes (question_id, choice, voter_key, created_at) SELECT 20, CASE WHEN x <= 201 THEN 'A' ELSE 'B' END, 'seed-20-' || x, '2026-12-09T00:00:00.000Z' FROM seq;
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (59, 20, 'A', '부모님과 사이가 나쁘지 않아도 28살에 내 공간이 생기면 생활 리듬이 달라져요. 지금이 적기입니다.', '결정장애', 47, '2026-12-09T00:35:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (60, 20, 'B', '1년 모으면 1,200만원이에요. 그 돈이 독립 후 2년을 버티게 해 줍니다.', '서른셋', 41, '2026-12-09T01:30:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (61, 20, 'A', '독립 비용은 생각보다 더 나와요. 그래도 부모님 눈치 보며 사는 스트레스도 무시할 수 없어요.', '집은편해야지', 25, '2026-12-09T02:25:00.000Z');
INSERT OR IGNORE INTO final_reviews (id, question_id, choice, body, created_at, updated_at) VALUES (18, 20, 'A', '지금 독립했습니다. 월 고정비가 늘었지만 퇴근 후 내 공간이 생긴 게 제일 큽니다.', '2026-12-09T04:00:00.000Z', '2026-12-09T04:00:00.000Z');

-- [21] living — 좁은 집, 스타일러 vs 건조기 하나만?
INSERT OR IGNORE INTO questions (id, question, category, option_a_name, option_a_detail, option_b_name, option_b_detail, context, password_hash, password_salt, status, created_at, updated_at) VALUES (21, '좁은 집, 스타일러 vs 건조기 하나만?', 'living', '스타일러', '냄새·주름 제거, 2~3벌 수납', '건조기', '빨래 말림+먼지 제거, 9kg', '투룸 12평, 빨래는 베란다에서 말리고 외투·셔츠를 매일 입어요.', 'seed-account-disabled', 'seed', 'active', '2026-12-08T14:00:00.000Z', '2026-12-08T14:00:00.000Z');
WITH RECURSIVE seq(x) AS (SELECT 1 UNION ALL SELECT x + 1 FROM seq WHERE x < 312) INSERT OR IGNORE INTO votes (question_id, choice, voter_key, created_at) SELECT 21, CASE WHEN x <= 122 THEN 'A' ELSE 'B' END, 'seed-21-' || x, '2026-12-08T14:00:00.000Z' FROM seq;
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (62, 21, 'B', '건조기는 빨래 양이 많은 집에서만 위력적이에요. 투룸이면 한 번에 3~4일 치가 말라요.', '가성비탐험가', 38, '2026-12-08T14:35:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (63, 21, 'A', '스타일러는 매일 입는 셔츠·외투 냄새를 잡아줘요. 다만 이불은 못 빨아요.', '고민많은곰', 29, '2026-12-08T15:30:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (64, 21, 'B', '겨울철 베란다 건조 스트레스 생각하면 건조기가 먼저입니다. 스타일러는 2순위예요.', '방구석전문가', 33, '2026-12-08T16:25:00.000Z');
INSERT OR IGNORE INTO final_reviews (id, question_id, choice, body, created_at, updated_at) VALUES (19, 21, 'B', '건조기로 갔습니다. 수건과 이불이 뽀송해지니까 스타일러 없이도 버티게 되네요.', '2026-12-08T18:00:00.000Z', '2026-12-08T18:00:00.000Z');

-- [22] gift — 이직 제안, 연봉 20% vs 워라밸 유지?
INSERT OR IGNORE INTO questions (id, question, category, option_a_name, option_a_detail, option_b_name, option_b_detail, context, password_hash, password_salt, status, created_at, updated_at) VALUES (22, '이직 제안, 연봉 20% vs 워라밸 유지?', 'gift', '연봉 20% 이직', '8,500만원, 야근 잦은 곳', '현 직장 유지', '7,000만원, 칼퇴·재택 주 2회', '33살, 결혼 준비 중. 지금은 6시 반 퇴근, 이직처는 9시 퇴근이 흔해요.', 'seed-account-disabled', 'seed', 'active', '2026-12-08T04:00:00.000Z', '2026-12-08T04:00:00.000Z');
WITH RECURSIVE seq(x) AS (SELECT 1 UNION ALL SELECT x + 1 FROM seq WHERE x < 361) INSERT OR IGNORE INTO votes (question_id, choice, voter_key, created_at) SELECT 22, CASE WHEN x <= 158 THEN 'A' ELSE 'B' END, 'seed-22-' || x, '2026-12-08T04:00:00.000Z' FROM seq;
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (65, 22, 'B', '결혼 준비 중이면 저녁 시간이 곧 관계 유지 비용이에요. 1,500만원 차이로 그걸 살 수는 없습니다.', '냉장고정리왕', 52, '2026-12-08T04:35:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (66, 22, 'A', '33살이면 연봉 20% 차이가 다음 이직 때도 기준이 돼요. 2~3년만 버티는 선택도 있어요.', '퇴근후취미', 44, '2026-12-08T05:30:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (67, 22, 'B', '9시 퇴근이 흔한 회사는 생각보다 오래 못 다닙니다. 입사 6개월 만에 다시 나오는 사람도 많아요.', '신혼3년차', 31, '2026-12-08T06:25:00.000Z');
INSERT OR IGNORE INTO final_reviews (id, question_id, choice, body, created_at, updated_at) VALUES (20, 22, 'B', '현 직장에 남았습니다. 대신 6개월 뒤 더 좋은 조건으로 면접을 봐서 연봉을 올렸어요.', '2026-12-08T08:00:00.000Z', '2026-12-08T08:00:00.000Z');

-- [23] gift — 부모님 환갑 선물, 현금 100만원 vs 건강검진+식사?
INSERT OR IGNORE INTO questions (id, question, category, option_a_name, option_a_detail, option_b_name, option_b_detail, context, password_hash, password_salt, status, created_at, updated_at) VALUES (23, '부모님 환갑 선물, 현금 100만원 vs 건강검진+식사?', 'gift', '현금 100만원', '원하는 것 직접 사시게', '건강검진+가족 식사', '80만원, 오래 기억날 경험', '부모님이 물건은 다 있다고 하시고, 항상 검진을 미루세요.', 'seed-account-disabled', 'seed', 'active', '2026-12-07T18:00:00.000Z', '2026-12-07T18:00:00.000Z');
WITH RECURSIVE seq(x) AS (SELECT 1 UNION ALL SELECT x + 1 FROM seq WHERE x < 354) INSERT OR IGNORE INTO votes (question_id, choice, voter_key, created_at) SELECT 23, CASE WHEN x <= 166 THEN 'A' ELSE 'B' END, 'seed-23-' || x, '2026-12-07T18:00:00.000Z' FROM seq;
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (68, 23, 'B', '부모님이 검진을 계속 미루세요. 예약까지 해 드리고 같이 밥 먹으면 몇 년은 기억하실 겁니다.', '눈물의영수증', 49, '2026-12-07T18:35:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (69, 23, 'A', '현금이 최고예요. 부모님 세대는 받는 게 더 좋아하시고요, 필요한 걸 직접 사십니다.', '선물포장중', 35, '2026-12-07T19:30:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (70, 23, 'B', '용돈 50만원에 검진 예약까지 해 드렸더니 그게 제일 고마웠다고 하셨어요.', '한달살이', 27, '2026-12-07T20:25:00.000Z');
INSERT OR IGNORE INTO final_reviews (id, question_id, choice, body, created_at, updated_at) VALUES (21, 23, 'B', '건강검진 예약 + 가족 외식으로 했어요. 검진에서 혈압 약을 새로 받으셔서 결과적으로 잘한 선택이었습니다.', '2026-12-07T22:00:00.000Z', '2026-12-07T22:00:00.000Z');

-- [24] gift — 친구 결혼 축의금, 10만원 vs 15만원?
INSERT OR IGNORE INTO questions (id, question, category, option_a_name, option_a_detail, option_b_name, option_b_detail, context, password_hash, password_salt, status, created_at, updated_at) VALUES (24, '친구 결혼 축의금, 10만원 vs 15만원?', 'gift', '10만원', '보통 관계, 식대 8만원대', '15만원', '가까운 친구, 오랜 기간', '대학 동기 8명 중 절반이 15만원 한다고 해서 고민돼요.', 'seed-account-disabled', 'seed', 'active', '2026-12-07T08:00:00.000Z', '2026-12-07T08:00:00.000Z');
WITH RECURSIVE seq(x) AS (SELECT 1 UNION ALL SELECT x + 1 FROM seq WHERE x < 268) INSERT OR IGNORE INTO votes (question_id, choice, voter_key, created_at) SELECT 24, CASE WHEN x <= 112 THEN 'A' ELSE 'B' END, 'seed-24-' || x, '2026-12-07T08:00:00.000Z' FROM seq;
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (71, 24, 'B', '요즘 식대 8~10만원에 답례품까지 하면 10만원은 남기 어려워요. 가까운 친구면 15만원이 마음 편합니다.', '알뜰왕', 36, '2026-12-07T08:35:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (72, 24, 'A', '축의금은 통일하는 게 서로 편해요. 친구들 사이에 기준 정해 두면 나중에 덜 신경 쓰입니다.', '대학원생', 28, '2026-12-07T09:30:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (73, 24, 'B', '15만원 내고 나면 나중에 내 결혼 때 똑같이 받을 가능성이 커요. 오히려 서로 부담이 줄어요.', '자취3년차', 19, '2026-12-07T10:25:00.000Z');
INSERT OR IGNORE INTO final_reviews (id, question_id, choice, body, created_at, updated_at) VALUES (22, 24, 'B', '15만원 했습니다. 식대가 9만원이었다고 해서 10만원은 좀 민망하더라고요.', '2026-12-07T12:00:00.000Z', '2026-12-07T12:00:00.000Z');

-- [25] gift — 사회초년생 첫차, 신차 할부 vs 3년 된 중고차?
INSERT OR IGNORE INTO questions (id, question, category, option_a_name, option_a_detail, option_b_name, option_b_detail, context, password_hash, password_salt, status, created_at, updated_at) VALUES (25, '사회초년생 첫차, 신차 할부 vs 3년 된 중고차?', 'gift', '신차 할부', '2,800만원, 5년 월 45만원', '중고차 현금', '1,500만원, 보증·수리 변수', '월 실수령 280만원, 주 5일 왕복 30km. 차에 대해 잘 몰라요.', 'seed-account-disabled', 'seed', 'active', '2026-12-06T22:00:00.000Z', '2026-12-06T22:00:00.000Z');
WITH RECURSIVE seq(x) AS (SELECT 1 UNION ALL SELECT x + 1 FROM seq WHERE x < 308) INSERT OR IGNORE INTO votes (question_id, choice, voter_key, created_at) SELECT 25, CASE WHEN x <= 131 THEN 'A' ELSE 'B' END, 'seed-25-' || x, '2026-12-06T22:00:00.000Z' FROM seq;
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (74, 25, 'B', '차를 잘 모르면 3년 된 중고차가 답이에요. 감가가 가장 큰 구간을 이미 지나서 사고도 1,500만원대예요.', '첫차초보', 45, '2026-12-06T22:35:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (75, 25, 'A', '중고차는 보증 만료 후 수리비가 변수예요. 신차 5년 할부로 월 45만원 계산해 두니 오히려 예측 가능했어요.', '결정장애', 33, '2026-12-06T23:30:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (76, 25, 'B', '첫차는 긁히기 마련인데 신차면 마음이 아파요. 중고차로 2~3년 익숙해지는 게 낫습니다.', '서른셋', 31, '2026-12-07T00:25:00.000Z');
INSERT OR IGNORE INTO final_reviews (id, question_id, choice, body, created_at, updated_at) VALUES (23, 25, 'B', '3년 된 중고차 현금으로 샀습니다. 1년 동안 정비비 80만원 들었지만 할부 없이 굴리고 있어요.', '2026-12-07T02:00:00.000Z', '2026-12-07T02:00:00.000Z');

-- [26] gift — 연인 100일 선물, 커플링 vs 2박 여행?
INSERT OR IGNORE INTO questions (id, question, category, option_a_name, option_a_detail, option_b_name, option_b_detail, context, password_hash, password_salt, status, created_at, updated_at) VALUES (26, '연인 100일 선물, 커플링 vs 2박 여행?', 'gift', '커플링', '50만원, 매일 착용', '2박 여행', '70만원, 추억+휴식', '교제 3개월, 둘 다 액세서리를 잘 안 해요. 여름휴가를 못 갔어요.', 'seed-account-disabled', 'seed', 'active', '2026-12-06T12:00:00.000Z', '2026-12-06T12:00:00.000Z');
WITH RECURSIVE seq(x) AS (SELECT 1 UNION ALL SELECT x + 1 FROM seq WHERE x < 322) INSERT OR IGNORE INTO votes (question_id, choice, voter_key, created_at) SELECT 26, CASE WHEN x <= 143 THEN 'A' ELSE 'B' END, 'seed-26-' || x, '2026-12-06T12:00:00.000Z' FROM seq;
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (77, 26, 'B', '액세서리를 안 하는 두 사람이면 반지를 사도 서랍행이에요. 2박 여행이 훨씬 오래 기억에 남습니다.', '워킹맘', 42, '2026-12-06T12:35:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (78, 26, 'A', '여행은 사진으로 끝나지만 반지는 매일 보여요. 둘 다 좋아할 자신 있으면 커플링도 괜찮아요.', '가성비탐험가', 29, '2026-12-06T13:30:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (79, 26, 'B', '100일은 가벼운 여행으로, 1주년에 커플링을 사는 순서도 좋아요.', '고민많은곰', 24, '2026-12-06T14:25:00.000Z');
INSERT OR IGNORE INTO final_reviews (id, question_id, choice, body, created_at, updated_at) VALUES (24, 26, 'B', '강원도 2박으로 다녀왔습니다. 둘 다 반지를 안 해서 정말 잘한 선택이었어요.', '2026-12-06T16:00:00.000Z', '2026-12-06T16:00:00.000Z');

-- [27] gift — 집들이 선물, 세제·휴지 실용세트 vs 디퓨저·식물?
INSERT OR IGNORE INTO questions (id, question, category, option_a_name, option_a_detail, option_b_name, option_b_detail, context, password_hash, password_salt, status, created_at, updated_at) VALUES (27, '집들이 선물, 세제·휴지 실용세트 vs 디퓨저·식물?', 'gift', '실용세트', '3~5만원, 바로 쓰는 소모품', '인테리어 선물', '3~5만원, 집 분위기 담당', '신혼집 방문, 집들이 선물을 받아본 적이 없어서요.', 'seed-account-disabled', 'seed', 'active', '2026-12-06T02:00:00.000Z', '2026-12-06T02:00:00.000Z');
WITH RECURSIVE seq(x) AS (SELECT 1 UNION ALL SELECT x + 1 FROM seq WHERE x < 295) INSERT OR IGNORE INTO votes (question_id, choice, voter_key, created_at) SELECT 27, CASE WHEN x <= 154 THEN 'A' ELSE 'B' END, 'seed-27-' || x, '2026-12-06T02:00:00.000Z' FROM seq;
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (80, 27, 'A', '세제·휴지는 무조건 쓰게 돼요. 디퓨저는 향 호불호가 있어서 고르는 사람이 더 조심스럽습니다.', '월요병', 37, '2026-12-06T02:35:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (81, 27, 'B', '집들이 선물은 집 분위기를 보는 재미예요. 식물이나 작은 조명은 사진도 남고요.', '냉장고정리왕', 28, '2026-12-06T03:30:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (82, 27, 'A', '3~5만원 예산이면 실용세트가 볼륨도 있어 보여요. 받는 사람도 부담이 덜합니다.', '퇴근후취미', 21, '2026-12-06T04:25:00.000Z');
INSERT OR IGNORE INTO final_reviews (id, question_id, choice, body, created_at, updated_at) VALUES (25, 27, 'A', '실용세트에 작은 화분 하나 더해서 갔어요. 둘 다 좋아하시더라고요.', '2026-12-06T06:00:00.000Z', '2026-12-06T06:00:00.000Z');

-- [28] gift — 명절 부모님 용돈, 30만원 vs 50만원?
INSERT OR IGNORE INTO questions (id, question, category, option_a_name, option_a_detail, option_b_name, option_b_detail, context, password_hash, password_salt, status, created_at, updated_at) VALUES (28, '명절 부모님 용돈, 30만원 vs 50만원?', 'gift', '30만원', '형제 3명 각자, 부담 적게', '50만원', '물가 반영, 내 부담 커짐', '작년에 30만원 드렸는데 형이 50만원을 제안했어요. 내 월급은 그대로예요.', 'seed-account-disabled', 'seed', 'active', '2026-12-05T16:00:00.000Z', '2026-12-05T16:00:00.000Z');
WITH RECURSIVE seq(x) AS (SELECT 1 UNION ALL SELECT x + 1 FROM seq WHERE x < 283) INSERT OR IGNORE INTO votes (question_id, choice, voter_key, created_at) SELECT 28, CASE WHEN x <= 135 THEN 'A' ELSE 'B' END, 'seed-28-' || x, '2026-12-05T16:00:00.000Z' FROM seq;
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (83, 28, 'B', '물가 오른 걸 생각하면 5만원 더 드리는 게 마음 편해요. 부모님께는 30만원도 적지 않지만요.', '칼퇴희망자', 31, '2026-12-05T16:35:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (84, 28, 'A', '형제끼리 합의 없이 50만원 하면 나머지가 부담돼요. 기준을 맞추는 게 먼저입니다.', '눈물의영수증', 39, '2026-12-05T17:30:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (85, 28, 'B', '내 형편이 어려우면 30만원에 식사 준비를 더하면 돼요. 돈만이 답은 아니에요.', '선물포장중', 24, '2026-12-05T18:25:00.000Z');
INSERT OR IGNORE INTO final_reviews (id, question_id, choice, body, created_at, updated_at) VALUES (26, 28, 'A', '형과 얘기해서 셋 다 30만원에 각자 음식 하나씩 맡았습니다. 부모님이 훨씬 편해하셨어요.', '2026-12-05T20:00:00.000Z', '2026-12-05T20:00:00.000Z');
