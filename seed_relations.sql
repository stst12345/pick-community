-- 💞 픽! 결정소 연인·친구·가족 논란 씨앗 데이터 (질문 30개 · id 29~58)
-- 2026-12-17 한국 커뮤니티 논란(깻잎·데이트 비용·축의금·명절 용돈·시댁·형제 부담)을
--   바탕으로 새로 작성한 예시입니다. 기존 질문 1~28과 투표·댓글·후기는 건드리지 않습니다.
-- 적용(기존 데이터 보존, INSERT OR IGNORE): wrangler d1 execute pick-community-db --remote --file seed_relations.sql
PRAGMA foreign_keys = ON;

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
