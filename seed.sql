-- ⚖️ 픽! 결정소 초기 씨앗 데이터 (질문 58개 · 투표 · 이유 댓글 · 최종 후기)
-- 2026-12-17 한국 커뮤니티 논의(로봇청소기 구독/가성비, 건조기·식세기, 알뜰폰,
--   전월세·오피스텔, 이직 연봉/워라밸, 선물 고민 + 연인·친구·가족 관계 논란 30개)
--   를 바탕으로 새로 작성한 예시입니다.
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

-- [29] relations — 연인 앞에서 이성 친구 깻잎 떼주기, 어디까지 괜찮을까?
INSERT OR IGNORE INTO questions (id, question, category, option_a_name, option_a_detail, option_b_name, option_b_detail, context, password_hash, password_salt, status, created_at, updated_at) VALUES (29, '연인 앞에서 이성 친구 깻잎 떼주기, 어디까지 괜찮을까?', 'relations', '떼줄 수 있다', '단순한 매너, 별 의미 없음', '안 된다', '연인 앞에선 선을 지켜야', '여자친구와 8년 지기 여사친이 같은 자리에 있어요. 여사친이 깻잎을 못 떼고 있어요.', 'seed-account-disabled', 'seed', 'active', '2026-12-17T04:00:00.000Z', '2026-12-17T04:00:00.000Z');
WITH RECURSIVE seq(x) AS (SELECT 1 UNION ALL SELECT x + 1 FROM seq WHERE x < 360) INSERT OR IGNORE INTO votes (question_id, choice, voter_key, created_at) SELECT 29, CASE WHEN x <= 178 THEN 'A' ELSE 'B' END, 'seed-29-' || x, '2026-12-17T04:00:00.000Z' FROM seq;
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (86, 29, 'A', '깻잎 떼주는 게 뭐라고요. 연인이 원치 않으면 그 자리에서만 안 하면 되죠.', '썸타는중', 45, '2026-12-17T04:35:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (87, 29, 'B', '남자끼리는 절대 안 해 주잖아요. 여사친이면 선 넘는 거죠.', '30대직장인', 58, '2026-12-17T05:30:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (88, 29, 'B', '여사친이 일부러 부탁하는 거면 연인 기분은 생각 안 하는 겁니다.', '친정딸', 31, '2026-12-17T06:25:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (89, 29, 'A', '셋이서 밥 먹는 자리에서 그 정도는 그냥 지나갈 수 있는 매너 아닌가요.', '장녀의삶', 14, '2026-12-17T07:20:00.000Z');
INSERT OR IGNORE INTO final_reviews (id, question_id, choice, body, created_at, updated_at) VALUES (27, 29, 'B', '떼주지 않았어요. 그날 밤 여자친구가 서운했던 감정을 털어놨고, 오히려 사이가 더 가까워졌습니다.', '2026-12-17T08:55:00.000Z', '2026-12-17T08:55:00.000Z');

-- [30] relations — 데이트 비용, 5:5 더치페이 vs 번갈아 내기?
INSERT OR IGNORE INTO questions (id, question, category, option_a_name, option_a_detail, option_b_name, option_b_detail, context, password_hash, password_salt, status, created_at, updated_at) VALUES (30, '데이트 비용, 5:5 더치페이 vs 번갈아 내기?', 'relations', '5:5 정산', '매번 반반, 깔끔하고 공평', '번갈아 내기', '밥은 내가, 커피는 너가', '둘 다 사회초년생, 월급 280만원대. 데이트는 주 2회, 한 번에 6~8만원 써요.', 'seed-account-disabled', 'seed', 'active', '2026-12-17T03:50:00.000Z', '2026-12-17T03:50:00.000Z');
WITH RECURSIVE seq(x) AS (SELECT 1 UNION ALL SELECT x + 1 FROM seq WHERE x < 310) INSERT OR IGNORE INTO votes (question_id, choice, voter_key, created_at) SELECT 30, CASE WHEN x <= 142 THEN 'A' ELSE 'B' END, 'seed-30-' || x, '2026-12-17T03:50:00.000Z' FROM seq;
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (90, 30, 'A', '돈 얘기로 은근히 기분 상하는 게 싫어서 더치페이요. 계산 끝나면 서로 편해요.', '오래된친구', 34, '2026-12-17T04:25:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (91, 30, 'B', '매번 반반 계산하는 건 너무 짜쳐요. 밥 사고 커피 사고가 더 자연스럽습니다.', '맏며느리', 51, '2026-12-17T05:20:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (92, 30, 'B', '데이트 통장에 월 20만원씩 넣어 쓰는데 이게 제일 깔끔했어요.', '연애초보', 27, '2026-12-17T06:15:00.000Z');
INSERT OR IGNORE INTO final_reviews (id, question_id, choice, body, created_at, updated_at) VALUES (28, 30, 'B', '데이트 통장으로 바꿨습니다. 큰 지출은 통장, 커피 같은 건 번갈아 사니 둘 다 만족해요.', '2026-12-17T07:50:00.000Z', '2026-12-17T07:50:00.000Z');

-- [31] relations — 연인 폰 비밀번호, 서로 알고 있어야 할까?
INSERT OR IGNORE INTO questions (id, question, category, option_a_name, option_a_detail, option_b_name, option_b_detail, context, password_hash, password_salt, status, created_at, updated_at) VALUES (31, '연인 폰 비밀번호, 서로 알고 있어야 할까?', 'relations', '서로 공유한다', '거짓말 없는 관계의 기본', '사생활은 각자', '폰은 개인 공간', '교제 1년 차. 연인이 제 폰을 볼 때마다 ''왜 열어 보냐''고 하면 싸움이 나요.', 'seed-account-disabled', 'seed', 'active', '2026-12-17T03:40:00.000Z', '2026-12-17T03:40:00.000Z');
WITH RECURSIVE seq(x) AS (SELECT 1 UNION ALL SELECT x + 1 FROM seq WHERE x < 310) INSERT OR IGNORE INTO votes (question_id, choice, voter_key, created_at) SELECT 31, CASE WHEN x <= 120 THEN 'A' ELSE 'B' END, 'seed-31-' || x, '2026-12-17T03:40:00.000Z' FROM seq;
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (93, 31, 'A', '비밀번호를 숨기는 순간부터 괜히 의심하게 돼요. 공유하면 오히려 안 보게 되던데요.', '결혼준비생', 38, '2026-12-17T04:15:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (94, 31, 'B', '폰을 뒤지는 건 신뢰가 아니라 불신이에요. 보여줄 이유는 있지만 강제는 아니죠.', '신혼3년차', 49, '2026-12-17T05:10:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (95, 31, 'B', '서로 안 들여다보기로 약속했어요. 그게 제일 편했습니다.', '둘째서러움', 22, '2026-12-17T06:05:00.000Z');
INSERT OR IGNORE INTO final_reviews (id, question_id, choice, body, created_at, updated_at) VALUES (29, 31, 'B', '각자 비밀번호를 두기로 했어요. 대신 약속이나 일정은 투명하게 공유해서 지금은 오히려 더 편합니다.', '2026-12-17T07:40:00.000Z', '2026-12-17T07:40:00.000Z');

-- [32] relations — 연인이 이성 친구와 단둘이 밥 먹기, 괜찮을까?
INSERT OR IGNORE INTO questions (id, question, category, option_a_name, option_a_detail, option_b_name, option_b_detail, context, password_hash, password_salt, status, created_at, updated_at) VALUES (32, '연인이 이성 친구와 단둘이 밥 먹기, 괜찮을까?', 'relations', '괜찮다', '오래된 친구와 식사쯤은', '안 된다', '단둘이면 어디까지가 선이야?', '연인이 10년 지기 이성 친구와 가끔 단둘이 저녁을 먹고 와요.', 'seed-account-disabled', 'seed', 'active', '2026-12-17T03:30:00.000Z', '2026-12-17T03:30:00.000Z');
WITH RECURSIVE seq(x) AS (SELECT 1 UNION ALL SELECT x + 1 FROM seq WHERE x < 310) INSERT OR IGNORE INTO votes (question_id, choice, voter_key, created_at) SELECT 32, CASE WHEN x <= 109 THEN 'A' ELSE 'B' END, 'seed-32-' || x, '2026-12-17T03:30:00.000Z' FROM seq;
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (96, 32, 'B', '연인 있는 거 아는데 굳이 단둘을 만날 이유가 있나요? 저는 못 허락하겠어요.', '막내며느리', 56, '2026-12-17T04:05:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (97, 32, 'A', '서로 연인이 있는데도 친구로 지낸다면 믿어줄 만한 거죠. 연락 내용만 투명하면요.', '결혼2년차', 33, '2026-12-17T05:00:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (98, 32, 'A', '제가 10년 지기인데 연인 때문에 연락 끊으면 그게 더 이상하죠.', '세살차이', 24, '2026-12-17T05:55:00.000Z');
INSERT OR IGNORE INTO final_reviews (id, question_id, choice, body, created_at, updated_at) VALUES (30, 32, 'B', '미리 말하고 하는 게 낫다고 했는데도 스스로 바꾸지 않더라고요. 크게 싸운 뒤 지금은 단둘은 안 만납니다.', '2026-12-17T07:30:00.000Z', '2026-12-17T07:30:00.000Z');

-- [33] relations — 연인 부모님 생신, 얼마나 챙겨야 할까?
INSERT OR IGNORE INTO questions (id, question, category, option_a_name, option_a_detail, option_b_name, option_b_detail, context, password_hash, password_salt, status, created_at, updated_at) VALUES (33, '연인 부모님 생신, 얼마나 챙겨야 할까?', 'relations', '선물·식사까지', '연인 부모님이면 정성껏', '인사 정도만', '결혼 전엔 부담스러워', '교제 8개월. 연인이 부모님 생신 자리에 같이 가자고 해요. 첫 만남이에요.', 'seed-account-disabled', 'seed', 'active', '2026-12-17T03:20:00.000Z', '2026-12-17T03:20:00.000Z');
WITH RECURSIVE seq(x) AS (SELECT 1 UNION ALL SELECT x + 1 FROM seq WHERE x < 290) INSERT OR IGNORE INTO votes (question_id, choice, voter_key, created_at) SELECT 33, CASE WHEN x <= 156 THEN 'A' ELSE 'B' END, 'seed-33-' || x, '2026-12-17T03:20:00.000Z' FROM seq;
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (99, 33, 'A', '첫인사면 5만원 내외 작은 선물이 적당해요. 빈손은 아니죠.', '집들이준비', 30, '2026-12-17T03:55:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (100, 33, 'B', '결혼 전에 너무 챙기면 다음부터 부담이 커져요. 인사만 잘하는 걸로 충분합니다.', '명절공포증', 41, '2026-12-17T04:50:00.000Z');
INSERT OR IGNORE INTO final_reviews (id, question_id, choice, body, created_at, updated_at) VALUES (31, 33, 'A', '5만원대 선물로 갔습니다. 너무 부담스럽지 않게 받으셨어요.', '2026-12-17T06:25:00.000Z', '2026-12-17T06:25:00.000Z');

-- [34] relations — 결혼 전 동거, 해보고 결혼할까?
INSERT OR IGNORE INTO questions (id, question, category, option_a_name, option_a_detail, option_b_name, option_b_detail, context, password_hash, password_salt, status, created_at, updated_at) VALUES (34, '결혼 전 동거, 해보고 결혼할까?', 'relations', '동거 먼저', '생활 맞는지 미리 확인', '결혼 후에', '어른들 눈치·책임감 우려', '30대 초반, 교제 2년. 양가 부모님은 엄격한 편이에요.', 'seed-account-disabled', 'seed', 'active', '2026-12-17T03:10:00.000Z', '2026-12-17T03:10:00.000Z');
WITH RECURSIVE seq(x) AS (SELECT 1 UNION ALL SELECT x + 1 FROM seq WHERE x < 312) INSERT OR IGNORE INTO votes (question_id, choice, voter_key, created_at) SELECT 34, CASE WHEN x <= 198 THEN 'A' ELSE 'B' END, 'seed-34-' || x, '2026-12-17T03:10:00.000Z' FROM seq;
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (101, 34, 'A', '동거하면 서로의 생활 패턴을 다 알 수 있어요. 결혼하고 후회하는 것보다 낫습니다.', '장녀의삶', 44, '2026-12-17T03:45:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (102, 34, 'B', '동거하고 결혼까지 간 비율이 낮다는 얘기도 있어요. 부모님 설득도 만만치 않고요.', '썸타는중', 30, '2026-12-17T04:40:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (103, 34, 'B', '양가 부모님이 엄격하시면 결혼할 때까지는 각자 사는 게 편합니다.', '30대직장인', 23, '2026-12-17T05:35:00.000Z');

-- [35] relations — 연인 위치·일정 실시간 공유, 어디까지 할까?
INSERT OR IGNORE INTO questions (id, question, category, option_a_name, option_a_detail, option_b_name, option_b_detail, context, password_hash, password_salt, status, created_at, updated_at) VALUES (35, '연인 위치·일정 실시간 공유, 어디까지 할까?', 'relations', '실시간 공유', '안심되고 서로 편함', '필요할 때만', '감시 받는 느낌이 싫음', '연인이 위치 공유를 하자고 해요. 저도 똑같이 켜야 하고, 끄면 왜 껐냐고 물어봐요.', 'seed-account-disabled', 'seed', 'active', '2026-12-17T03:00:00.000Z', '2026-12-17T03:00:00.000Z');
WITH RECURSIVE seq(x) AS (SELECT 1 UNION ALL SELECT x + 1 FROM seq WHERE x < 290) INSERT OR IGNORE INTO votes (question_id, choice, voter_key, created_at) SELECT 35, CASE WHEN x <= 88 THEN 'A' ELSE 'B' END, 'seed-35-' || x, '2026-12-17T03:00:00.000Z' FROM seq;
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (104, 35, 'B', '위치 공유 자체는 좋은데 ''끄면 왜 껐냐''고 하는 순간 감시가 되죠.', '친구많은편', 47, '2026-12-17T03:35:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (105, 35, 'A', '위험한 일 있을 때 바로 알 수 있고 약속 시간에도 편해요. 서로 켜는 거면 괜찮아요.', '오래된친구', 35, '2026-12-17T04:30:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (106, 35, 'B', '신뢰의 문제인 것 같아요. 필요할 때만 켜는 걸로 합의했어요.', '맏며느리', 18, '2026-12-17T05:25:00.000Z');
INSERT OR IGNORE INTO final_reviews (id, question_id, choice, body, created_at, updated_at) VALUES (32, 35, 'B', '''필요할 때만 공유''로 정리했어요. 약속 시간이나 여행 갈 때만 켜고 평소에는 꺼 둡니다.', '2026-12-17T07:00:00.000Z', '2026-12-17T07:00:00.000Z');

-- [36] relations — 연인과 여행 경비, 반반 vs 수입 비례?
INSERT OR IGNORE INTO questions (id, question, category, option_a_name, option_a_detail, option_b_name, option_b_detail, context, password_hash, password_salt, status, created_at, updated_at) VALUES (36, '연인과 여행 경비, 반반 vs 수입 비례?', 'relations', '수입 비례', '많이 버는 쪽이 더 부담', '무조건 반반', '같이 즐기는 건 공평하게', '저는 월 400만원, 연인은 월 220만원. 해외여행 300만원 예상이에요.', 'seed-account-disabled', 'seed', 'active', '2026-12-17T02:50:00.000Z', '2026-12-17T02:50:00.000Z');
WITH RECURSIVE seq(x) AS (SELECT 1 UNION ALL SELECT x + 1 FROM seq WHERE x < 300) INSERT OR IGNORE INTO votes (question_id, choice, voter_key, created_at) SELECT 36, CASE WHEN x <= 171 THEN 'A' ELSE 'B' END, 'seed-36-' || x, '2026-12-17T02:50:00.000Z' FROM seq;
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (107, 36, 'A', '수입 차이가 두 배 가까이 나면 반반은 오히려 상대가 부담이죠. 비율로 내야 여행을 즐깁니다.', '시댁가는날', 43, '2026-12-17T03:25:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (108, 36, 'B', '처음부터 수입으로 나누면 다음에도 계속 그 기준이 돼요. 반반이 관계에 편해요.', '결혼준비생', 28, '2026-12-17T04:20:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (109, 36, 'A', '저는 많이 내고 상대는 현금·성의로 채우면 좋겠습니다.', '신혼3년차', 22, '2026-12-17T05:15:00.000Z');
INSERT OR IGNORE INTO final_reviews (id, question_id, choice, body, created_at, updated_at) VALUES (33, 36, 'A', '수입 비율대로 6:4로 냈어요. 둘 다 무리 없이 다녀왔고, 다음 여행도 같은 방식이 좋겠다고 했습니다.', '2026-12-17T06:50:00.000Z', '2026-12-17T06:50:00.000Z');

-- [37] relations — 다른 이성과의 연락, 어디까지 괜찮을까?
INSERT OR IGNORE INTO questions (id, question, category, option_a_name, option_a_detail, option_b_name, option_b_detail, context, password_hash, password_salt, status, created_at, updated_at) VALUES (37, '다른 이성과의 연락, 어디까지 괜찮을까?', 'relations', '업무·안부는 OK', '친구·동료끼리 연락 가능', '비밀 연락은 아웃', '숨기는 순간 선 넘음', '연인 폰에서 옛 직장 동료(이성)와 매일 밤 연락한 걸 봤어요. 내용은 일 얘기 위주였어요.', 'seed-account-disabled', 'seed', 'active', '2026-12-17T02:40:00.000Z', '2026-12-17T02:40:00.000Z');
WITH RECURSIVE seq(x) AS (SELECT 1 UNION ALL SELECT x + 1 FROM seq WHERE x < 310) INSERT OR IGNORE INTO votes (question_id, choice, voter_key, created_at) SELECT 37, CASE WHEN x <= 124 THEN 'A' ELSE 'B' END, 'seed-37-' || x, '2026-12-17T02:40:00.000Z' FROM seq;
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (110, 37, 'B', '매일 밤이면 업무라고 보면 안 되죠. 말하면 될 일을 왜 숨겼는지가 문제예요.', '월급루팡', 52, '2026-12-17T03:15:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (111, 37, 'A', '업무 얘기라면 따질 일은 아니라고 봐요. 다만 매일 밤은 조금 신경 쓰입니다.', '막내며느리', 30, '2026-12-17T04:10:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (112, 37, 'B', '제가 아무리 쿨해도 매일 밤 이성과 연락은 못 참겠습니다.', '결혼2년차', 26, '2026-12-17T05:05:00.000Z');
INSERT OR IGNORE INTO final_reviews (id, question_id, choice, body, created_at, updated_at) VALUES (34, 37, 'B', '솔직하게 물어봤더니 미안하다고 하면서 연락을 줄였어요.', '2026-12-17T06:40:00.000Z', '2026-12-17T06:40:00.000Z');

-- [38] relations — 헤어진 전 연인과 친구로 지내기, 가능할까?
INSERT OR IGNORE INTO questions (id, question, category, option_a_name, option_a_detail, option_b_name, option_b_detail, context, password_hash, password_salt, status, created_at, updated_at) VALUES (38, '헤어진 전 연인과 친구로 지내기, 가능할까?', 'relations', '가능하다', '성숙한 관계라면', '어렵다', '미련 남기 쉬움', '3년 사귀고 최근에 헤어졌는데, 서로 연락은 끊지 말자고 했어요.', 'seed-account-disabled', 'seed', 'active', '2026-12-17T02:30:00.000Z', '2026-12-17T02:30:00.000Z');
WITH RECURSIVE seq(x) AS (SELECT 1 UNION ALL SELECT x + 1 FROM seq WHERE x < 290) INSERT OR IGNORE INTO votes (question_id, choice, voter_key, created_at) SELECT 38, CASE WHEN x <= 96 THEN 'A' ELSE 'B' END, 'seed-38-' || x, '2026-12-17T02:30:00.000Z' FROM seq;
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (113, 38, 'B', '미련이 조금이라도 남았으면 친구는 커녕 연락도 끊어야 새 사람 만날 수 있어요.', '조카바보', 48, '2026-12-17T03:05:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (114, 38, 'A', '오래 사귄 만큼 좋은 사람으로 남고 싶다면 친구로 지내는 것도 방법이죠.', '집들이준비', 27, '2026-12-17T04:00:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (115, 38, 'B', '친구로 지낸다면서 결국 카톡은 계속 오고, 새 연인은 제일 상처받습니다.', '명절공포증', 33, '2026-12-17T04:55:00.000Z');
INSERT OR IGNORE INTO final_reviews (id, question_id, choice, body, created_at, updated_at) VALUES (35, 38, 'B', '연락을 끊기로 했습니다. 새로운 사람을 만나려면 그게 맞다는 걸 알았어요.', '2026-12-17T06:30:00.000Z', '2026-12-17T06:30:00.000Z');

-- [39] relations — 친구끼리 밥값, 한 번씩 사기 vs 그때그때 더치페이?
INSERT OR IGNORE INTO questions (id, question, category, option_a_name, option_a_detail, option_b_name, option_b_detail, context, password_hash, password_salt, status, created_at, updated_at) VALUES (39, '친구끼리 밥값, 한 번씩 사기 vs 그때그때 더치페이?', 'relations', '한 번씩 사기', '내가 쏘면 다음엔 너가', '그때그때 더치페이', '매번 반반이 깔끔', '친구 4명 모임. 어떤 날은 2만원, 어떤 날은 10만원, 누가 결제할지 기싸움이 있어요.', 'seed-account-disabled', 'seed', 'active', '2026-12-17T02:20:00.000Z', '2026-12-17T02:20:00.000Z');
WITH RECURSIVE seq(x) AS (SELECT 1 UNION ALL SELECT x + 1 FROM seq WHERE x < 280) INSERT OR IGNORE INTO votes (question_id, choice, voter_key, created_at) SELECT 39, CASE WHEN x <= 132 THEN 'A' ELSE 'B' END, 'seed-39-' || x, '2026-12-17T02:20:00.000Z' FROM seq;
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (116, 39, 'B', '한 번씩 사면 금액 차이가 쌓여서 은근히 신경 쓰입니다. 그때그때 나누는 게 깔끔해요.', '친정딸', 36, '2026-12-17T02:55:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (117, 39, 'A', '번갈아 사면 빚진 느낌이 없고 그냥 편해요. 금액은 크게 신경 안 씁니다.', '장녀의삶', 33, '2026-12-17T03:50:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (118, 39, 'B', '저희는 요즘 앱으로 정산해요. 누가 얼마 썼는지 다 보여서 오히려 좋아요.', '썸타는중', 21, '2026-12-17T04:45:00.000Z');
INSERT OR IGNORE INTO final_reviews (id, question_id, choice, body, created_at, updated_at) VALUES (36, 39, 'B', '앱 정산으로 바꿨더니 기싸움도 없고 좋아요. 3만원 이상 차이 나면 다음 번에 조금 보태는 정도로요.', '2026-12-17T06:20:00.000Z', '2026-12-17T06:20:00.000Z');

-- [40] relations — 청첩장 받으러 간 자리, 밥값은 누가 낼까?
INSERT OR IGNORE INTO questions (id, question, category, option_a_name, option_a_detail, option_b_name, option_b_detail, context, password_hash, password_salt, status, created_at, updated_at) VALUES (40, '청첩장 받으러 간 자리, 밥값은 누가 낼까?', 'relations', '주는 쪽이 낸다', '청첩장 주면서 밥값도', '각자 낸다', '요즘은 나눠 내는 게 자연스럽다', '15년 지기 언니가 청첩장을 준다며 1인 4만원 한정식집에 불렀어요. 계산할 때 각자 하자고 해서 당황했어요.', 'seed-account-disabled', 'seed', 'active', '2026-12-17T02:10:00.000Z', '2026-12-17T02:10:00.000Z');
WITH RECURSIVE seq(x) AS (SELECT 1 UNION ALL SELECT x + 1 FROM seq WHERE x < 292) INSERT OR IGNORE INTO votes (question_id, choice, voter_key, created_at) SELECT 40, CASE WHEN x <= 214 THEN 'A' ELSE 'B' END, 'seed-40-' || x, '2026-12-17T02:10:00.000Z' FROM seq;
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (119, 40, 'A', '청첩장 받으러 불러놓고 밥값 반반은 매너가 아니죠. 주는 쪽이 사는 게 맞습니다.', '연애초보', 61, '2026-12-17T02:45:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (120, 40, 'B', '요즘은 그렇게도 하는 사람 있더라고요. 원래 계산이 까다로운 사람일 수도 있고요.', '친구많은편', 18, '2026-12-17T03:40:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (121, 40, 'A', '평소에도 영수증 보여주며 반씩 달라던 사람이었대요. 이번 기회에 관계를 정리해도 될 듯요.', '오래된친구', 39, '2026-12-17T04:35:00.000Z');
INSERT OR IGNORE INTO final_reviews (id, question_id, choice, body, created_at, updated_at) VALUES (37, 40, 'A', '그 언니는 원래 그런 스타일이었어요. 축의금 10만원만 내고 편하게 지냈습니다.', '2026-12-17T06:10:00.000Z', '2026-12-17T06:10:00.000Z');

-- [41] relations — 내가 소개한 사람과 친구가 사귀게 된다면?
INSERT OR IGNORE INTO questions (id, question, category, option_a_name, option_a_detail, option_b_name, option_b_detail, context, password_hash, password_salt, status, created_at, updated_at) VALUES (41, '내가 소개한 사람과 친구가 사귀게 된다면?', 'relations', '축하해 준다', '둘 다 좋으면 잘된 일', '서운하다', '소개한 내가 소외된 느낌', '제 소개로 친구랑 제 직장 동기가 알게 됐는데, 둘이 몰래 사귀는 걸 최근 알았어요.', 'seed-account-disabled', 'seed', 'active', '2026-12-17T02:00:00.000Z', '2026-12-17T02:00:00.000Z');
WITH RECURSIVE seq(x) AS (SELECT 1 UNION ALL SELECT x + 1 FROM seq WHERE x < 290) INSERT OR IGNORE INTO votes (question_id, choice, voter_key, created_at) SELECT 41, CASE WHEN x <= 168 THEN 'A' ELSE 'B' END, 'seed-41-' || x, '2026-12-17T02:00:00.000Z' FROM seq;
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (122, 41, 'A', '둘 다 좋으면 잘된 거죠. 소개한 사람으로서 오히려 고마워해야죠.', '둘째서러움', 34, '2026-12-17T02:35:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (123, 41, 'B', '몰래 사귄 게 서운해요. 소개해 준 사람한테는 먼저 말하는 게 예의 아닌가요?', '시댁가는날', 41, '2026-12-17T03:30:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (124, 41, 'A', '제가 소개한 커플이 결혼까지 갔어요. 서운할 것까지는 없더라고요.', '결혼준비생', 23, '2026-12-17T04:25:00.000Z');
INSERT OR IGNORE INTO final_reviews (id, question_id, choice, body, created_at, updated_at) VALUES (38, 41, 'B', '축하해 주긴 했어요. 다만 ''먼저 말해줬으면'' 하고 한마디 했습니다.', '2026-12-17T06:00:00.000Z', '2026-12-17T06:00:00.000Z');

-- [42] relations — 친구가 돈을 빌려 달라고 할 때, 어디까지?
INSERT OR IGNORE INTO questions (id, question, category, option_a_name, option_a_detail, option_b_name, option_b_detail, context, password_hash, password_salt, status, created_at, updated_at) VALUES (42, '친구가 돈을 빌려 달라고 할 때, 어디까지?', 'relations', '소액은 빌려준다', '한 달 안에 갚는 조건', '돈 거래는 안 한다', '관계를 지키려면 칼같이', '5년 만에 연락한 친구가 카드 대금이 급하다며 100만원을 부탁했어요.', 'seed-account-disabled', 'seed', 'active', '2026-12-17T01:50:00.000Z', '2026-12-17T01:50:00.000Z');
WITH RECURSIVE seq(x) AS (SELECT 1 UNION ALL SELECT x + 1 FROM seq WHERE x < 300) INSERT OR IGNORE INTO votes (question_id, choice, voter_key, created_at) SELECT 42, CASE WHEN x <= 116 THEN 'A' ELSE 'B' END, 'seed-42-' || x, '2026-12-17T01:50:00.000Z' FROM seq;
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (125, 42, 'B', '돈 빌려주고 못 받으면 돈도 잃고 친구도 잃습니다. 차라리 못 빌려줘도 선이에요.', '세살차이', 45, '2026-12-17T02:25:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (126, 42, 'A', '100만원은 부담스럽지만, 잃어도 되는 금액만 빌려주는 건 괜찮아요.', '월급루팡', 29, '2026-12-17T03:20:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (127, 42, 'B', '1년에 연락 한 번씩 하는 사이면 더더욱 안 됩니다.', '막내며느리', 32, '2026-12-17T04:15:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (128, 42, 'A', '차용증 쓰고 이자 없이 빌려줬어요. 6개월 뒤 다 갚았습니다.', '결혼2년차', 20, '2026-12-17T05:10:00.000Z');
INSERT OR IGNORE INTO final_reviews (id, question_id, choice, body, created_at, updated_at) VALUES (39, 42, 'B', '선을 그었어요. 다행히 이후에도 정이 끊어지지는 않았습니다.', '2026-12-17T06:45:00.000Z', '2026-12-17T06:45:00.000Z');

-- [43] relations — 모임 회비, 술 안 마신 사람도 술값 똑같이?
INSERT OR IGNORE INTO questions (id, question, category, option_a_name, option_a_detail, option_b_name, option_b_detail, context, password_hash, password_salt, status, created_at, updated_at) VALUES (43, '모임 회비, 술 안 마신 사람도 술값 똑같이?', 'relations', '같이 낸다', '회비는 다 같이 균등하게', '안 마신 사람은 뺀다', '먹은 만큼 내는 게 공평', '친구 6명 송년 모임. 저는 술을 안 마셨는데 1인당 5만원 회비를 똑같이 걷자고 해요.', 'seed-account-disabled', 'seed', 'active', '2026-12-17T01:40:00.000Z', '2026-12-17T01:40:00.000Z');
WITH RECURSIVE seq(x) AS (SELECT 1 UNION ALL SELECT x + 1 FROM seq WHERE x < 292) INSERT OR IGNORE INTO votes (question_id, choice, voter_key, created_at) SELECT 43, CASE WHEN x <= 130 THEN 'A' ELSE 'B' END, 'seed-43-' || x, '2026-12-17T01:40:00.000Z' FROM seq;
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (129, 43, 'B', '술값이 3만원이면 안 마신 사람 입장에서 억울합니다. 안주·식사비만 나누는 게 맞아요.', '처가가는날', 40, '2026-12-17T02:15:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (130, 43, 'A', '회비를 균등하게 걷는 자리라면 술 안 마셔도 같이 내는 게 분위기상 편해요.', '조카바보', 33, '2026-12-17T03:10:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (131, 43, 'B', '미리 말해 두면 안 마신 사람은 따로 계산하는 게 서로 편합니다.', '집들이준비', 19, '2026-12-17T04:05:00.000Z');
INSERT OR IGNORE INTO final_reviews (id, question_id, choice, body, created_at, updated_at) VALUES (40, 43, 'B', '회비를 먹은 음식 기준으로 바꿨어요. 안 마신 사람 부담이 줄고 모임은 그대로 즐거웠습니다.', '2026-12-17T05:40:00.000Z', '2026-12-17T05:40:00.000Z');

-- [44] relations — 친구가 빌린 소액, 말할까 vs 그냥 넘길까?
INSERT OR IGNORE INTO questions (id, question, category, option_a_name, option_a_detail, option_b_name, option_b_detail, context, password_hash, password_salt, status, created_at, updated_at) VALUES (44, '친구가 빌린 소액, 말할까 vs 그냥 넘길까?', 'relations', '돌려 달라고 말한다', '5만원도 빌린 건 갚는 거', '그냥 넘긴다', '친구 사이에 5만원?', '3개월 전 여행 가서 친구가 결제해 달라며 빌린 5만원을 아직 안 갚아요. 까먹은 것 같아요.', 'seed-account-disabled', 'seed', 'active', '2026-12-17T01:30:00.000Z', '2026-12-17T01:30:00.000Z');
WITH RECURSIVE seq(x) AS (SELECT 1 UNION ALL SELECT x + 1 FROM seq WHERE x < 282) INSERT OR IGNORE INTO votes (question_id, choice, voter_key, created_at) SELECT 44, CASE WHEN x <= 154 THEN 'A' ELSE 'B' END, 'seed-44-' || x, '2026-12-17T01:30:00.000Z' FROM seq;
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (132, 44, 'A', '까먹은 게 아니라면 갚는 게 예의죠. ''저번에 빌려준 것'' 하고 가볍게 말하면 돼요.', '30대직장인', 38, '2026-12-17T02:05:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (133, 44, 'B', '5만원 때문에 어색해지는 거 아깝잖아요. 다음에 밥 한 번 사 달라고 하는 게 낫죠.', '친정딸', 30, '2026-12-17T03:00:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (134, 44, 'B', '저도 5만원은 그냥 넘겼어요. 그 친구가 다음 만남에서 커피를 두 번 사 더라고요.', '장녀의삶', 22, '2026-12-17T03:55:00.000Z');
INSERT OR IGNORE INTO final_reviews (id, question_id, choice, body, created_at, updated_at) VALUES (41, 44, 'B', '말하지 않았어요. 나중에 그 친구가 여행 경비로 10만원을 내서 오히려 손해 보지 않았습니다.', '2026-12-17T05:30:00.000Z', '2026-12-17T05:30:00.000Z');

-- [45] relations — 친구가 연인 흉을 볼 때, 어디까지 맞장구?
INSERT OR IGNORE INTO questions (id, question, category, option_a_name, option_a_detail, option_b_name, option_b_detail, context, password_hash, password_salt, status, created_at, updated_at) VALUES (45, '친구가 연인 흉을 볼 때, 어디까지 맞장구?', 'relations', '내 편 들어준다', '친구가 힘들 때면 다 들어줌', '객관적으로 말한다', '문제가 친구에게 있어도 짚어줌', '친구가 매달 연인 욕을 30분씩 쏟아내요. 듣다 보니 친구도 문제가 있어 보이는데 말을 못 하겠어요.', 'seed-account-disabled', 'seed', 'active', '2026-12-17T01:20:00.000Z', '2026-12-17T01:20:00.000Z');
WITH RECURSIVE seq(x) AS (SELECT 1 UNION ALL SELECT x + 1 FROM seq WHERE x < 290) INSERT OR IGNORE INTO votes (question_id, choice, voter_key, created_at) SELECT 45, CASE WHEN x <= 138 THEN 'A' ELSE 'B' END, 'seed-45-' || x, '2026-12-17T01:20:00.000Z' FROM seq;
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (135, 45, 'A', '하소연은 들어주라고 하는 거예요. 해결책을 원하는 자리가 아니니 내 편이 되어주는 게 먼저죠.', '맏며느리', 36, '2026-12-17T01:55:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (136, 45, 'B', '친구가 헤어지지도 않으면서 매번 같은 얘길 하면 저도 지쳐요. 솔직하게 말해줬어요.', '연애초보', 44, '2026-12-17T02:50:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (137, 45, 'B', '듣기만 하다 보면 나중에 ''왜 진작 말해주지 않았냐''고 해요.', '친구많은편', 22, '2026-12-17T03:45:00.000Z');

-- [46] relations — 약속에 30분씩 늦는 친구, 기다릴까 앞서 갈까?
INSERT OR IGNORE INTO questions (id, question, category, option_a_name, option_a_detail, option_b_name, option_b_detail, context, password_hash, password_salt, status, created_at, updated_at) VALUES (46, '약속에 30분씩 늦는 친구, 기다릴까 앞서 갈까?', 'relations', '30분까진 기다린다', '연락 되면 이해', '먼저 간다', '늦으면 오는 길에 사 오라고', '10년 지기 친구가 매번 약속 시간에 20~30분 늦어요. 지난주엔 40분을 기다렸어요.', 'seed-account-disabled', 'seed', 'active', '2026-12-17T01:10:00.000Z', '2026-12-17T01:10:00.000Z');
WITH RECURSIVE seq(x) AS (SELECT 1 UNION ALL SELECT x + 1 FROM seq WHERE x < 290) INSERT OR IGNORE INTO votes (question_id, choice, voter_key, created_at) SELECT 46, CASE WHEN x <= 122 THEN 'A' ELSE 'B' END, 'seed-46-' || x, '2026-12-17T01:10:00.000Z' FROM seq;
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (138, 46, 'B', '매번 늦으면 병이에요. 먼저 간다고 미리 말하고 먼저 움직여야 고쳐집니다.', '신혼3년차', 42, '2026-12-17T01:45:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (139, 46, 'A', '10년 지기면 성격인 걸 알죠. 오는 길에 커피 하나 사오라고 하면 되죠.', '둘째서러움', 30, '2026-12-17T02:40:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (140, 46, 'B', '나도 내 시간이 아깝습니다. 10분 넘으면 먼저 가요.', '시댁가는날', 25, '2026-12-17T03:35:00.000Z');

-- [47] relations — 친구와의 여행, 빡빡한 일정 vs 여유롭게?
INSERT OR IGNORE INTO questions (id, question, category, option_a_name, option_a_detail, option_b_name, option_b_detail, context, password_hash, password_salt, status, created_at, updated_at) VALUES (47, '친구와의 여행, 빡빡한 일정 vs 여유롭게?', 'relations', '일정 꽉 채워서', '가서 안 가면 아쉽잖아', '여유롭게', '카페에서 한나절도 좋아', '2박 3일 제주 여행. 저는 맛집·명소를 다 돌고 싶고, 친구는 ''여행이 휴식''이라고 해요.', 'seed-account-disabled', 'seed', 'active', '2026-12-17T01:00:00.000Z', '2026-12-17T01:00:00.000Z');
WITH RECURSIVE seq(x) AS (SELECT 1 UNION ALL SELECT x + 1 FROM seq WHERE x < 272) INSERT OR IGNORE INTO votes (question_id, choice, voter_key, created_at) SELECT 47, CASE WHEN x <= 146 THEN 'A' ELSE 'B' END, 'seed-47-' || x, '2026-12-17T01:00:00.000Z' FROM seq;
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (141, 47, 'A', '2박 3일이면 시간 금값이에요. 하루에 두세 군데는 짜야 해요.', '결혼2년차', 32, '2026-12-17T01:35:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (142, 47, 'B', '다음 날 피곤해서 일정이 다 밀려요. 오전에 한 곳, 오후엔 자유시간이 좋습니다.', '세살차이', 36, '2026-12-17T02:30:00.000Z');
INSERT OR IGNORE INTO final_reviews (id, question_id, choice, body, created_at, updated_at) VALUES (42, 47, 'A', '오전에만 일정을 몰고 오후는 자유시간으로 했어요. 서로 만족했습니다.', '2026-12-17T04:05:00.000Z', '2026-12-17T04:05:00.000Z');

-- [48] relations — 내 비밀을 연인에게도 말해도 될까?
INSERT OR IGNORE INTO questions (id, question, category, option_a_name, option_a_detail, option_b_name, option_b_detail, context, password_hash, password_salt, status, created_at, updated_at) VALUES (48, '내 비밀을 연인에게도 말해도 될까?', 'relations', '연인에겐 말한다', '가장 가까운 사이면 공유', '친구의 비밀은 지킨다', '비밀은 그 사람에게만', '친구가 다른 사람에겐 절대 말하지 말라고 한 비밀을 저만 알고 있어요. 저는 연인과 이런 이야기까지 다 해요.', 'seed-account-disabled', 'seed', 'active', '2026-12-17T00:50:00.000Z', '2026-12-17T00:50:00.000Z');
WITH RECURSIVE seq(x) AS (SELECT 1 UNION ALL SELECT x + 1 FROM seq WHERE x < 300) INSERT OR IGNORE INTO votes (question_id, choice, voter_key, created_at) SELECT 48, CASE WHEN x <= 74 THEN 'A' ELSE 'B' END, 'seed-48-' || x, '2026-12-17T00:50:00.000Z' FROM seq;
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (143, 48, 'B', '친구가 ''너에게만''이라고 했으면 연인도 포함이 아니에요. 오해가 생기면 관계가 깨집니다.', '명절공포증', 55, '2026-12-17T01:25:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (144, 48, 'A', '연인에게까지 숨기면 거짓말이 쌓여요. 대신 범위를 넓히지는 않습니다.', '처가가는날', 21, '2026-12-17T02:20:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (145, 48, 'B', '제가 말했다는 걸 친구가 알면 평생 곪아요.', '조카바보', 31, '2026-12-17T03:15:00.000Z');
INSERT OR IGNORE INTO final_reviews (id, question_id, choice, body, created_at, updated_at) VALUES (43, 48, 'B', '연인에게도 말하지 않았어요. 그게 친구와의 약속을 지키는 거라서요.', '2026-12-17T04:50:00.000Z', '2026-12-17T04:50:00.000Z');

-- [49] relations — 명절에 시댁·친정, 어디부터 가야 할까?
INSERT OR IGNORE INTO questions (id, question, category, option_a_name, option_a_detail, option_b_name, option_b_detail, context, password_hash, password_salt, status, created_at, updated_at) VALUES (49, '명절에 시댁·친정, 어디부터 가야 할까?', 'relations', '양가 번갈아 가기', '올해 시댁, 내년 친정', '차례 있는 집 먼저', '형제·양가 사정 따라', '결혼 2년 차. 시댁과 친정이 서로 반대 방향으로 4시간 거리예요. 양가 모두 차례를 지내요.', 'seed-account-disabled', 'seed', 'active', '2026-12-17T00:40:00.000Z', '2026-12-17T00:40:00.000Z');
WITH RECURSIVE seq(x) AS (SELECT 1 UNION ALL SELECT x + 1 FROM seq WHERE x < 290) INSERT OR IGNORE INTO votes (question_id, choice, voter_key, created_at) SELECT 49, CASE WHEN x <= 172 THEN 'A' ELSE 'B' END, 'seed-49-' || x, '2026-12-17T00:40:00.000Z' FROM seq;
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (146, 49, 'A', '번호표처럼 번갈아 가는 게 서로 서운하지 않아요. 올해 한 집, 내년 다른 집으로 정했어요.', '썸타는중', 43, '2026-12-17T01:15:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (147, 49, 'B', '차례를 지내는 집을 먼저 가야 한다고 생각해요. 그게 예의죠.', '30대직장인', 29, '2026-12-17T02:10:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (148, 49, 'A', '아이 생기고 나니 번갈아 가는 게 더 힘들더라고요. 부모님 세대가 양보해 주시면 좋겠어요.', '친정딸', 25, '2026-12-17T03:05:00.000Z');
INSERT OR IGNORE INTO final_reviews (id, question_id, choice, body, created_at, updated_at) VALUES (44, 49, 'A', '올해 시댁, 내년 친정으로 약속했어요. 양가 모두 ''그럼 그렇게 하자''고 하셔서 의외로 편했습니다.', '2026-12-17T04:40:00.000Z', '2026-12-17T04:40:00.000Z');

-- [50] relations — 시댁·친정 명절 용돈, 똑같이 vs 수입대로?
INSERT OR IGNORE INTO questions (id, question, category, option_a_name, option_a_detail, option_b_name, option_b_detail, context, password_hash, password_salt, status, created_at, updated_at) VALUES (50, '시댁·친정 명절 용돈, 똑같이 vs 수입대로?', 'relations', '양가 똑같이', '금액은 같은 게 공평', '부모 사정대로', '연금·소득 차이 반영', '남편은 월 500만원, 저는 250만원. 시부모님은 연금만 받으시고 친정 부모님은 임대소득이 있으세요.', 'seed-account-disabled', 'seed', 'active', '2026-12-17T00:30:00.000Z', '2026-12-17T00:30:00.000Z');
WITH RECURSIVE seq(x) AS (SELECT 1 UNION ALL SELECT x + 1 FROM seq WHERE x < 316) INSERT OR IGNORE INTO votes (question_id, choice, voter_key, created_at) SELECT 50, CASE WHEN x <= 104 THEN 'A' ELSE 'B' END, 'seed-50-' || x, '2026-12-17T00:30:00.000Z' FROM seq;
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (149, 50, 'A', '시댁에만 더 드리면 친정과 비교돼서 괜히 기분이 상합니다. 똑같이 드리는 게 속이 편해요.', '오래된친구', 52, '2026-12-17T01:05:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (150, 50, 'B', '형편이 다르면 다르게 드리는 게 맞죠. 시부모님은 생활비가 급하시고 친정은 여유가 있으세요.', '맏며느리', 38, '2026-12-17T02:00:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (151, 50, 'A', '금액이 달라도 배우자가 납득하면 괜찮지만, 말없이 다르면 다툼이 돼요.', '연애초보', 24, '2026-12-17T02:55:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (152, 50, 'B', '많이 버는 쪽 부모님께 더 드리는 게 오히려 공평하다고 봐요.', '친구많은편', 16, '2026-12-17T03:50:00.000Z');
INSERT OR IGNORE INTO final_reviews (id, question_id, choice, body, created_at, updated_at) VALUES (45, 50, 'A', '양가 50만원으로 맞췄어요. 친정 부모님이 ''우리는 필요 없다'' 하셔도 같은 게 마음 편했습니다.', '2026-12-17T05:25:00.000Z', '2026-12-17T05:25:00.000Z');

-- [51] relations — 부모님 용돈, 매달 정기 vs 명절·생신에 몰아서?
INSERT OR IGNORE INTO questions (id, question, category, option_a_name, option_a_detail, option_b_name, option_b_detail, context, password_hash, password_salt, status, created_at, updated_at) VALUES (51, '부모님 용돈, 매달 정기 vs 명절·생신에 몰아서?', 'relations', '매달 정기적으로', '월 20만원씩 안정적으로', '명절·생신에 한 번에', '목돈으로 더 크게', '부모님이 ''매달 받는 게 오히려 미안하다''고 하세요. 한 번에 큰돈은 제게 부담돼요.', 'seed-account-disabled', 'seed', 'active', '2026-12-17T00:20:00.000Z', '2026-12-17T00:20:00.000Z');
WITH RECURSIVE seq(x) AS (SELECT 1 UNION ALL SELECT x + 1 FROM seq WHERE x < 288) INSERT OR IGNORE INTO votes (question_id, choice, voter_key, created_at) SELECT 51, CASE WHEN x <= 176 THEN 'A' ELSE 'B' END, 'seed-51-' || x, '2026-12-17T00:20:00.000Z' FROM seq;
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (153, 51, 'A', '매달 드리면 생활비로 쓰시기 편하고, 부모님도 받는 게 익숙해지세요.', '결혼준비생', 33, '2026-12-17T00:55:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (154, 51, 'B', '명절·생신에 목돈으로 드리면 그때 기분 좋으시고, 저도 관리하기 편해요.', '신혼3년차', 27, '2026-12-17T01:50:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (155, 51, 'A', '부모님은 말씀은 그래도 매달 통장에 들어오는 게 마음이 놓이시나 봐요.', '둘째서러움', 29, '2026-12-17T02:45:00.000Z');

-- [52] relations — 형제간 부모님 병원비, 똑같이 vs 형편대로?
INSERT OR IGNORE INTO questions (id, question, category, option_a_name, option_a_detail, option_b_name, option_b_detail, context, password_hash, password_salt, status, created_at, updated_at) VALUES (52, '형제간 부모님 병원비, 똑같이 vs 형편대로?', 'relations', '똑같이 분담', '1/N로 정확하게', '형편대로 분담', '많이 버는 쪽이 더', '부모님 수술비 800만원. 형은 맞벌이로 소득이 높고, 저는 아내가 쉬고 있어 늘 빠듯해요.', 'seed-account-disabled', 'seed', 'active', '2026-12-17T00:10:00.000Z', '2026-12-17T00:10:00.000Z');
WITH RECURSIVE seq(x) AS (SELECT 1 UNION ALL SELECT x + 1 FROM seq WHERE x < 300) INSERT OR IGNORE INTO votes (question_id, choice, voter_key, created_at) SELECT 52, CASE WHEN x <= 148 THEN 'A' ELSE 'B' END, 'seed-52-' || x, '2026-12-17T00:10:00.000Z' FROM seq;
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (156, 52, 'A', '돈을 안정적으로 버는 사람만 더 내면 평생 그 기준이 돼요. 똑같이 내는 게 나중에 말이 안 나와요.', '막내며느리', 36, '2026-12-17T00:45:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (157, 52, 'B', '형편이 다르면 형편대로 내는 게 맞죠. 병원에 함께 가는 것도 분담이잖아요.', '결혼2년차', 41, '2026-12-17T01:40:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (158, 52, 'B', '저는 형이 더 냈어요. 대신 제가 간병을 도맡았습니다.', '세살차이', 25, '2026-12-17T02:35:00.000Z');
INSERT OR IGNORE INTO final_reviews (id, question_id, choice, body, created_at, updated_at) VALUES (46, 52, 'B', '형이 500, 제가 300만원으로 했어요. 대신 제가 병원·간병을 더 맡기로 했습니다.', '2026-12-17T04:10:00.000Z', '2026-12-17T04:10:00.000Z');

-- [53] relations — 부모님 재산 상속, 자녀 똑같이 vs 돌본 사람이 더?
INSERT OR IGNORE INTO questions (id, question, category, option_a_name, option_a_detail, option_b_name, option_b_detail, context, password_hash, password_salt, status, created_at, updated_at) VALUES (53, '부모님 재산 상속, 자녀 똑같이 vs 돌본 사람이 더?', 'relations', '자녀 똑같이', '법대로 공평하게', '돌본 사람 더', '간병·생활비 부담 반영', '형제 3명 중 저만 부모님과 가까이 살며 10년간 병원·생활비를 대부분 챙겼어요.', 'seed-account-disabled', 'seed', 'active', '2026-12-17T00:00:00.000Z', '2026-12-17T00:00:00.000Z');
WITH RECURSIVE seq(x) AS (SELECT 1 UNION ALL SELECT x + 1 FROM seq WHERE x < 308) INSERT OR IGNORE INTO votes (question_id, choice, voter_key, created_at) SELECT 53, CASE WHEN x <= 92 THEN 'A' ELSE 'B' END, 'seed-53-' || x, '2026-12-17T00:00:00.000Z' FROM seq;
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (159, 53, 'B', '간병은 눈에 안 보이는 노동이에요. 오래 돌본 사람이 더 받는 게 맞습니다.', '집들이준비', 49, '2026-12-17T00:35:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (160, 53, 'A', '상속을 미리 정하면 형제 사이에 정이 상해요. 부모님께서 알아서 하실 일이죠.', '명절공포증', 31, '2026-12-17T01:30:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (161, 53, 'B', '배우자까지 갈등이 생겨요. 삶의 시간을 쓴 것에 대한 보상은 있어야죠.', '처가가는날', 28, '2026-12-17T02:25:00.000Z');
INSERT OR IGNORE INTO final_reviews (id, question_id, choice, body, created_at, updated_at) VALUES (47, 53, 'B', '부모님이 생전에 돌본 만큼 조금 더 주시겠다고 정해 두셨어요. 형제들도 인정했습니다.', '2026-12-17T04:00:00.000Z', '2026-12-17T04:00:00.000Z');

-- [54] relations — 시댁 모임 밥값, 가까운 우리가 vs 다 같이 나눠서?
INSERT OR IGNORE INTO questions (id, question, category, option_a_name, option_a_detail, option_b_name, option_b_detail, context, password_hash, password_salt, status, created_at, updated_at) VALUES (54, '시댁 모임 밥값, 가까운 우리가 vs 다 같이 나눠서?', 'relations', '가까운 우리가 낸다', '자주 하는 모임이라 어쩔 수 없음', '다 같이 나눈다', '모임 비용은 공평하게', '한 달에 한 번 시댁 모임. 시누이는 멀리서 온다며 늘 식사비를 우리 부부가 내요. 시부모님 병원도 우리가 맡고요.', 'seed-account-disabled', 'seed', 'active', '2026-12-16T23:50:00.000Z', '2026-12-16T23:50:00.000Z');
WITH RECURSIVE seq(x) AS (SELECT 1 UNION ALL SELECT x + 1 FROM seq WHERE x < 312) INSERT OR IGNORE INTO votes (question_id, choice, voter_key, created_at) SELECT 54, CASE WHEN x <= 118 THEN 'A' ELSE 'B' END, 'seed-54-' || x, '2026-12-16T23:50:00.000Z' FROM seq;
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (162, 54, 'B', '병원도 우리가, 밥값도 우리가… 멀다는 건 이유가 아니죠. 이번엔 다 같이 나누자고 해야 해요.', '장녀의삶', 54, '2026-12-17T00:25:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (163, 54, 'A', '화를 내고 나면 괜히 분위기만 나빠져요. 한두 번은 내 주는 게 마음 편합니다.', '썸타는중', 21, '2026-12-17T01:20:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (164, 54, 'B', '시누이 가족까지 얹혀 먹는 게 10년째예요. 말 안 해서 더 커졌습니다.', '30대직장인', 37, '2026-12-17T02:15:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (165, 54, 'A', '저희는 남편이 시누이한테 수고비라며 커피값이라도 받아요.', '친정딸', 15, '2026-12-17T03:10:00.000Z');
INSERT OR IGNORE INTO final_reviews (id, question_id, choice, body, created_at, updated_at) VALUES (48, 54, 'B', '남편이 시누이에게 ''이번부터 나눠 내자''고 말했어요. 표정은 안 좋았지만 다음 모임부터 나눠 냈습니다.', '2026-12-17T04:45:00.000Z', '2026-12-17T04:45:00.000Z');

-- [55] relations — 명절 음식 준비, 며느리·아들이 도맡기 vs 온 가족이 나눠서?
INSERT OR IGNORE INTO questions (id, question, category, option_a_name, option_a_detail, option_b_name, option_b_detail, context, password_hash, password_salt, status, created_at, updated_at) VALUES (55, '명절 음식 준비, 며느리·아들이 도맡기 vs 온 가족이 나눠서?', 'relations', '온 가족이 나눈다', '모두 시간이 있으니 같이', '도맡는 게 익숙', '전통을 따르는 게 편함', '시댁에 가면 늘 저와 어머니가 음식을 다 준비해요. 남편과 시동생은 TV만 보고요.', 'seed-account-disabled', 'seed', 'active', '2026-12-16T23:40:00.000Z', '2026-12-16T23:40:00.000Z');
WITH RECURSIVE seq(x) AS (SELECT 1 UNION ALL SELECT x + 1 FROM seq WHERE x < 294) INSERT OR IGNORE INTO votes (question_id, choice, voter_key, created_at) SELECT 55, CASE WHEN x <= 236 THEN 'A' ELSE 'B' END, 'seed-55-' || x, '2026-12-16T23:40:00.000Z' FROM seq;
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (166, 55, 'A', '요리만큼은 남편이든 시동생이든 다 같이 할 수 있어요. 명절은 가족이 함께 만드는 거죠.', '친구많은편', 57, '2026-12-17T00:15:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (167, 55, 'B', '어머니가 익숙해서 ''내가 하마'' 하시면 괜히 꺼내지 않게 돼요.', '오래된친구', 26, '2026-12-17T01:10:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (168, 55, 'A', '올해는 남편이 설거지까지 하게 했어요. 어머니도 ''이게 더 낫다'' 하시더라고요.', '맏며느리', 41, '2026-12-17T02:05:00.000Z');
INSERT OR IGNORE INTO final_reviews (id, question_id, choice, body, created_at, updated_at) VALUES (49, 55, 'A', '남편·시동생까지 다 같이 준비했어요. 어머니가 그날 제일 편안해하셨어요.', '2026-12-17T03:40:00.000Z', '2026-12-17T03:40:00.000Z');

-- [56] relations — 부모님 노후 거주, 자녀와 함께 vs 부부만 따로?
INSERT OR IGNORE INTO questions (id, question, category, option_a_name, option_a_detail, option_b_name, option_b_detail, context, password_hash, password_salt, status, created_at, updated_at) VALUES (56, '부모님 노후 거주, 자녀와 함께 vs 부부만 따로?', 'relations', '자녀와 함께 산다', '같이 살면 돌보기 편함', '부부가 따로 산다', '서로의 생활을 존중', '아버지가 돌아가시고 어머니가 혼자 사세요. 저는 모시자고, 남편은 가까운 곳에 따로 사시자고 해요.', 'seed-account-disabled', 'seed', 'active', '2026-12-16T23:30:00.000Z', '2026-12-16T23:30:00.000Z');
WITH RECURSIVE seq(x) AS (SELECT 1 UNION ALL SELECT x + 1 FROM seq WHERE x < 298) INSERT OR IGNORE INTO votes (question_id, choice, voter_key, created_at) SELECT 56, CASE WHEN x <= 112 THEN 'A' ELSE 'B' END, 'seed-56-' || x, '2026-12-16T23:30:00.000Z' FROM seq;
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (169, 56, 'B', '같이 살면 서로 불편해서 결국 사이가 나빠질 수도 있어요. 가까운 곳에 모시는 게 낫습니다.', '시댁가는날', 42, '2026-12-17T00:05:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (170, 56, 'A', '혼자 계시면 불안해서 늘 신경 쓰여요. 같이 살면 밥이라도 챙겨 드리죠.', '결혼준비생', 35, '2026-12-17T01:00:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (171, 56, 'B', '어머니도 ''혼자가 편하다''고 하세요. 가까이서 자주 뵈는 걸로 충분해요.', '신혼3년차', 27, '2026-12-17T01:55:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (172, 56, 'A', '저는 같이 살아서 어머니가 많이 편해하세요.', '둘째서러움', 19, '2026-12-17T02:50:00.000Z');
INSERT OR IGNORE INTO final_reviews (id, question_id, choice, body, created_at, updated_at) VALUES (50, 56, 'B', '같은 동네 5분 거리로 모셔 왔어요. 매일 저녁 먹으러 가지만 서로 살던 집은 지켰습니다.', '2026-12-17T04:25:00.000Z', '2026-12-17T04:25:00.000Z');

-- [57] relations — 양가 조카 챙기기, 똑같이 vs 각자 집은 각자?
INSERT OR IGNORE INTO questions (id, question, category, option_a_name, option_a_detail, option_b_name, option_b_detail, context, password_hash, password_salt, status, created_at, updated_at) VALUES (57, '양가 조카 챙기기, 똑같이 vs 각자 집은 각자?', 'relations', '양가 똑같이', '조카 생일·명절 선물 동일하게', '각자 집은 각자', '내 조카·시댁 조카 따로 챙김', '명절·생일마다 조카 챙길 게 많아요. 시댁 조카는 시누이가, 친정 조카는 제가 챙겨요.', 'seed-account-disabled', 'seed', 'active', '2026-12-16T23:20:00.000Z', '2026-12-16T23:20:00.000Z');
WITH RECURSIVE seq(x) AS (SELECT 1 UNION ALL SELECT x + 1 FROM seq WHERE x < 280) INSERT OR IGNORE INTO votes (question_id, choice, voter_key, created_at) SELECT 57, CASE WHEN x <= 156 THEN 'A' ELSE 'B' END, 'seed-57-' || x, '2026-12-16T23:20:00.000Z' FROM seq;
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (173, 57, 'A', '양가 조카한테 다 똑같이 챙기면 어느 쪽도 서운할 일이 없어요. 금액 크지 않아요.', '월급루팡', 30, '2026-12-16T23:55:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (174, 57, 'B', '각자 집 조카는 각자 챙기는 게 깔끔해요. 시댁 쪽은 남편께 맡기면 됩니다.', '막내며느리', 34, '2026-12-17T00:50:00.000Z');

-- [58] relations — 부모님과 의견이 다를 때, 그냥 맞춰줄까 vs 말한다?
INSERT OR IGNORE INTO questions (id, question, category, option_a_name, option_a_detail, option_b_name, option_b_detail, context, password_hash, password_salt, status, created_at, updated_at) VALUES (58, '부모님과 의견이 다를 때, 그냥 맞춰줄까 vs 말한다?', 'relations', '맞춰준다', '부모님 말이면 웬만하면 따름', '내 의견을 말한다', '서운함을 쌓지 않으려고', '부모님이 제 일정을 마음대로 바꾸시곤 해요. 매번 ''알겠어요''만 하다가 스트레스가 쌓였어요.', 'seed-account-disabled', 'seed', 'active', '2026-12-16T23:10:00.000Z', '2026-12-16T23:10:00.000Z');
WITH RECURSIVE seq(x) AS (SELECT 1 UNION ALL SELECT x + 1 FROM seq WHERE x < 298) INSERT OR IGNORE INTO votes (question_id, choice, voter_key, created_at) SELECT 58, CASE WHEN x <= 108 THEN 'A' ELSE 'B' END, 'seed-58-' || x, '2026-12-16T23:10:00.000Z' FROM seq;
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (175, 58, 'B', '숨기고 맞춰주다 보면 감정이 쌓여서 어느 날 크게 터져요. 지금 말하는 게 낫습니다.', '조카바보', 44, '2026-12-16T23:45:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (176, 58, 'A', '부모님은 고집이 세서 말해도 소용없어요. 그냥 따르는 게 편합니다.', '집들이준비', 24, '2026-12-17T00:40:00.000Z');
INSERT OR IGNORE INTO comments (id, question_id, choice, body, author_nick, likes, created_at) VALUES (177, 58, 'B', '웃으면서 ''이번엔 이렇게 해 주세요'' 했더니 의외로 받아주셨어요.', '명절공포증', 33, '2026-12-17T01:35:00.000Z');
INSERT OR IGNORE INTO final_reviews (id, question_id, choice, body, created_at, updated_at) VALUES (51, 58, 'B', '제 의견을 부드럽게 말해 봤어요. 처음엔 안 되나 보더니 결국 맞춰주셨습니다.', '2026-12-17T03:10:00.000Z', '2026-12-17T03:10:00.000Z');
