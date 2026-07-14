"""iOS 설정 앱 스타일의 톱니바퀴 앱 아이콘(1024x1024 PNG) 생성.

img/IMG_0250.jpg(6배 확대 판독) 기준 — 실제 iOS 설정 아이콘 구조:
은색 배경 위에 차콜색 '동심원' 기어 2개(바깥 큰 링 + 안쪽 작은 기어),
그 사이 은색 틈, 그리고 밝은 Y자형 스포크 3개 + 중심 허브.
2048px에서 그린 뒤 1024px로 다운스케일해 안티앨리어싱을 얻는다.
"""
import math
import sys
from PIL import Image, ImageDraw

S = 2048          # 작업 해상도
OUT = 1024        # 최종 해상도


def vgrad(top, bottom):
    """세로 선형 그라데이션 이미지."""
    strip = Image.new("RGB", (1, S))
    for y in range(S):
        t = y / (S - 1)
        strip.putpixel((0, y), tuple(int(top[i] + (bottom[i] - top[i]) * t) for i in range(3)))
    return strip.resize((S, S))


def gear_silhouette(draw, cx, cy, n_teeth, tip, root, phase=0.0, spt=96, fill=255):
    """이빨이 있는 기어 외곽 실루엣(중심까지 채움)을 그린다."""

    def radius(f):
        if f < 0.06:
            return root
        if f < 0.16:
            return root + (tip - root) * (f - 0.06) / 0.10
        if f < 0.40:
            return tip
        if f < 0.50:
            return tip - (tip - root) * (f - 0.40) / 0.10
        return root

    pts = []
    total = n_teeth * spt
    for i in range(total):
        a = 2 * math.pi * (i / total) + phase
        f = (i % spt) / spt
        r = radius(f)
        pts.append((cx + r * math.cos(a), cy + r * math.sin(a)))
    draw.polygon(pts, fill=fill)


def gear_mask(cx, cy, n_teeth, tip, root, ring_inner, hub, hole, n_spokes,
              spoke_width, phase=0.0, margin=0):
    """스포크 휠 구조의 기어 마스크.

    margin > 0 이면 전체 실루엣을 margin 만큼 키운 단순 실루엣만 반환
    (뒤에 있는 기어와 분리되어 보이게 하는 배경색 후광용).
    """
    mask = Image.new("L", (S, S), 0)
    d = ImageDraw.Draw(mask)

    if margin > 0:
        # 매끈한 원형 후광: 큰 기어 주변을 균일한 간격으로 비워 뒤 기어와 분리
        r = tip + margin
        d.ellipse([cx - r, cy - r, cx + r, cy + r], fill=255)
        return mask

    # 1) 이빨 포함 전체 실루엣
    gear_silhouette(d, cx, cy, n_teeth, tip, root, phase)
    # 2) 링 안쪽을 비워 스포크 창 영역 확보
    d.ellipse([cx - ring_inner, cy - ring_inner, cx + ring_inner, cy + ring_inner], fill=0)
    # 3) 허브(중심 원)
    d.ellipse([cx - hub, cy - hub, cx + hub, cy + hub], fill=255)
    # 4) 스포크(바퀴살): 중심에서 링까지 굵은 선
    for k in range(n_spokes):
        a = 2 * math.pi * k / n_spokes + phase
        x2 = cx + ring_inner * 1.05 * math.cos(a)
        y2 = cy + ring_inner * 1.05 * math.sin(a)
        d.line([cx, cy, x2, y2], fill=255, width=int(spoke_width))
    # 5) 중심 구멍
    d.ellipse([cx - hole, cy - hole, cx + hole, cy + hole], fill=0)
    return mask


bg = vgrad((231, 233, 236), (197, 201, 206))
gear_color = vgrad((58, 61, 66), (42, 45, 50))

icon = bg.copy()
C = S // 2

mask = Image.new("L", (S, S), 0)
d = ImageDraw.Draw(mask)

# 1) 바깥 큰 기어: 가는 이빨 52개, 중심까지 채운 뒤
gear_silhouette(d, C, C, 52, 830, 762)
# 2) 안쪽을 비워 두꺼운 링만 남김 (642 안쪽은 은색 틈)
d.ellipse([C - 642, C - 642, C + 642, C + 642], fill=0)
# 3) 안쪽 작은 기어: 가는 이빨 36개 (동심원)
gear_silhouette(d, C, C, 36, 600, 548, phase=math.pi / 36)
# 4) 밝은 Y자 스포크 3개: 중심에서 바깥 링 안쪽 가장자리까지 배경색으로 파냄
for deg in (-75, 45, 165):
    a = math.radians(deg)
    d.line([C, C, C + 640 * math.cos(a), C + 640 * math.sin(a)], fill=0, width=72)
# 5) 중심 허브(밝게) + 그 안의 작은 핀(어둡게)
d.ellipse([C - 64, C - 64, C + 64, C + 64], fill=0)
d.ellipse([C - 18, C - 18, C + 18, C + 18], fill=255)

icon.paste(gear_color, (0, 0), mask)

icon = icon.resize((OUT, OUT), Image.LANCZOS)
icon.save(sys.argv[1], "PNG")
print("saved", sys.argv[1])
