"""iOS 설정 앱 스타일의 톱니바퀴 앱 아이콘(1024x1024 PNG) 생성.

2048px에서 그린 뒤 1024px로 다운스케일해 안티앨리어싱을 얻는다.
구성: 은색 세로 그라데이션 배경 + 짙은 회색 동심 이중 기어.
"""
import math
import sys
from PIL import Image, ImageDraw

S = 2048          # 작업 해상도
C = S / 2
OUT = 1024        # 최종 해상도


def vgrad(top, bottom):
    """세로 선형 그라데이션 이미지."""
    strip = Image.new("RGB", (1, S))
    for y in range(S):
        t = y / (S - 1)
        strip.putpixel((0, y), tuple(int(top[i] + (bottom[i] - top[i]) * t) for i in range(3)))
    return strip.resize((S, S))


def gear_mask(n_teeth, tip, root, hole=0, phase=0.0, spt=96):
    """기어 실루엣 마스크. spt = 이빨 하나당 샘플 수."""
    mask = Image.new("L", (S, S), 0)
    d = ImageDraw.Draw(mask)

    def radius(f):
        # 이빨 단면: 뿌리 -> 경사 -> 평평한 끝 -> 경사 -> 뿌리 (짧고 뭉툭하게)
        if f < 0.04:
            return root
        if f < 0.12:
            return root + (tip - root) * (f - 0.04) / 0.08
        if f < 0.42:
            return tip
        if f < 0.50:
            return tip - (tip - root) * (f - 0.42) / 0.08
        return root

    pts = []
    total = n_teeth * spt
    for i in range(total):
        a = 2 * math.pi * (i / total) + phase
        f = (i % spt) / spt
        r = radius(f)
        pts.append((C + r * math.cos(a), C + r * math.sin(a)))
    d.polygon(pts, fill=255)
    if hole:
        d.ellipse([C - hole, C - hole, C + hole, C + hole], fill=0)
    return mask


def punch(mask, r):
    d = ImageDraw.Draw(mask)
    d.ellipse([C - r, C - r, C + r, C + r], fill=0)
    return mask


bg = vgrad((243, 244, 246), (167, 173, 180))
gear_color = vgrad((113, 118, 125), (72, 77, 84))

# 바깥 기어 링: 이빨 48개(짧게), 끝 880 / 뿌리 800, 안쪽 610 펀치
outer = gear_mask(48, 880, 800)
outer = punch(outer, 610)

# 안쪽 기어: 이빨 22개, 끝 532 / 뿌리 464, 중심 구멍 150
inner = gear_mask(22, 532, 464, hole=150, phase=math.pi / 22)

icon = bg.copy()
icon.paste(gear_color, (0, 0), outer)
icon.paste(gear_color, (0, 0), inner)
icon = icon.resize((OUT, OUT), Image.LANCZOS)
icon.save(sys.argv[1], "PNG")
print("saved", sys.argv[1])
