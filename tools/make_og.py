#!/usr/bin/env python3
"""og-image.png (1200x630) — 픽! 결정소 공유 카드 대표 이미지"""
import pathlib
from PIL import Image, ImageDraw, ImageFont

ROOT = pathlib.Path(__file__).resolve().parent.parent
OUT = ROOT / "public" / "og-image.png"
FONT = "/usr/share/fonts/pickle-hwp/NotoSansCJKkr-Regular.ttf"

W, H = 1200, 630
BG = "#fff7e8"
INK = "#221f1a"
YELLOW = "#ffd84d"
CORAL = "#ff5c5c"
BLUE = "#3767ff"
PAPER = "#fffdf8"


def f(size):
    return ImageFont.truetype(FONT, size)


def make_card(title, detail, color, w=330, h=188):
    card = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(card)
    d.rounded_rectangle([6, 8, w - 4, h - 2], radius=30, fill=INK)
    d.rounded_rectangle([0, 0, w - 8, h - 10], radius=30, fill="#ffffff", outline=INK, width=4)
    d.rounded_rectangle([28, 26, 82, 80], radius=17, fill=color, outline=INK, width=4)
    d.text((55, 50), "A" if color == CORAL else "B", font=f(30), fill="#fff", anchor="mm", stroke_width=1, stroke_fill="#fff")
    d.text((100, 33), title, font=f(34), fill=INK, stroke_width=1, stroke_fill=INK)
    d.text((30, 108), detail, font=f(23), fill="#6d6457")
    # bar
    d.rounded_rectangle([30, 148, w - 42, 166], radius=9, fill="#eee5d4")
    fill_w = int((w - 72) * (0.68 if color == CORAL else 0.32))
    d.rounded_rectangle([30, 148, 30 + fill_w, 166], radius=9, fill=color)
    return card


img = Image.new("RGB", (W, H), BG)
d = ImageDraw.Draw(img)

# 도트 배경
for y in range(24, H, 28):
    for x in range(24, W, 28):
        d.ellipse([x, y, x + 2, y + 2], fill="#e4d8c2")

# 장식
d.ellipse([-110, 430, 250, 790], fill="#ffeaa7")
d.ellipse([1010, -120, 1320, 190], fill="#ffd9d2")

# 상단 브랜드
d.rounded_rectangle([60, 44, 122, 106], radius=18, fill=INK)
d.text((91, 75), "⚖", font=f(40), fill=YELLOW, anchor="mm")
d.text((138, 48), "픽! 결정소", font=f(36), fill=INK, stroke_width=2, stroke_fill=INK)
d.text((140, 92), "A vs B, 1초 투표", font=f(19), fill="#6d6457")

# 헤드라인
d.text((62, 142), "고민은 1초,", font=f(86), fill=INK, stroke_width=4, stroke_fill=INK)
# 노란 형광펜 밑줄
d.rounded_rectangle([58, 278, 497, 322], radius=12, fill=YELLOW)
d.text((62, 224), "대신 골라줘!", font=f(88), fill=INK, stroke_width=4, stroke_fill=INK)

d.text((64, 354), "사기 전에, 이직하기 전에, 독립하기 전에 물어보세요.", font=f(25), fill="#6d6457")
d.text((64, 392), "A/B를 누르면 한국인의 선택과 현실 이유가 바로 펼쳐집니다.", font=f(25), fill="#6d6457")

# 오른쪽 A/B 카드
card_a = make_card("일시불 구매", "70만원 · 내 것", CORAL)
card_b = make_card("월 구독", "월 4만원 · AS 포함", BLUE)
card_a = card_a.rotate(3.0, expand=True, resample=Image.BICUBIC)
card_b = card_b.rotate(-3.5, expand=True, resample=Image.BICUBIC)
img.paste(card_a, (718, 118), card_a)
img.paste(card_b, (790, 312), card_b)

# VS 원
d.ellipse([744, 268, 836, 360], fill=YELLOW, outline="#fff", width=6)
d.ellipse([738, 262, 842, 366], outline=INK, width=5)
d.text((790, 311), "VS", font=f(34), fill=INK, anchor="mm", stroke_width=2, stroke_fill=INK)

# 하단 배지 + 주소
x = 64
for label in ["로그인 없이 1초 투표", "집단지성 결정 커뮤니티", "무료"]:
    tw = d.textlength(label, font=f(22))
    d.rounded_rectangle([x, 478, x + tw + 38, 528], radius=25, fill=PAPER, outline=INK, width=3)
    d.text((x + 19, 491), label, font=f(22), fill=INK)
    x += tw + 52

d.rounded_rectangle([0, 566, W, H], fill=INK)
d.text((64, 585), "pick.1yeol.com", font=f(30), fill=YELLOW, stroke_width=1, stroke_fill=YELLOW)
d.text((W - 64, 590), "1초 투표 · 현실 이유 · 최종 선택 후기", font=f(22), fill="#e8e0d1", anchor="ra")

img.save(OUT, optimize=True)
print("wrote", OUT, img.size)
