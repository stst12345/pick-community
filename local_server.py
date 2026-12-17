#!/usr/bin/env python3
"""로컬 D1/SQLite 에뮬레이션 + API 서버.

Cloudflare Pages Functions(`functions/api/[[path]].js`)와 같은 엔드포인트·응답 계약을
로컬 SQLite에서 그대로 구현한다. 실제 API 왕복·브라우저 UI 테스트에 사용한다.

실행:
    python3 local_server.py --port 8788 --fresh
    python3 local_server.py --db /tmp/pick-test.db --fresh
"""
from __future__ import annotations

import argparse
import base64
import functools
import hashlib
import hmac
import html
import json
import mimetypes
import os
import pathlib
import re
import secrets
import sqlite3
import sys
import threading
import urllib.error
import urllib.parse
import urllib.request
from datetime import datetime, timedelta, timezone
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer

ROOT = pathlib.Path(__file__).resolve().parent
PUBLIC = ROOT / "public"
DEFAULT_DB = ROOT / "local.db"
SITE_URL = "https://pick.1yeol.com"
ADSENSE_CLIENT = "ca-pub-3132562341790872"

CATEGORY_LABELS = {
    "shopping": "🛒 쇼핑·가전",
    "subscription": "💳 구독·요금제",
    "living": "🏠 자취·공간",
    "gift": "🎁 선물·진로",
    "relations": "💞 연애·친구·가족",
}
CATEGORY_KEYS = tuple(CATEGORY_LABELS)
REASONS = ("spam", "abuse", "false", "other")
BAD_WORDS = (
    "시발", "씨발", "병신", "개새끼", "꺼져", "좆", "미친년", "미친놈",
    "fuck", "shit", "bitch", "카지노", "바카라", "토토사이트", "도박사이트",
    "불법대출", "성인광고", "비아그라",
)
BAD_PATTERNS = (
    re.compile(r"https?://", re.I),
    re.compile(r"www\.", re.I),
    re.compile(r"t\.me/", re.I),
    re.compile(r"open\.kakao\.com", re.I),
    re.compile(r"(카톡|텔레그램|오픈채팅)\s*(문의|주소|아이디)", re.I),
)
VOTER_RE = re.compile(r"^[A-Za-z0-9_-]{8,64}$")
PASSWORD_RE = re.compile(r"^\d{4}$")

ADMIN_COOKIE = "pick_admin"
ADMIN_SESSION_TTL = 60 * 60 * 12  # 12시간
REPORT_REASON_LABELS = {
    "spam": "광고·스팸",
    "abuse": "욕설·비방",
    "false": "허위·오해",
    "other": "기타",
}
ADMIN_QUESTION_SELECT = """
SELECT q.*,
  (SELECT COUNT(*) FROM votes v WHERE v.question_id = q.id AND v.choice = 'A') AS votes_a,
  (SELECT COUNT(*) FROM votes v WHERE v.question_id = q.id AND v.choice = 'B') AS votes_b,
  (SELECT COUNT(*) FROM votes v WHERE v.question_id = q.id) AS total_votes,
  (SELECT COUNT(*) FROM comments c WHERE c.question_id = q.id AND c.is_hidden = 0) AS comment_count,
  (SELECT COUNT(*) FROM comments c WHERE c.question_id = q.id AND c.is_hidden = 1) AS hidden_comment_count,
  (SELECT COUNT(*) FROM reports r WHERE r.question_id = q.id AND r.status = 'open') AS open_report_count
FROM questions q
"""


# ───────────────────────────── 공통 유틸 ─────────────────────────────

