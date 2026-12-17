-- 💞 픽! 결정소 — relations 카테고리 추가용 D1 마이그레이션 (2026-12-17)
-- questions.category CHECK 제약에 'relations'를 추가한다.
-- D1은 foreign_keys를 끌 수 없고(PRAGMA defer_foreign_keys로도 ON DELETE CASCADE는 막히지 않음),
-- DROP TABLE questions 시 자식 테이블이 연쇄 삭제되므로, 자식 5개 테이블을 백업 테이블에 복사한 뒤
-- questions 테이블을 재구성하고 백업에서 그대로 복원한다. 기존 질문·투표·댓글·후기·신고·좋아요는 그대로 보존된다.
-- 적용: 한 번의 실행(단일 implicit transaction)으로 실행한다.

PRAGMA defer_foreign_keys = ON;

-- 1) 자식 테이블 백업
CREATE TABLE _bak_votes AS SELECT * FROM votes;
CREATE TABLE _bak_comments AS SELECT * FROM comments;
CREATE TABLE _bak_comment_likes AS SELECT * FROM comment_likes;
CREATE TABLE _bak_final_reviews AS SELECT * FROM final_reviews;
CREATE TABLE _bak_reports AS SELECT * FROM reports;

-- 2) 새 CHECK 제약으로 questions 테이블 생성 (schema.sql과 동일 구조)
CREATE TABLE questions_new (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  question TEXT NOT NULL,
  category TEXT NOT NULL CHECK (category IN ('shopping', 'subscription', 'living', 'gift', 'relations')),
  option_a_name TEXT NOT NULL,
  option_a_detail TEXT NOT NULL DEFAULT '',
  option_b_name TEXT NOT NULL,
  option_b_detail TEXT NOT NULL DEFAULT '',
  context TEXT NOT NULL DEFAULT '',
  password_hash TEXT NOT NULL,
  password_salt TEXT NOT NULL,
  author_hash TEXT NOT NULL DEFAULT '',
  status TEXT NOT NULL DEFAULT 'active' CHECK (status IN ('active', 'hidden', 'deleted')),
  created_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ', 'now')),
  updated_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ', 'now'))
);

-- 3) 기존 질문 그대로 복사
INSERT INTO questions_new (id, question, category, option_a_name, option_a_detail, option_b_name, option_b_detail, context, password_hash, password_salt, author_hash, status, created_at, updated_at)
SELECT id, question, category, option_a_name, option_a_detail, option_b_name, option_b_detail, context, password_hash, password_salt, author_hash, status, created_at, updated_at FROM questions;

-- 4) 교체 (DROP TABLE questions의 연쇄 삭제로 자식 행이 지워진다)
DROP TABLE questions;
ALTER TABLE questions_new RENAME TO questions;
CREATE INDEX IF NOT EXISTS idx_questions_feed ON questions (status, category, created_at DESC);

-- 5) 백업에서 자식 행 복원 (질문 → 댓글 → 댓글공감/후기/신고 순서)
INSERT INTO votes (id, question_id, choice, voter_key, created_at)
SELECT id, question_id, choice, voter_key, created_at FROM _bak_votes;
INSERT INTO comments (id, question_id, choice, body, author_nick, likes, is_hidden, created_at)
SELECT id, question_id, choice, body, author_nick, likes, is_hidden, created_at FROM _bak_comments;
INSERT INTO comment_likes (comment_id, voter_key, created_at)
SELECT comment_id, voter_key, created_at FROM _bak_comment_likes;
INSERT INTO final_reviews (id, question_id, choice, body, created_at, updated_at)
SELECT id, question_id, choice, body, created_at, updated_at FROM _bak_final_reviews;
INSERT INTO reports (id, question_id, comment_id, reason, detail, reporter_key, status, created_at)
SELECT id, question_id, comment_id, reason, detail, reporter_key, status, created_at FROM _bak_reports;

-- 6) 백업 테이블 정리
DROP TABLE _bak_votes;
DROP TABLE _bak_comments;
DROP TABLE _bak_comment_likes;
DROP TABLE _bak_final_reviews;
DROP TABLE _bak_reports;
