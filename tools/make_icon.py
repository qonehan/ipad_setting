"""iOS 설정 앱 스타일의 톱니바퀴 앱 아이콘(1024x1024 PNG) 생성.

img/IMG_0250.jpg 기준: 은색 그라데이션 배경 위에
스포크(바퀴살) 휠 구조의 큰 기어(중앙 아래쪽) + 왼쪽 위에 겹친 작은 기어.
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


bg = vgrad((238, 240, 243), (172, 178, 185))
gear_color = vgrad((100, 105, 112), (68, 73, 80))

icon = bg.copy()

# 작은 기어 (왼쪽 위, 뒤에 깔림): 이빨 20, 스포크 5
small = gear_mask(548, 512, 20, 460, 404, 300, 118, 44, 5, 96,
                  phase=math.pi / 20)
icon.paste(gear_color, (0, 0), small)

# 큰 기어가 작은 기어와 분리되어 보이도록 배경색 후광을 먼저 깔기
halo = gear_mask(1160, 1200, 30, 820 + 26, 748 + 26, 0, 0, 0, 0, 0,
                 margin=26)
icon.paste(bg, (0, 0), halo)

# 큰 기어 (중앙 아래-오른쪽): 이빨 30, 스포크 6
big = gear_mask(1160, 1200, 30, 820, 748, 560, 190, 66, 6, 150,
                phase=math.pi / 6)
icon.paste(gear_color, (0, 0), big)

icon = icon.resize((OUT, OUT), Image.LANCZOS)
icon.save(sys.argv[1], "PNG")
print("saved", sys.argv[1])