def utc_now() -> str:
    return datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%S.") + f"{datetime.now(timezone.utc).microsecond // 1000:03d}Z"


def utc_iso_before(seconds: int) -> str:
    dt = datetime.now(timezone.utc) - timedelta(seconds=seconds)
    return dt.strftime("%Y-%m-%dT%H:%M:%S.000Z")


def json_dumps(obj) -> str:
    return json.dumps(obj, ensure_ascii=False, separators=(",", ":"))


def hash_password(password: str, salt: str) -> str:
    return hashlib.sha256(f"{salt}:{password}".encode("utf-8")).hexdigest()


def new_password(password: str) -> tuple[str, str]:
    salt = secrets.token_hex(8)
    return hash_password(password, salt), salt


def clean_line(value, max_len: int, min_len: int = 0) -> str | None:
    if not isinstance(value, str):
        return None
    text = re.sub(r"\s+", " ", value).strip()
    if len(text) < min_len or len(text) > max_len:
        return None
    return text


def clean_memo(value, max_len: int) -> str | None:
    if value is None:
        return ""
    if not isinstance(value, str):
        return None
    text = value.replace("\r\n", "\n").replace("\r", "\n")
    text = "\n".join(re.sub(r"[ \t]+", " ", line).strip() for line in text.split("\n"))
    text = re.sub(r"\n{3,}", "\n\n", text).strip()
    if len(text) > max_len:
        return None
    return text


def text_is_banned(*values: str | None) -> bool:
    joined = "\n".join(v for v in values if v).lower()
    if any(word.lower() in joined for word in BAD_WORDS):
        return True
    return any(p.search(joined) for p in BAD_PATTERNS)


def valid_voter(value) -> str | None:
    if isinstance(value, str) and VOTER_RE.match(value.strip()):
        return value.strip()
    return None


def pct(votes_a: int, votes_b: int) -> tuple[int, int]:
    total = votes_a + votes_b
    if total <= 0:
        return 50, 50
    a = round(votes_a * 100 / total)
    return a, 100 - a


def comment_json(row) -> dict:
    return {
        "id": row["id"],
        "questionId": row["question_id"],
        "choice": row["choice"],
        "body": row["body"],
        "authorNick": row["author_nick"],
        "likes": row["likes"],
        "createdAt": row["created_at"],
    }


def final_json(row) -> dict | None:
    if not row:
        return None
    return {
        "choice": row["choice"],
        "body": row["body"],
        "createdAt": row["created_at"],
        "updatedAt": row["updated_at"],
    }


def category_label(key: str) -> str:
    return CATEGORY_LABELS.get(key, key)


# ───────────────────────────── 관리자 세션 ─────────────────────────────
# 비밀번호는 서버 환경변수(ADMIN_USERNAME·ADMIN_PASSWORD)에만 두고,
# 로그인하면 그 값으로 서명한 HttpOnly 세션 쿠키를 발급한다(서버 저장소 없음).

def admin_configured(username: str, password: str) -> bool:
    return bool(username and len(username.strip()) >= 3 and password and len(password) >= 8)


def admin_password_matches(username: str, password: str, given_user, given_pass) -> bool:
    if not admin_configured(username, password):
        return False
    if not isinstance(given_user, str) or not isinstance(given_pass, str):
        return False
    given_user = given_user.strip()
    if not given_user or not given_pass:
        return False
    user_ok = hmac.compare_digest(
        hashlib.sha256(f"admin-user:{given_user}".encode("utf-8")).digest(),
        hashlib.sha256(f"admin-user:{username.strip()}".encode("utf-8")).digest(),
    )
    pass_ok = hmac.compare_digest(
        hashlib.sha256(f"admin-pass:{given_pass}".encode("utf-8")).digest(),
        hashlib.sha256(f"admin-pass:{password}".encode("utf-8")).digest(),
    )
    return user_ok and pass_ok


def b64url_encode(raw: bytes) -> str:
    return base64.urlsafe_b64encode(raw).decode("ascii").rstrip("=")


def b64url_decode(text: str) -> bytes:
    return base64.urlsafe_b64decode(text + "=" * (-len(text) % 4))


def admin_session_key(username: str, password: str) -> bytes:
    return f"{username}|{password}|pick-admin-session-v1".encode("utf-8")


def create_admin_token(username: str, password: str) -> str:
    now = int(datetime.now(timezone.utc).timestamp())
    payload = b64url_encode(json.dumps(
        {"v": 1, "sub": "admin", "iat": now, "exp": now + ADMIN_SESSION_TTL},
        separators=(",", ":"),
    ).encode("utf-8"))
    sig = hmac.new(admin_session_key(username, password), payload.encode("ascii"), hashlib.sha256).digest()
    return f"{payload}.{b64url_encode(sig)}"


def verify_admin_token(username: str, password: str, token) -> dict | None:
    if not isinstance(token, str) or token.count(".") != 1:
        return None
    payload, sig = token.split(".")
    try:
        given = b64url_decode(sig)
    except Exception:
        return None
    expected = hmac.new(admin_session_key(username, password), payload.encode("ascii"), hashlib.sha256).digest()
    if not hmac.compare_digest(expected, given):
        return None
    try:
        data = json.loads(b64url_decode(payload).decode("utf-8"))
    except Exception:
        return None
    if not isinstance(data, dict) or data.get("sub") != "admin":
        return None
    exp = data.get("exp")
    if not isinstance(exp, (int, float)):
        return None
    if exp <= datetime.now(timezone.utc).timestamp():
        return None
    return data


def parse_cookies(header: str | None) -> dict[str, str]:
    out: dict[str, str] = {}
    if not header:
        return out
    for part in header.split(";"):
        idx = part.find("=")
        if idx < 0:
            continue
        key = part[:idx].strip()
        if not key or key in out:
            continue
        out[key] = part[idx + 1:].strip()
    return out


def like_term(value: str) -> str:
    escaped = re.sub(r"([\\%_])", r"\\\1", str(value))
    return f"%{escaped}%"


def admin_question_obj(row) -> dict:
    return {
        "id": row["id"],
        "question": row["question"],
        "category": row["category"],
        "categoryLabel": category_label(row["category"]),
        "optionA": {"name": row["option_a_name"], "detail": row["option_a_detail"]},
        "optionB": {"name": row["option_b_name"], "detail": row["option_b_detail"]},
        "context": row["context"],
        "status": row["status"],
        "createdAt": row["created_at"],
        "updatedAt": row["updated_at"],
        "votesA": int(row["votes_a"] or 0),
        "votesB": int(row["votes_b"] or 0),
        "totalVotes": int(row["total_votes"] or 0),
        "commentCount": int(row["comment_count"] or 0),
        "hiddenCommentCount": int(row["hidden_comment_count"] or 0),
        "openReportCount": int(row["open_report_count"] or 0),
    }


def admin_comment_obj(row) -> dict:
    return {
        "id": row["id"],
        "questionId": row["question_id"],
        "question": row["q_question"] or "",
        "questionStatus": row["q_status"] or "active",
        "choice": row["choice"],
        "body": row["body"],
        "authorNick": row["author_nick"],
        "likes": int(row["likes"] or 0),
        "isHidden": int(row["is_hidden"]) == 1,
        "createdAt": row["created_at"],
    }


def admin_report_obj(row) -> dict:
    is_comment = row["comment_id"] is not None
    return {
        "id": row["id"],
        "targetType": "comment" if is_comment else "question",
        "targetLabel": "댓글" if is_comment else "질문",
        "questionId": row["question_id"],
        "commentId": row["comment_id"] if is_comment else None,
        "reason": row["reason"],
        "reasonLabel": REPORT_REASON_LABELS.get(row["reason"], row["reason"]),
        "detail": row["detail"] or "",
        "status": row["status"],
        "createdAt": row["created_at"],
        "question": {
            "id": row["question_id"],
            "question": row["q_question"] or "",
            "status": row["q_status"] or "active",
            "categoryLabel": category_label(row["q_category"]) if row["q_category"] else "",
        },
        "comment": ({
            "id": row["comment_id"],
            "body": row["c_body"] or "",
            "isHidden": int(row["c_hidden"] or 0) == 1,
        } if is_comment else None),
        "reportCount": int(row["same_target_open"] or 0),
    }


# ───────────────────────────── DB 초기화 ─────────────────────────────

def init_db(db_path: pathlib.Path, fresh: bool = False) -> None:
    if fresh and db_path.exists():
        db_path.unlink()
    db_path.parent.mkdir(parents=True, exist_ok=True)
    conn = sqlite3.connect(db_path)
    try:
        conn.execute("PRAGMA journal_mode=WAL")
        conn.executescript((ROOT / "schema.sql").read_text(encoding="utf-8"))
        conn.executescript((ROOT / "seed.sql").read_text(encoding="utf-8"))
        conn.commit()
    finally:
        conn.close()


# ───────────────────────────── 조회 헬퍼 ─────────────────────────────

QUESTION_SELECT = """
SELECT q.*,
  (SELECT COUNT(*) FROM votes v WHERE v.question_id = q.id AND v.choice = 'A') AS votes_a,
  (SELECT COUNT(*) FROM votes v WHERE v.question_id = q.id AND v.choice = 'B') AS votes_b,
  (SELECT COUNT(*) FROM votes v WHERE v.question_id = q.id) AS total_votes,
  (SELECT COUNT(*) FROM comments c WHERE c.question_id = q.id AND c.is_hidden = 0) AS comment_count
FROM questions q
"""


def top_comments_map(conn: sqlite3.Connection, ids: list[int], limit: int = 2) -> dict[int, list[dict]]:
    result = {i: [] for i in ids}
    if not ids:
        return result
    placeholders = ",".join("?" for _ in ids)
    rows = conn.execute(
        f"SELECT * FROM comments WHERE question_id IN ({placeholders}) AND is_hidden = 0 "
        "ORDER BY likes DESC, created_at ASC, id ASC",
        ids,
    ).fetchall()
    for row in rows:
        bucket = result[row["question_id"]]
        if len(bucket) < limit:
            bucket.append(comment_json(row))
    return result


def final_map(conn: sqlite3.Connection, ids: list[int]) -> dict[int, dict]:
    if not ids:
        return {}
    placeholders = ",".join("?" for _ in ids)
    rows = conn.execute(
        f"SELECT * FROM final_reviews WHERE question_id IN ({placeholders})", ids
    ).fetchall()
    return {row["question_id"]: final_json(row) for row in rows}


def my_votes_map(conn: sqlite3.Connection, voter_id: str | None, ids: list[int]) -> dict[int, str]:
    if not voter_id or not ids:
        return {}
    placeholders = ",".join("?" for _ in ids)
    rows = conn.execute(
        f"SELECT question_id, choice FROM votes WHERE voter_key = ? AND question_id IN ({placeholders})",
        [voter_id, *ids],
    ).fetchall()
    return {row["question_id"]: row["choice"] for row in rows}


def question_obj(row, my_vote=None, final=None, top_comments=None) -> dict:
    va, vb = int(row["votes_a"]), int(row["votes_b"])
    pa, pb = pct(va, vb)
    return {
        "id": row["id"],
        "question": row["question"],
        "category": row["category"],
        "categoryLabel": category_label(row["category"]),
        "optionA": {"name": row["option_a_name"], "detail": row["option_a_detail"]},
        "optionB": {"name": row["option_b_name"], "detail": row["option_b_detail"]},
        "context": row["context"],
        "createdAt": row["created_at"],
        "updatedAt": row["updated_at"],
        "votesA": va,
        "votesB": vb,
        "totalVotes": va + vb,
        "pctA": pa,
        "pctB": pb,
        "commentCount": int(row["comment_count"]),
        "myVote": my_vote,
        "finalReview": final,
        "topComments": top_comments or [],
    }


def fetch_question_list(conn, category: str = "all", sort: str = "hot", voter_id: str | None = None,
                        limit: int = 60) -> list[dict]:
    where = ["q.status = 'active'"]
    params: list = []
    if category and category != "all":
        where.append("q.category = ?")
        params.append(category)
    order = "q.created_at DESC, q.id DESC" if sort == "new" else "(total_votes + comment_count * 6) DESC, q.created_at DESC, q.id DESC"
    sql = QUESTION_SELECT + " WHERE " + " AND ".join(where) + f" ORDER BY {order} LIMIT ?"
    rows = conn.execute(sql, [*params, max(1, min(limit, 60))]).fetchall()
    ids = [r["id"] for r in rows]
    comments = top_comments_map(conn, ids, 2)
    finals = final_map(conn, ids)
    mine = my_votes_map(conn, voter_id, ids)
    return [
        question_obj(r, mine.get(r["id"]), finals.get(r["id"]), comments.get(r["id"], []))
        for r in rows
    ]


def fetch_question_row(conn, qid: int):
    return conn.execute(QUESTION_SELECT + " WHERE q.id = ? AND q.status = 'active'", (qid,)).fetchone()


def fetch_question_detail(conn, qid: int, voter_id: str | None = None, comment_sort: str = "best"):
    row = fetch_question_row(conn, qid)
    if not row:
        return None
    order = "c.created_at DESC, c.id DESC" if comment_sort == "new" else "c.likes DESC, c.created_at ASC, c.id ASC"
    comments = conn.execute(
        f"SELECT c.* FROM comments c WHERE c.question_id = ? AND c.is_hidden = 0 ORDER BY {order}",
        (qid,),
    ).fetchall()
    mine = my_votes_map(conn, voter_id, [qid]).get(qid)
    finals = final_map(conn, [qid]).get(qid)
    comments_json = [comment_json(c) for c in comments]
    obj = question_obj(row, mine, finals, comments_json[:2])
    obj["comments"] = comments_json
    return obj


def vote_summary(conn, qid: int, voter_id: str | None = None) -> dict:
    row = fetch_question_row(conn, qid)
    va, vb = int(row["votes_a"]), int(row["votes_b"])
    pa, pb = pct(va, vb)
    return {
        "totalVotes": va + vb,
        "votesA": va,
        "votesB": vb,
        "pctA": pa,
        "pctB": pb,
        "commentCount": int(row["comment_count"]),
        "topComments": top_comments_map(conn, [qid], 2).get(qid, []),
        "finalReview": final_map(conn, [qid]).get(qid),
        "myVote": my_votes_map(conn, voter_id, [qid]).get(qid),
    }


def stats_obj(conn) -> dict:
    row = conn.execute(
        """
        SELECT
          (SELECT COUNT(*) FROM questions WHERE status = 'active') AS question_count,
          (SELECT COUNT(*) FROM votes v JOIN questions q ON q.id = v.question_id WHERE q.status = 'active') AS vote_count,
          (SELECT COUNT(*) FROM comments c JOIN questions q ON q.id = c.question_id WHERE q.status = 'active' AND c.is_hidden = 0) AS comment_count
        """
    ).fetchone()
    return {
        "questionCount": int(row["question_count"]),
        "voteCount": int(row["vote_count"]),
        "commentCount": int(row["comment_count"]),
    }


# ───────────────────────────── 검증 ─────────────────────────────

def validate_question_payload(body: dict) -> tuple[str, dict, str]:
    errors: dict[str, str] = {}
    question = clean_line(body.get("question"), 100, 8)
    if question is None:
        errors["question"] = "질문은 8~100자로 적어 주세요."
    category = body.get("category")
    if category not in CATEGORY_KEYS:
        errors["category"] = "카테고리를 골라 주세요."
    a_name = clean_line(body.get("optionAName"), 24, 1)
    if a_name is None:
        errors["optionAName"] = "A 선택지 이름을 1~24자로 적어 주세요."
    b_name = clean_line(body.get("optionBName"), 24, 1)
    if b_name is None:
        errors["optionBName"] = "B 선택지 이름을 1~24자로 적어 주세요."
    a_detail = clean_line(body.get("optionADetail"), 60, 1)
    if a_detail is None:
        errors["optionADetail"] = "A 카드에 가격·조건을 한 줄 적어 주세요."
    b_detail = clean_line(body.get("optionBDetail"), 60, 1)
    if b_detail is None:
        errors["optionBDetail"] = "B 카드에 가격·조건을 한 줄 적어 주세요."
    context = clean_memo(body.get("context"), 240)
    if context is None:
        errors["context"] = "상황 메모는 240자 이하로 적어 주세요."
    password = body.get("password")
    if not isinstance(password, str) or not PASSWORD_RE.fullmatch(password):
        errors["password"] = "숫자 4자리 비밀번호를 입력해 주세요."
    if not errors and text_is_banned(question, a_name, a_detail, b_name, b_detail, context):
        errors["content"] = "광고·비속어·링크는 등록할 수 없어요."
        return "banned_word", errors, "광고·비속어·링크는 등록할 수 없어요."
    if errors:
        first = next(iter(errors.values()))
        return "validation", errors, first
    return "ok", {
        "question": question, "category": category,
        "optionAName": a_name, "optionADetail": a_detail,
        "optionBName": b_name, "optionBDetail": b_detail,
        "context": context, "password": password,
    }, ""


def validate_comment(body: dict) -> tuple[str, dict | str]:
    text = clean_line(body.get("body"), 120, 2)
    if text is None:
        return "validation", "이유는 2~120자로 적어 주세요."
    choice = body.get("choice")
    if choice not in ("A", "B", None, ""):
        return "validation", "선택지는 A 또는 B만 가능해요."
    choice = choice or None
    if text_is_banned(text):
        return "banned_word", "광고·비속어·링크는 등록할 수 없어요."
    return "ok", {"body": text, "choice": choice}


# ───────────────────────────── HTTP 핸들러 ─────────────────────────────

class PickServer(ThreadingHTTPServer):
    allow_reuse_address = True

    def __init__(self, addr, handler, db_path: pathlib.Path, public_dir: pathlib.Path,
                 turnstile_secret: str | None = None, turnstile_site_key: str | None = None,
                 quiet: bool = True, admin_username: str | None = None,
                 admin_password: str | None = None):
        self.db_path = db_path
        self.public_dir = public_dir
        self.turnstile_secret = os.environ.get("TURNSTILE_SECRET_KEY", "") if turnstile_secret is None else turnstile_secret
        self.turnstile_site_key = os.environ.get("TURNSTILE_SITE_KEY", "") if turnstile_site_key is None else turnstile_site_key
        self.admin_username = os.environ.get("ADMIN_USERNAME", "") if admin_username is None else admin_username
        self.admin_password = os.environ.get("ADMIN_PASSWORD", "") if admin_password is None else admin_password
        self.quiet = quiet
        super().__init__(addr, handler)


class Handler(SimpleHTTPRequestHandler):
    server_version = "PickLocal/1.0"

    def __init__(self, *args, public_dir: str | None = None, **kwargs):
        self._public_dir = public_dir
        super().__init__(*args, **kwargs)

    def translate_path(self, path):
        # 정적 파일은 항상 public/ 밖으로 벗어나지 않게 제한한다.
        root = pathlib.Path(self._public_dir or self.server.public_dir).resolve()
        rel = urllib.parse.unquote(urllib.parse.urlsplit(path).path).lstrip("/")
        target = (root / rel).resolve()
        try:
            target.relative_to(root)
        except ValueError:
            return str(root / "index.html")
        if target.is_dir():
            target = target / "index.html"
        return str(target)

    def log_message(self, fmt, *args):
        if not getattr(self.server, "quiet", True):
            super().log_message(fmt, *args)

    # ── 공통 ──
    def conn(self):
        c = sqlite3.connect(self.server.db_path, timeout=10)
        c.row_factory = sqlite3.Row
        c.execute("PRAGMA foreign_keys = ON")
        return c

    def send_json(self, status: int, payload: dict, headers: dict | None = None):
        data = json_dumps(payload).encode("utf-8")
        self.send_response(status)
        self.send_header("Content-Type", "application/json; charset=utf-8")
        self.send_header("Content-Length", str(len(data)))
        self.send_header("Cache-Control", "no-store")
        self.send_header("X-Content-Type-Options", "nosniff")
        self.send_header("Referrer-Policy", "strict-origin-when-cross-origin")
        for key, value in (headers or {}).items():
            self.send_header(key, value)
        self.end_headers()
        self.wfile.write(data)

    def error_json(self, status: int, code: str, message: str, **extra):
        self.send_json(status, {"ok": False, "error": code, "message": message, **extra})

    def read_json(self) -> dict | None:
        try:
            length = int(self.headers.get("Content-Length") or 0)
        except ValueError:
            length = 0
        if length > 30000:
            self.error_json(413, "too_large", "요청이 너무 커요.")
            return None
        raw = self.rfile.read(length) if length else b"{}"
        try:
            body = json.loads(raw.decode("utf-8") or "{}")
        except (UnicodeDecodeError, json.JSONDecodeError):
            self.error_json(400, "invalid_json", "요청 형식이 올바르지 않아요.")
            return None
        if not isinstance(body, dict):
            self.error_json(400, "invalid_json", "요청 형식이 올바르지 않아요.")
            return None
        return body

    def voter_header(self) -> str | None:
        return valid_voter(self.headers.get("X-Voter-Id"))

    def voter_from_query(self) -> str | None:
        qs = urllib.parse.parse_qs(urllib.parse.urlsplit(self.path).query)
        return valid_voter((qs.get("vid") or [None])[0])

    def client_key(self, voter: str | None) -> str:
        ip = self.headers.get("CF-Connecting-IP") or self.client_address[0]
        raw = f"{ip}|{voter or '-'}"
        return hashlib.sha256(raw.encode("utf-8")).hexdigest()[:32]

    def check_rate(self, conn, client_key: str, action: str, limit: int, window_sec: int) -> bool:
        cutoff = utc_iso_before(window_sec)
        n = conn.execute(
            "SELECT COUNT(*) FROM rate_events WHERE client_key = ? AND action = ? AND created_at >= ?",
            (client_key, action, cutoff),
        ).fetchone()[0]
        return int(n) < limit

    def record_rate(self, conn, client_key: str, action: str):
        conn.execute(
            "INSERT INTO rate_events (client_key, action, created_at) VALUES (?, ?, ?)",
            (client_key, action, utc_now()),
        )

    def verify_turnstile(self, body: dict) -> bool:
        secret = self.server.turnstile_secret
        if not secret:
            return True
        token = body.get("turnstileToken")
        if not isinstance(token, str) or not token.strip():
            self.error_json(400, "turnstile_failed", "자동 등록 방지 인증을 완료해 주세요.")
            return False
        payload = urllib.parse.urlencode({
            "secret": secret,
            "response": token.strip(),
            "remoteip": self.headers.get("CF-Connecting-IP") or self.client_address[0],
        }).encode("utf-8")
        verify_url = os.environ.get("TURNSTILE_VERIFY_URL", "https://challenges.cloudflare.com/turnstile/v0/siteverify")
        try:
            req = urllib.request.Request(verify_url, data=payload, method="POST")
            with urllib.request.urlopen(req, timeout=5) as resp:
                result = json.loads(resp.read().decode("utf-8"))
        except Exception:
            self.error_json(503, "turnstile_unavailable", "자동 등록 방지 확인에 실패했어요. 잠시 후 다시 시도해 주세요.")
            return False
        if not result.get("success"):
            self.error_json(400, "turnstile_failed", "자동 등록 방지 인증에 실패했어요. 다시 시도해 주세요.")
            return False
        return True

    def check_password(self, row, password) -> bool:
        if not isinstance(password, str) or not PASSWORD_RE.fullmatch(password):
            return False
        if row["password_hash"] == "seed-account-disabled":
            return False
        return secrets.compare_digest(
            row["password_hash"], hash_password(password, row["password_salt"])
        )

    # ── 관리자 ──
    def admin_cookie_header(self, token: str, max_age: int) -> str:
        secure = self.headers.get("X-Forwarded-Proto") == "https"
        parts = [f"{ADMIN_COOKIE}={token}", "Path=/", "HttpOnly", "SameSite=Strict", f"Max-Age={max_age}"]
        if secure:
            parts.append("Secure")
        return "; ".join(parts)

    def admin_session(self) -> dict | None:
        token = parse_cookies(self.headers.get("Cookie")).get(ADMIN_COOKIE)
        return verify_admin_token(self.server.admin_username, self.server.admin_password, token)

    def handle_admin(self, method: str, path: str):
        if method == "POST" and path == "/api/admin/login":
            return self.admin_login()
        if method == "POST" and path == "/api/admin/logout":
            return self.send_json(
                200,
                {"ok": True, "authenticated": False, "message": "로그아웃했어요."},
                headers={"Set-Cookie": self.admin_cookie_header("", 0)},
            )
        session = self.admin_session()
        if not session:
            return self.error_json(401, "unauthorized", "관리자 로그인이 필요해요.")

        qs = urllib.parse.parse_qs(urllib.parse.urlsplit(self.path).query)
        conn = self.conn()
        try:
            if method == "GET" and path == "/api/admin/me":
                expires = datetime.fromtimestamp(session["exp"], timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
                return self.send_json(200, {"ok": True, "authenticated": True, "expiresAt": expires})
            if method == "GET" and path == "/api/admin/overview":
                return self.send_json(200, {"ok": True, "stats": self.admin_overview(conn)})
            if method == "GET" and path == "/api/admin/reports":
                return self.admin_reports(conn, qs)
            m = re.fullmatch(r"/api/admin/reports/(\d+)/resolve", path)
            if m and method == "POST":
                return self.admin_resolve_report(conn, int(m.group(1)))
            if method == "GET" and path == "/api/admin/questions":
                return self.admin_questions(conn, qs)
            m = re.fullmatch(r"/api/admin/questions/(\d+)/(hide|restore)", path)
            if m and method == "POST":
                return self.admin_set_question_status(conn, int(m.group(1)), "hidden" if m.group(2) == "hide" else "active")
            m = re.fullmatch(r"/api/admin/questions/(\d+)", path)
            if m and method == "DELETE":
                return self.admin_set_question_status(conn, int(m.group(1)), "deleted")
            if method == "GET" and path == "/api/admin/comments":
                return self.admin_comments(conn, qs)
            m = re.fullmatch(r"/api/admin/comments/(\d+)/(hide|restore)", path)
            if m and method == "POST":
                return self.admin_set_comment_hidden(conn, int(m.group(1)), m.group(2) == "hide")
            m = re.fullmatch(r"/api/admin/comments/(\d+)", path)
            if m and method == "DELETE":
                return self.admin_delete_comment(conn, int(m.group(1)))
            return self.error_json(404, "not_found", "없는 관리자 API 주소예요.")
        finally:
            conn.close()

    def admin_login(self):
        username, password = self.server.admin_username, self.server.admin_password
        if not admin_configured(username, password):
            return self.error_json(503, "admin_not_configured", "관리자 계정(아이디·비밀번호)이 아직 설정되지 않았어요.")
        body = self.read_json()
        if body is None:
            return
        given_user, given_pass = body.get("username"), body.get("password")
        if not isinstance(given_user, str) or not given_user.strip() or not isinstance(given_pass, str) or not given_pass:
            return self.error_json(400, "validation", "아이디와 비밀번호를 모두 입력해 주세요.")
        ckey = self.client_key("admin-login")
        conn = self.conn()
        try:
            if not self.check_rate(conn, ckey, "admin_login", 10, 600):
                return self.error_json(429, "rate_limited", "로그인 시도가 너무 많아요. 10분 뒤에 다시 시도해 주세요.")
            if not admin_password_matches(username, password, given_user, given_pass):
                self.record_rate(conn, ckey, "admin_login")
                conn.commit()
                return self.error_json(401, "wrong_credentials", "아이디 또는 비밀번호가 맞지 않아요.")
        finally:
            conn.close()
        token = create_admin_token(username, password)
        return self.send_json(
            200,
            {"ok": True, "authenticated": True, "message": "로그인했어요."},
            headers={"Set-Cookie": self.admin_cookie_header(token, ADMIN_SESSION_TTL)},
        )

    def admin_overview(self, conn) -> dict:
        row = conn.execute(
            """
            SELECT
              (SELECT COUNT(*) FROM questions) AS question_count,
              (SELECT COUNT(*) FROM questions WHERE status = 'active') AS active_count,
              (SELECT COUNT(*) FROM questions WHERE status = 'hidden') AS hidden_count,
              (SELECT COUNT(*) FROM questions WHERE status = 'deleted') AS deleted_count,
              (SELECT COUNT(*) FROM votes v JOIN questions q ON q.id = v.question_id WHERE q.status = 'active') AS vote_count,
              (SELECT COUNT(*) FROM comments c JOIN questions q ON q.id = c.question_id WHERE c.is_hidden = 0 AND q.status = 'active') AS comment_count,
              (SELECT COUNT(*) FROM comments WHERE is_hidden = 1) AS hidden_comment_count,
              (SELECT COUNT(*) FROM reports WHERE status = 'open') AS open_report_count,
              (SELECT COUNT(*) FROM reports WHERE status IN ('resolved', 'dismissed')) AS done_report_count,
              (SELECT COUNT(*) FROM reports) AS report_count,
              (SELECT COUNT(*) FROM final_reviews) AS final_count
            """
        ).fetchone()
        return {
            "questionCount": int(row["question_count"]),
            "activeQuestionCount": int(row["active_count"]),
            "hiddenQuestionCount": int(row["hidden_count"]),
            "deletedQuestionCount": int(row["deleted_count"]),
            "voteCount": int(row["vote_count"]),
            "commentCount": int(row["comment_count"]),
            "hiddenCommentCount": int(row["hidden_comment_count"]),
            "openReportCount": int(row["open_report_count"]),
            "doneReportCount": int(row["done_report_count"]),
            "reportCount": int(row["report_count"]),
            "finalCount": int(row["final_count"]),
        }

    def admin_reports(self, conn, qs):
        status = (qs.get("status") or ["open"])[0]
        if status not in ("open", "resolved", "all", "dismissed"):
            return self.error_json(400, "invalid_status", "신고 상태 필터가 올바르지 않아요.")
        where = {
            "open": "r.status = 'open'",
            "resolved": "r.status IN ('resolved', 'dismissed')",
            "dismissed": "r.status = 'dismissed'",
        }.get(status, "1 = 1")
        try:
            limit = int((qs.get("limit") or ["100"])[0])
        except ValueError:
            limit = 100
        limit = max(1, min(limit, 200))
        rows = conn.execute(
            f"""
            SELECT r.*, q.question AS q_question, q.status AS q_status, q.category AS q_category,
              c.body AS c_body, c.is_hidden AS c_hidden,
              (SELECT COUNT(*) FROM reports r2 WHERE r2.status = 'open'
                 AND r2.question_id = r.question_id
                 AND COALESCE(r2.comment_id, 0) = COALESCE(r.comment_id, 0)) AS same_target_open
            FROM reports r
            JOIN questions q ON q.id = r.question_id
            LEFT JOIN comments c ON c.id = r.comment_id
            WHERE {where}
            ORDER BY r.created_at DESC, r.id DESC
            LIMIT ?
            """,
            (limit,),
        ).fetchall()
        counts = conn.execute(
            """
            SELECT
              (SELECT COUNT(*) FROM reports WHERE status = 'open') AS open_count,
              (SELECT COUNT(*) FROM reports WHERE status IN ('resolved', 'dismissed')) AS done_count,
              (SELECT COUNT(*) FROM reports) AS total_count
            """
        ).fetchone()
        return self.send_json(200, {
            "ok": True,
            "status": status,
            "reports": [admin_report_obj(r) for r in rows],
            "counts": {
                "open": int(counts["open_count"]),
                "resolved": int(counts["done_count"]),
                "all": int(counts["total_count"]),
            },
        })

    def admin_resolve_report(self, conn, rid: int):
        body = self.read_json()
        if body is None:
            return
        action = body.get("action") or "dismiss"
        if action not in ("dismiss", "hide", "delete"):
            return self.error_json(400, "invalid_action", "처리 방식을 고를 수 없어요.")
        report = conn.execute("SELECT * FROM reports WHERE id = ?", (rid,)).fetchone()
        if not report:
            return self.error_json(404, "not_found", "신고를 찾을 수 없어요.")
        is_comment = report["comment_id"] is not None
        now = utc_now()
        if action == "hide":
            if is_comment:
                conn.execute("UPDATE comments SET is_hidden = 1 WHERE id = ?", (report["comment_id"],))
            else:
                conn.execute("UPDATE questions SET status = 'hidden', updated_at = ? WHERE id = ?", (now, report["question_id"]))
        if action == "delete":
            if is_comment:
                conn.execute("DELETE FROM comments WHERE id = ?", (report["comment_id"],))
            else:
                conn.execute("UPDATE questions SET status = 'deleted', updated_at = ? WHERE id = ?", (now, report["question_id"]))
        next_status = "dismissed" if action == "dismiss" else "resolved"
        conn.execute("UPDATE reports SET status = ? WHERE id = ?", (next_status, rid))
        if action != "dismiss":
            conn.execute(
                "UPDATE reports SET status = 'resolved' "
                "WHERE status = 'open' AND question_id = ? AND COALESCE(comment_id, 0) = COALESCE(?, 0)",
                (report["question_id"], report["comment_id"] if is_comment else None),
            )
        conn.commit()
        messages = {
            "dismiss": "신고를 무시하고 닫았어요.",
            "hide": "댓글을 숨기고 신고를 처리했어요." if is_comment else "질문을 숨기고 신고를 처리했어요.",
            "delete": "댓글을 삭제하고 신고를 처리했어요." if is_comment else "질문을 삭제하고 신고를 처리했어요.",
        }
        return self.send_json(200, {
            "ok": True, "resolved": True, "action": action,
            "status": next_status, "message": messages[action],
        })

    def admin_questions(self, conn, qs):
        status = (qs.get("status") or ["all"])[0]
        if status not in ("all", "active", "hidden", "deleted"):
            return self.error_json(400, "invalid_status", "질문 상태 필터가 올바르지 않아요.")
        search = clean_line((qs.get("search") or [""])[0], 60) or ""
        params: list = []
        where = "1 = 1"
        if status != "all":
            where += " AND q.status = ?"
            params.append(status)
        if search:
            where += " AND (q.question LIKE ? ESCAPE '\\' OR q.option_a_name LIKE ? ESCAPE '\\' OR q.option_b_name LIKE ? ESCAPE '\\' OR q.context LIKE ? ESCAPE '\\')"
            term = like_term(search)
            params.extend([term, term, term, term])
        try:
            limit = int((qs.get("limit") or ["60"])[0])
        except ValueError:
            limit = 60
        limit = max(1, min(limit, 200))
        rows = conn.execute(
            ADMIN_QUESTION_SELECT + f" WHERE {where} ORDER BY q.created_at DESC, q.id DESC LIMIT ?",
            (*params, limit),
        ).fetchall()
        total = conn.execute(f"SELECT COUNT(*) FROM questions q WHERE {where}", tuple(params)).fetchone()[0]
        return self.send_json(200, {
            "ok": True, "status": status, "search": search,
            "questions": [admin_question_obj(r) for r in rows],
            "total": int(total), "limit": limit,
        })

    def admin_set_question_status(self, conn, qid: int, next_status: str):
        row = conn.execute("SELECT id, status FROM questions WHERE id = ?", (qid,)).fetchone()
        if not row:
            return self.error_json(404, "not_found", "질문을 찾을 수 없어요.")
        if next_status != "deleted" and row["status"] == "deleted":
            return self.error_json(409, "already_deleted", "삭제된 질문은 되살릴 수 없어요.")
        conn.execute("UPDATE questions SET status = ?, updated_at = ? WHERE id = ?", (next_status, utc_now(), qid))
        conn.commit()
        messages = {"active": "질문을 다시 공개했어요.", "hidden": "질문을 숨겼어요.", "deleted": "질문을 삭제했어요."}
        return self.send_json(200, {"ok": True, "id": qid, "status": next_status, "message": messages[next_status]})

    def admin_comments(self, conn, qs):
        status = (qs.get("status") or ["all"])[0]
        if status not in ("all", "visible", "hidden"):
            return self.error_json(400, "invalid_status", "댓글 상태 필터가 올바르지 않아요.")
        search = clean_line((qs.get("search") or [""])[0], 60) or ""
        params: list = []
        where = "1 = 1"
        if status == "visible":
            where += " AND c.is_hidden = 0"
        if status == "hidden":
            where += " AND c.is_hidden = 1"
        if search:
            where += " AND (c.body LIKE ? ESCAPE '\\' OR q.question LIKE ? ESCAPE '\\')"
            term = like_term(search)
            params.extend([term, term])
        try:
            qid = int((qs.get("questionId") or ["0"])[0])
        except ValueError:
            qid = 0
        if qid > 0:
            where += " AND c.question_id = ?"
            params.append(qid)
        try:
            limit = int((qs.get("limit") or ["60"])[0])
        except ValueError:
            limit = 60
        limit = max(1, min(limit, 200))
        rows = conn.execute(
            f"SELECT c.*, q.question AS q_question, q.status AS q_status "
            f"FROM comments c JOIN questions q ON q.id = c.question_id WHERE {where} "
            f"ORDER BY c.created_at DESC, c.id DESC LIMIT ?",
            (*params, limit),
        ).fetchall()
        total = conn.execute(
            f"SELECT COUNT(*) FROM comments c JOIN questions q ON q.id = c.question_id WHERE {where}",
            tuple(params),
        ).fetchone()[0]
        return self.send_json(200, {
            "ok": True, "status": status, "search": search,
            "comments": [admin_comment_obj(r) for r in rows],
            "total": int(total), "limit": limit,
        })

    def admin_set_comment_hidden(self, conn, cid: int, hidden: bool):
        row = conn.execute("SELECT id FROM comments WHERE id = ?", (cid,)).fetchone()
        if not row:
            return self.error_json(404, "not_found", "댓글을 찾을 수 없어요.")
        conn.execute("UPDATE comments SET is_hidden = ? WHERE id = ?", (1 if hidden else 0, cid))
        conn.commit()
        return self.send_json(200, {
            "ok": True, "id": cid, "isHidden": hidden,
            "message": "댓글을 숨겼어요." if hidden else "댓글을 다시 공개했어요.",
        })

    def admin_delete_comment(self, conn, cid: int):
        row = conn.execute("SELECT id FROM comments WHERE id = ?", (cid,)).fetchone()
        if not row:
            return self.error_json(404, "not_found", "댓글을 찾을 수 없어요.")
        conn.execute("DELETE FROM comments WHERE id = ?", (cid,))
        conn.commit()
        return self.send_json(200, {"ok": True, "id": cid, "deleted": True, "message": "댓글을 삭제했어요."})

    # ── GET ──
    def do_GET(self):
        path = urllib.parse.urlsplit(self.path).path
        if path.startswith("/api/"):
            return self.handle_api_get(path)
        if re.fullmatch(r"/q/\d+/?", path):
            return self.serve_share_page(int(path.strip("/").split("/")[1]))
        if path in ("/admin", "/admin/"):
            self.path = "/admin.html"
        if path == "/privacy":
            self.path = "/privacy.html"
        return super().do_GET()

    def do_HEAD(self):
        path = urllib.parse.urlsplit(self.path).path
        if path.startswith("/api/"):
            self.send_response(405)
            self.end_headers()
            return
        return super().do_HEAD()

    # ── POST/PUT/DELETE ──
    def do_POST(self):
        path = urllib.parse.urlsplit(self.path).path
        if path.startswith("/api/"):
            return self.handle_api_write("POST", path)
        self.error_json(404, "not_found", "요청한 주소를 찾을 수 없어요.")

    def do_PUT(self):
        path = urllib.parse.urlsplit(self.path).path
        if path.startswith("/api/"):
            return self.handle_api_write("PUT", path)
        self.error_json(404, "not_found", "요청한 주소를 찾을 수 없어요.")

    def do_DELETE(self):
        path = urllib.parse.urlsplit(self.path).path
        if path.startswith("/api/"):
            return self.handle_api_write("DELETE", path)
        self.error_json(404, "not_found", "요청한 주소를 찾을 수 없어요.")

    # ── API GET ──
    def handle_api_get(self, path: str):
        if path == "/api/admin" or path.startswith("/api/admin/"):
            return self.handle_admin("GET", path)
        qs = urllib.parse.parse_qs(urllib.parse.urlsplit(self.path).query)
        voter = self.voter_header() or self.voter_from_query()
        conn = self.conn()
        try:
            if path == "/api/health":
                conn.execute("SELECT 1").fetchone()
                return self.send_json(200, {"ok": True, "db": "ok", "runtime": "python-sqlite-local"})
            if path == "/api/config":
                return self.send_json(200, {
                    "ok": True,
                    "siteUrl": SITE_URL,
                    "turnstileEnabled": bool(self.server.turnstile_secret),
                    "turnstileSiteKey": self.server.turnstile_site_key,
                    "adsense": {
                        "client": ADSENSE_CLIENT,
                        "enabled": True,
                        "slots": {"top": "4749390953", "mid": "9646494416", "bottom": "8199670470"},
                    },
                    "categories": [{"key": k, "label": CATEGORY_LABELS[k]} for k in CATEGORY_KEYS],
                })
            if path == "/api/questions":
                category = (qs.get("category") or ["all"])[0]
                if category not in ("all", *CATEGORY_KEYS):
                    return self.error_json(400, "invalid_category", "없는 카테고리예요.")
                sort = (qs.get("sort") or ["hot"])[0]
                if sort not in ("hot", "new"):
                    return self.error_json(400, "invalid_sort", "정렬 기준이 올바르지 않아요.")
                try:
                    limit = int((qs.get("limit") or ["60"])[0])
                except ValueError:
                    limit = 60
                questions = fetch_question_list(conn, category, sort, voter, limit)
                return self.send_json(200, {
                    "ok": True,
                    "questions": questions,
                    "stats": stats_obj(conn),
                    "category": category,
                    "sort": sort,
                })
            m = re.fullmatch(r"/api/questions/(\d+)", path)
            if m:
                qid = int(m.group(1))
                q = fetch_question_detail(conn, qid, voter)
                if not q:
                    return self.error_json(404, "not_found", "질문을 찾을 수 없어요. 삭제되었을 수 있어요.")
                return self.send_json(200, {"ok": True, "question": q})
            m = re.fullmatch(r"/api/questions/(\d+)/comments", path)
            if m:
                qid = int(m.group(1))
                if not fetch_question_row(conn, qid):
                    return self.error_json(404, "not_found", "질문을 찾을 수 없어요.")
                sort = (qs.get("sort") or ["best"])[0]
                if sort not in ("best", "new"):
                    sort = "best"
                order = "c.created_at DESC, c.id DESC" if sort == "new" else "c.likes DESC, c.created_at ASC, c.id ASC"
                rows = conn.execute(
                    f"SELECT c.* FROM comments c WHERE c.question_id = ? AND c.is_hidden = 0 ORDER BY {order}",
                    (qid,),
                ).fetchall()
                return self.send_json(200, {
                    "ok": True,
                    "comments": [comment_json(r) for r in rows],
                    "commentCount": len(rows),
                })
            return self.error_json(404, "not_found", "없는 API 주소예요.")
        finally:
            conn.close()

    # ── API write router ──
    def handle_api_write(self, method: str, path: str):
        if path == "/api/admin" or path.startswith("/api/admin/"):
            return self.handle_admin(method, path)
        if method == "POST" and path == "/api/questions":
            return self.create_question()
        m = re.fullmatch(r"/api/questions/(\d+)", path)
        if m:
            qid = int(m.group(1))
            if method == "PUT":
                return self.update_question(qid)
            if method == "DELETE":
                return self.delete_question(qid)
            if method == "POST":
                # (not used: subroutes handled below)
                return self.error_json(404, "not_found", "없는 API 주소예요.")
        m = re.fullmatch(r"/api/questions/(\d+)/(verify|vote|comments|final|final/delete|report)", path)
        if m and method == "POST":
            qid, action = int(m.group(1)), m.group(2)
            return {
                "verify": self.verify_question_password,
                "vote": self.vote_question,
                "comments": self.create_comment,
                "final": self.save_final,
                "final/delete": self.delete_final,
                "report": self.report_question,
            }[action](qid)
        m = re.fullmatch(r"/api/comments/(\d+)/(like|report)", path)
        if m and method == "POST":
            cid, action = int(m.group(1)), m.group(2)
            return self.like_comment(cid) if action == "like" else self.report_comment(cid)
        return self.error_json(404, "not_found", "없는 API 주소예요.")

    # ── 질문 생성 ──
    def create_question(self):
        body = self.read_json()
        if body is None:
            return
        if body.get("website"):
            return self.error_json(400, "spam", "등록할 수 없는 요청이에요.")
        code, data, message = validate_question_payload(body)
        if code != "ok":
            return self.error_json(400, code, message, fields=data)
        voter = self.voter_header() or valid_voter(body.get("voterId"))
        ckey = self.client_key(voter)
        conn = self.conn()
        try:
            if not self.check_rate(conn, ckey, "question", 3, 600):
                return self.error_json(429, "rate_limited", "질문은 10분에 3개까지 올릴 수 있어요. 잠시 후 다시 시도해 주세요.")
            if not self.verify_turnstile(body):
                return
            pw_hash, salt = new_password(data["password"])
            now = utc_now()
            cur = conn.execute(
                "INSERT INTO questions (question, category, option_a_name, option_a_detail, option_b_name, option_b_detail, context, password_hash, password_salt, author_hash, status, created_at, updated_at) "
                "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 'active', ?, ?)",
                (data["question"], data["category"], data["optionAName"], data["optionADetail"],
                 data["optionBName"], data["optionBDetail"], data["context"], pw_hash, salt, ckey, now, now),
            )
            qid = cur.lastrowid
            self.record_rate(conn, ckey, "question")
            conn.commit()
            q = fetch_question_detail(conn, qid, voter)
            return self.send_json(201, {"ok": True, "id": qid, "question": q, "message": "질문을 올렸어요. 첫 투표를 기다려요!"})
        finally:
            conn.close()

    def get_active_question(self, conn, qid: int):
        row = conn.execute("SELECT * FROM questions WHERE id = ? AND status = 'active'", (qid,)).fetchone()
        if not row:
            self.error_json(404, "not_found", "질문을 찾을 수 없어요. 삭제되었을 수 있어요.")
        return row

    def update_question(self, qid: int):
        body = self.read_json()
        if body is None:
            return
        if body.get("website"):
            return self.error_json(400, "spam", "등록할 수 없는 요청이에요.")
        conn = self.conn()
        try:
            row = self.get_active_question(conn, qid)
            if not row:
                return
            if not self.check_password(row, body.get("password")):
                return self.error_json(403, "wrong_password", "비밀번호가 맞지 않아요.")
            code, data, message = validate_question_payload(body)
            if code != "ok":
                return self.error_json(400, code, message, fields=data)
            conn.execute(
                "UPDATE questions SET question=?, category=?, option_a_name=?, option_a_detail=?, option_b_name=?, option_b_detail=?, context=?, updated_at=? WHERE id=?",
                (data["question"], data["category"], data["optionAName"], data["optionADetail"],
                 data["optionBName"], data["optionBDetail"], data["context"], utc_now(), qid),
            )
            conn.commit()
            voter = self.voter_header() or valid_voter(body.get("voterId"))
            q = fetch_question_detail(conn, qid, voter)
            return self.send_json(200, {"ok": True, "id": qid, "question": q, "message": "질문을 수정했어요."})
        finally:
            conn.close()

    def delete_question(self, qid: int):
        body = self.read_json()
        if body is None:
            return
        conn = self.conn()
        try:
            row = self.get_active_question(conn, qid)
            if not row:
                return
            if not self.check_password(row, body.get("password")):
                return self.error_json(403, "wrong_password", "비밀번호가 맞지 않아요.")
            conn.execute("UPDATE questions SET status='deleted', updated_at=? WHERE id=?", (utc_now(), qid))
            conn.commit()
            return self.send_json(200, {"ok": True, "deleted": True, "message": "질문을 삭제했어요."})
        finally:
            conn.close()

    def verify_question_password(self, qid: int):
        body = self.read_json()
        if body is None:
            return
        conn = self.conn()
        try:
            row = self.get_active_question(conn, qid)
            if not row:
                return
            if not self.check_password(row, body.get("password")):
                return self.error_json(403, "wrong_password", "비밀번호가 맞지 않아요.")
            return self.send_json(200, {"ok": True, "unlocked": True})
        finally:
            conn.close()

    # ── 투표 ──
    def vote_question(self, qid: int):
        body = self.read_json()
        if body is None:
            return
        voter = self.voter_header() or valid_voter(body.get("voterId"))
        if not voter:
            return self.error_json(400, "invalid_voter", "투표 식별자를 확인할 수 없어요. 새로고침 후 다시 시도해 주세요.")
        choice = body.get("choice")
        if choice not in ("A", "B"):
            return self.error_json(400, "invalid_choice", "A 또는 B를 선택해 주세요.")
        conn = self.conn()
        try:
            if not self.get_active_question(conn, qid):
                return
            existing = conn.execute(
                "SELECT choice FROM votes WHERE question_id=? AND voter_key=?", (qid, voter)
            ).fetchone()
            if existing:
                return self.send_json(409, {
                    "ok": False, "error": "already_voted", "message": "이미 투표했어요. 결과를 보여드릴게요.",
                    **vote_summary(conn, qid, voter),
                })
            try:
                conn.execute(
                    "INSERT INTO votes (question_id, choice, voter_key, created_at) VALUES (?, ?, ?, ?)",
                    (qid, choice, voter, utc_now()),
                )
                conn.commit()
            except sqlite3.IntegrityError:
                conn.rollback()
                return self.send_json(409, {
                    "ok": False, "error": "already_voted", "message": "이미 투표했어요. 결과를 보여드릴게요.",
                    **vote_summary(conn, qid, voter),
                })
            return self.send_json(201, {
                "ok": True, "added": True, "choice": choice, **vote_summary(conn, qid, voter),
            })
        finally:
            conn.close()

    # ── 댓글 ──
    def create_comment(self, qid: int):
        body = self.read_json()
        if body is None:
            return
        if body.get("website"):
            return self.error_json(400, "spam", "등록할 수 없는 요청이에요.")
        voter = self.voter_header() or valid_voter(body.get("voterId"))
        if not voter:
            return self.error_json(400, "invalid_voter", "참여 식별자를 확인할 수 없어요. 새로고침 후 다시 시도해 주세요.")
        code, data = validate_comment(body)
        if code != "ok":
            return self.error_json(400, code, data)
        ckey = self.client_key(voter)
        conn = self.conn()
        try:
            if not self.get_active_question(conn, qid):
                return
            if not self.check_rate(conn, ckey, "comment", 3, 60):
                return self.error_json(429, "rate_limited", "댓글은 1분에 3개까지 쓸 수 있어요. 잠시 후 다시 시도해 주세요.")
            # Turnstile은 질문 작성(고비용 쓰기)에 적용하고, 1초 참여 댓글은 금칙어·연속 제한·신고로 막는다.
            now = utc_now()
            cur = conn.execute(
                "INSERT INTO comments (question_id, choice, body, author_nick, likes, is_hidden, created_at) VALUES (?, ?, ?, '익명', 0, 0, ?)",
                (qid, data["choice"], data["body"], now),
            )
            self.record_rate(conn, ckey, "comment")
            conn.commit()
            row = conn.execute("SELECT * FROM comments WHERE id=?", (cur.lastrowid,)).fetchone()
            count = conn.execute(
                "SELECT COUNT(*) FROM comments WHERE question_id=? AND is_hidden=0", (qid,)
            ).fetchone()[0]
            return self.send_json(201, {
                "ok": True, "comment": comment_json(row), "commentCount": int(count),
                "message": "이유를 남겼어요!",
            })
        finally:
            conn.close()

    def like_comment(self, cid: int):
        body = self.read_json()
        if body is None:
            return
        voter = self.voter_header() or valid_voter(body.get("voterId"))
        if not voter:
            return self.error_json(400, "invalid_voter", "참여 식별자를 확인할 수 없어요.")
        conn = self.conn()
        try:
            crow = conn.execute(
                "SELECT c.*, q.status AS qstatus FROM comments c JOIN questions q ON q.id=c.question_id WHERE c.id=? AND c.is_hidden=0",
                (cid,),
            ).fetchone()
            if not crow or crow["qstatus"] != "active":
                return self.error_json(404, "not_found", "댓글을 찾을 수 없어요.")
            try:
                conn.execute(
                    "INSERT INTO comment_likes (comment_id, voter_key, created_at) VALUES (?, ?, ?)",
                    (cid, voter, utc_now()),
                )
            except sqlite3.IntegrityError:
                return self.send_json(409, {
                    "ok": False, "error": "already_liked", "message": "이미 공감한 댓글이에요.", "likes": crow["likes"],
                })
            conn.execute("UPDATE comments SET likes = likes + 1 WHERE id=?", (cid,))
            conn.commit()
            likes = conn.execute("SELECT likes FROM comments WHERE id=?", (cid,)).fetchone()["likes"]
            return self.send_json(200, {"ok": True, "likes": int(likes)})
        finally:
            conn.close()

    # ── 최종 후기 ──
    def save_final(self, qid: int):
        body = self.read_json()
        if body is None:
            return
        conn = self.conn()
        try:
            row = self.get_active_question(conn, qid)
            if not row:
                return
            if not self.check_password(row, body.get("password")):
                return self.error_json(403, "wrong_password", "질문자 비밀번호가 맞지 않아요.")
            choice = body.get("choice")
            if choice not in ("A", "B"):
                return self.error_json(400, "validation", "최종 선택을 A 또는 B로 골라 주세요.", fields={"finalChoice": "최종 선택을 골라 주세요."})
            text = clean_memo(body.get("body"), 250)
            if text is None or len(text) < 5:
                return self.error_json(400, "validation", "최종 후기는 5~250자로 적어 주세요.", fields={"finalBody": "최종 후기는 5~250자로 적어 주세요."})
            if text_is_banned(text):
                return self.error_json(400, "banned_word", "광고·비속어·링크는 등록할 수 없어요.")
            now = utc_now()
            conn.execute(
                "INSERT INTO final_reviews (question_id, choice, body, created_at, updated_at) VALUES (?, ?, ?, ?, ?) "
                "ON CONFLICT(question_id) DO UPDATE SET choice=excluded.choice, body=excluded.body, updated_at=excluded.updated_at",
                (qid, choice, text, now, now),
            )
            conn.commit()
            final = final_json(conn.execute("SELECT * FROM final_reviews WHERE question_id=?", (qid,)).fetchone())
            return self.send_json(200, {"ok": True, "finalReview": final, "message": "✅ 최종 후기를 남겼어요!"})
        finally:
            conn.close()

    def delete_final(self, qid: int):
        body = self.read_json()
        if body is None:
            return
        conn = self.conn()
        try:
            row = self.get_active_question(conn, qid)
            if not row:
                return
            if not self.check_password(row, body.get("password")):
                return self.error_json(403, "wrong_password", "질문자 비밀번호가 맞지 않아요.")
            conn.execute("DELETE FROM final_reviews WHERE question_id=?", (qid,))
            conn.commit()
            return self.send_json(200, {"ok": True, "deleted": True, "message": "최종 후기를 삭제했어요."})
        finally:
            conn.close()

    # ── 신고 ──
    def _report(self, qid: int, cid: int | None):
        body = self.read_json()
        if body is None:
            return
        voter = self.voter_header() or valid_voter(body.get("voterId"))
        if not voter:
            return self.error_json(400, "invalid_voter", "참여 식별자를 확인할 수 없어요.")
        reason = body.get("reason")
        if reason not in REASONS:
            return self.error_json(400, "validation", "신고 사유를 골라 주세요.")
        detail = clean_memo(body.get("detail"), 200) or ""
        if len(detail) > 200:
            return self.error_json(400, "validation", "신고 내용은 200자 이하로 적어 주세요.")
        if detail and text_is_banned(detail):
            return self.error_json(400, "banned_word", "광고·비속어·링크는 입력할 수 없어요.")
        ckey = self.client_key(voter)
        conn = self.conn()
        try:
            if not self.get_active_question(conn, qid):
                return
            if cid is not None:
                crow = conn.execute(
                    "SELECT id FROM comments WHERE id=? AND question_id=? AND is_hidden=0", (cid, qid)
                ).fetchone()
                if not crow:
                    return self.error_json(404, "not_found", "댓글을 찾을 수 없어요.")
            if not self.check_rate(conn, ckey, "report", 5, 600):
                return self.error_json(429, "rate_limited", "신고는 10분에 5건까지 접수할 수 있어요.")
            try:
                conn.execute(
                    "INSERT INTO reports (question_id, comment_id, reason, detail, reporter_key, created_at) VALUES (?, ?, ?, ?, ?, ?)",
                    (qid, cid, reason, detail, voter, utc_now()),
                )
            except sqlite3.IntegrityError:
                return self.send_json(409, {"ok": False, "error": "already_reported", "message": "이미 신고한 내용이에요."})
            self.record_rate(conn, ckey, "report")
            conn.commit()
            return self.send_json(201, {"ok": True, "message": "신고를 접수했어요. 검토 후 조치할게요."})
        finally:
            conn.close()

    def report_question(self, qid: int):
        return self._report(qid, None)

    def report_comment(self, cid: int):
        conn = self.conn()
        try:
            row = conn.execute("SELECT question_id FROM comments WHERE id=?", (cid,)).fetchone()
        finally:
            conn.close()
        if not row:
            return self.error_json(404, "not_found", "댓글을 찾을 수 없어요.")
        return self._report(row["question_id"], cid)

    # ── 공유 페이지 (/q/:id) ──
    def serve_share_page(self, qid: int):
        conn = self.conn()
        try:
            q = fetch_question_detail(conn, qid, None)
        finally:
            conn.close()
        if not q:
            return self.send_html(404, "<!doctype html><meta charset='utf-8'><title>질문을 찾을 수 없어요 | 픽! 결정소</title>"
                                 "<body style='font-family:sans-serif;padding:40px;text-align:center'>"
                                 "<h1>질문을 찾을 수 없어요</h1><p><a href='/'>결정소로 돌아가기</a></p></body>")
        title = f"{q['question']} — A vs B | 픽! 결정소"
        desc = (
            f"A {q['optionA']['name']} ({q['optionA']['detail']}) vs "
            f"B {q['optionB']['name']} ({q['optionB']['detail']}) · "
            f"지금 {q['totalVotes']:,}명이 투표했어요. 당신의 한 표를 보태 주세요!"
        )
        canonical = f"{SITE_URL}/q/{qid}"
        target = f"/?q={qid}"
        e = html.escape
        page = f"""<!doctype html>
<html lang="ko"><head>
<meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>{e(title)}</title>
<meta name="description" content="{e(desc)}">
<link rel="canonical" href="{e(canonical)}">
<meta property="og:type" content="website">
<meta property="og:site_name" content="픽! 결정소">
<meta property="og:locale" content="ko_KR">
<meta property="og:title" content="{e(title)}">
<meta property="og:description" content="{e(desc)}">
<meta property="og:url" content="{e(canonical)}">
<meta property="og:image" content="{SITE_URL}/og-image.png">
<meta name="twitter:card" content="summary_large_image">
<meta name="twitter:title" content="{e(title)}">
<meta name="twitter:description" content="{e(desc)}">
<meta name="twitter:image" content="{SITE_URL}/og-image.png">
<meta http-equiv="refresh" content="0;url={e(target)}">
<script>location.replace({json.dumps(target)});</script>
</head><body style="font-family:sans-serif;padding:40px;text-align:center">
<h1>{e(q['question'])}</h1>
<p><a href="{e(target)}">픽! 결정소에서 투표하기 →</a></p>
</body></html>"""
        return self.send_html(200, page)

    def send_html(self, status: int, page: str):
        data = page.encode("utf-8")
        self.send_response(status)
        self.send_header("Content-Type", "text/html; charset=utf-8")
        self.send_header("Content-Length", str(len(data)))
        self.send_header("Cache-Control", "public, max-age=300")
        self.send_header("X-Content-Type-Options", "nosniff")
        self.end_headers()
        self.wfile.write(data)


def create_server(port: int = 8788, db_path: pathlib.Path = DEFAULT_DB, fresh: bool = False,
                  public_dir: pathlib.Path = PUBLIC, turnstile_secret: str | None = None,
                  turnstile_site_key: str | None = None, quiet: bool = True,
                  admin_username: str | None = None, admin_password: str | None = None) -> PickServer:
    init_db(db_path, fresh=fresh)
    handler = functools.partial(Handler, public_dir=str(public_dir))
    server = PickServer(("127.0.0.1", port), handler, db_path, public_dir,
                        turnstile_secret, turnstile_site_key, quiet,
                        admin_username, admin_password)
    return server


def main():
    parser = argparse.ArgumentParser(description="픽! 결정소 로컬 API/정적 서버 (SQLite D1 에뮬레이션)")
    parser.add_argument("--port", type=int, default=8788)
    parser.add_argument("--db", type=pathlib.Path, default=DEFAULT_DB)
    parser.add_argument("--fresh", action="store_true", help="DB를 새로 만들고 schema+seed 적용")
    parser.add_argument("--verbose", action="store_true")
    parser.add_argument("--admin-username", default="", help="관리자 아이디(기본: ADMIN_USERNAME 환경변수)")
    parser.add_argument("--admin-password", default="", help="관리자 비밀번호(기본: ADMIN_PASSWORD 환경변수)")
    args = parser.parse_args()
    server = create_server(args.port, args.db, args.fresh, quiet=not args.verbose,
                           admin_username=args.admin_username, admin_password=args.admin_password)
    print(f"⚖️ 픽! 결정소 local: http://127.0.0.1:{args.port}/  (db={args.db})")
    try:
        server.serve_forever()
    except KeyboardInterrupt:
        print("\nbye")
    finally:
        server.server_close()


if __name__ == "__main__":
    main()
