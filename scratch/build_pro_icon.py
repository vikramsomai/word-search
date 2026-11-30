import os
import math
from PIL import Image, ImageDraw, ImageFont, ImageFilter

def create_game_icon(size=1024):
    # Full bleed background
    img = Image.new("RGBA", (size, size), (0, 0, 0, 255))
    
    # 1. Midnight Blue Celestial Gradient
    for y in range(size):
        t = y / size
        r = int(7 + 14 * t + 8 * math.sin(t * math.pi))
        g = int(14 + 28 * t + 14 * math.sin(t * math.pi))
        b = int(32 + 65 * t + 22 * math.sin(t * math.pi))
        for x in range(size):
            # Center subtle radial glow
            dx = (x - size * 0.45) / (size * 0.5)
            dy = (y - size * 0.40) / (size * 0.5)
            dist_sq = dx * dx + dy * dy
            factor = max(0.0, 1.0 - math.sqrt(dist_sq) * 0.65)
            
            pr = min(255, int(r + 35 * factor))
            pg = min(255, int(g + 55 * factor))
            pb = min(255, int(b + 95 * factor))
            img.putpixel((x, y), (pr, pg, pb, 255))
            
    # Diamond sparkle stars in the corners and background
    def add_star(img_base, cx, cy, r, alpha=230):
        layer = Image.new("RGBA", (size, size), (0, 0, 0, 0))
        d = ImageDraw.Draw(layer)
        pts = [
            (cx, cy - r),
            (cx + r * 0.22, cy - r * 0.22),
            (cx + r, cy),
            (cx + r * 0.22, cy + r * 0.22),
            (cx, cy + r),
            (cx - r * 0.22, cy + r * 0.22),
            (cx - r, cy),
            (cx - r * 0.22, cy - r * 0.22),
        ]
        d.polygon(pts, fill=(255, 255, 255, alpha))
        d.ellipse([cx - r * 0.25, cy - r * 0.25, cx + r * 0.25, cy + r * 0.25], fill=(255, 255, 255, alpha))
        glow = layer.filter(ImageFilter.GaussianBlur(radius=1.8))
        return Image.alpha_composite(Image.alpha_composite(img_base, glow), layer)

    img = add_star(img, 150, 140, 24, 210)
    img = add_star(img, 870, 160, 28, 230)
    img = add_star(img, 140, 870, 22, 190)
    img = add_star(img, 880, 860, 26, 220)
    img = add_star(img, 512, 80, 16, 170)
    img = add_star(img, 220, 230, 12, 140)
    img = add_star(img, 800, 240, 14, 150)

    # 2. Game Board Container
    # Center board inside safe area (~740 width, ~600 height)
    bw = int(size * 0.76)  # 778 px
    bh = int(size * 0.60)  # 614 px
    bx = (size - bw) // 2   # 123 px
    by = int(size * 0.17)  # 174 px
    
    # Board Shadow
    board_shadow = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    bsd = ImageDraw.Draw(board_shadow)
    bsd.rounded_rectangle([bx, by + 16, bx + bw, by + bh + 24], radius=44, fill=(0, 0, 0, 140))
    board_shadow = board_shadow.filter(ImageFilter.GaussianBlur(radius=18))
    img = Image.alpha_composite(img, board_shadow)

    # Board 3D Base & Frame
    board_layer = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    bd = ImageDraw.Draw(board_layer)
    # Bottom 3D bevel / rim
    bd.rounded_rectangle([bx, by + 10, bx + bw, by + bh + 10], radius=40, fill=(18, 30, 56, 255))
    # Outer light container (#DFE6F0)
    bd.rounded_rectangle([bx, by, bx + bw, by + bh], radius=40, fill=(226, 232, 240, 255))
    # Inner face container (#F8FAFC)
    bd.rounded_rectangle([bx + 6, by + 6, bx + bw - 6, by + bh - 6], radius=34, fill=(241, 245, 249, 255), outline=(255, 255, 255, 240), width=3)
    img = Image.alpha_composite(img, board_layer)

    # 3. Tiles Setup
    # 4 columns, 3 rows:
    # Row 0: W - O - R - D  (Word Search solved capsule!)
    # Row 1: S - E - A - R
    # Row 2: C - H - ★ - 💡
    cols = 4
    rows = 3
    pad_x = 24
    pad_y = 22
    
    gw = bw - pad_x * 2
    gh = bh - pad_y * 2
    cell_w = gw // cols
    cell_h = gh // rows
    
    tile_w = int(cell_w * 0.88)
    tile_h = int(cell_h * 0.86)
    
    font_size = int(tile_h * 0.58)
    try:
        font = ImageFont.truetype("C:/Windows/Fonts/arialbd.ttf", font_size)
    except Exception:
        font = ImageFont.load_default()
        
    tiles_layer = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    td = ImageDraw.Draw(tiles_layer)
    
    letters = [
        ['W', 'O', 'R', 'D'],
        ['S', 'E', 'A', 'R'],
        ['C', 'H', '★', '💡'],
    ]
    
    for r in range(rows):
        for c in range(cols):
            cx = bx + pad_x + c * cell_w + cell_w // 2
            cy = by + pad_y + r * cell_h + cell_h // 2
            tx = cx - tile_w // 2
            ty = cy - tile_h // 2
            
            # Tile drop shadow
            td.rounded_rectangle([tx + 2, ty + 4, tx + tile_w + 2, ty + tile_h + 4], radius=18, fill=(190, 202, 218, 150))
            # Tile face - pristine white
            td.rounded_rectangle([tx, ty, tx + tile_w, ty + tile_h], radius=18, fill=(255, 255, 255, 255))
            # Tile 3D bottom edge
            td.rounded_rectangle([tx, ty + tile_h - 6, tx + tile_w, ty + tile_h], radius=6, fill=(218, 226, 237, 255))
            
            # For rows 1 and 2, draw tile content
            if r > 0:
                char = letters[r][c]
                if char == '★':
                    # Golden star icon
                    star_r = int(tile_h * 0.28)
                    pts = []
                    for i in range(10):
                        ang = i * math.pi / 5 - math.pi / 2
                        cur_r = star_r if i % 2 == 0 else star_r * 0.44
                        pts.append((cx + cur_r * math.cos(ang), cy + cur_r * math.sin(ang)))
                    td.polygon(pts, fill=(245, 158, 11, 255))
                    # inner star shine
                    pts_inner = []
                    for i in range(10):
                        ang = i * math.pi / 5 - math.pi / 2
                        cur_r = star_r * 0.65 if i % 2 == 0 else star_r * 0.30
                        pts_inner.append((cx + cur_r * math.cos(ang), cy + cur_r * math.sin(ang)))
                    td.polygon(pts_inner, fill=(252, 211, 77, 255))
                elif char == '💡':
                    # Golden Hint Lightbulb
                    lb_r = int(tile_h * 0.24)
                    td.ellipse([cx - lb_r, cy - lb_r - 4, cx + lb_r, cy + lb_r - 4], fill=(245, 158, 11, 255))
                    td.rectangle([cx - lb_r//2, cy, cx + lb_r//2, cy + lb_r], fill=(217, 119, 6, 255))
                    td.rectangle([cx - lb_r//3, cy + lb_r, cx + lb_r//3, cy + lb_r + 4], fill=(180, 83, 9, 255))
                    # bulb filament shine
                    td.ellipse([cx - lb_r//2, cy - lb_r, cx + lb_r//2, cy], fill=(254, 240, 138, 200))
                else:
                    bbox = font.getbbox(char)
                    tw = bbox[2] - bbox[0]
                    th = bbox[3] - bbox[1]
                    lx = cx - tw // 2 - bbox[0]
                    ly = cy - th // 2 - bbox[1] - 2
                    td.text((lx, ly), char, font=font, fill=(30, 41, 59, 255))
                    
    img = Image.alpha_composite(img, tiles_layer)

    # 4. Solved Capsule over "W - O - R - D" (Row 0)
    cap_x1 = bx + pad_x + cell_w // 2 - tile_w // 2 - 6
    cap_x2 = bx + pad_x + 3 * cell_w + cell_w // 2 + tile_w // 2 + 6
    cap_cy = by + pad_y + cell_h // 2
    cap_h = tile_h + 12
    cap_top = cap_cy - cap_h // 2
    cap_bottom = cap_cy + cap_h // 2
    cap_w = cap_x2 - cap_x1

    # Capsule Shadow
    cap_shadow = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    csd = ImageDraw.Draw(cap_shadow)
    csd.rounded_rectangle([cap_x1, cap_top + 8, cap_x2, cap_bottom + 10], radius=cap_h // 2, fill=(4, 120, 87, 180))
    cap_shadow = cap_shadow.filter(ImageFilter.GaussianBlur(radius=8))
    img = Image.alpha_composite(img, cap_shadow)

    # Capsule Gradient Pill
    cap_img = Image.new("RGBA", (cap_w, cap_h), (0, 0, 0, 0))
    for x_i in range(cap_w):
        t = x_i / cap_w
        # Emerald green gradient: #059669 -> #10B981 -> #34D399
        cr = int(5 + 25 * t)
        cg = int(150 + 55 * t)
        cb = int(100 + 40 * t)
        for y_i in range(cap_h):
            sheen = max(0.0, 1.0 - (y_i / (cap_h * 0.42)))
            sr = min(255, int(cr + 85 * sheen))
            sg = min(255, int(cg + 50 * sheen))
            sb = min(255, int(cb + 50 * sheen))
            cap_img.putpixel((x_i, y_i), (sr, sg, sb, 255))

    cap_mask = Image.new("L", (cap_w, cap_h), 0)
    ImageDraw.Draw(cap_mask).rounded_rectangle([0, 0, cap_w, cap_h], radius=cap_h // 2, fill=255)

    capsule_layer = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    capsule_layer.paste(cap_img, (cap_x1, cap_top), cap_mask)
    cd = ImageDraw.Draw(capsule_layer)
    # Bright rim highlight
    cd.rounded_rectangle([cap_x1, cap_top, cap_x2, cap_bottom], radius=cap_h // 2, outline=(255, 255, 255, 220), width=4)
    img = Image.alpha_composite(img, capsule_layer)

    # 5. Crisp Pure White "W - O - R - D" Letters inside Capsule
    word_layer = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    wd = ImageDraw.Draw(word_layer)
    word = ['W', 'O', 'R', 'D']
    for c in range(4):
        cx = bx + pad_x + c * cell_w + cell_w // 2
        cy = by + pad_y + cell_h // 2
        ch = word[c]
        bbox = font.getbbox(ch)
        tw = bbox[2] - bbox[0]
        th = bbox[3] - bbox[1]
        lx = cx - tw // 2 - bbox[0]
        ly = cy - th // 2 - bbox[1] - 2
        # Subtle dark text shadow for high legibility
        wd.text((lx, ly + 3), ch, font=font, fill=(4, 80, 50, 220))
        # Pure white letter
        wd.text((lx, ly), ch, font=font, fill=(255, 255, 255, 255))
    img = Image.alpha_composite(img, word_layer)

    # 6. Bottom Banner / Ribbon: "WORD SEARCH"
    # Positioned at bottom center inside the safe zone (y: 810 to 920)
    ban_w = int(size * 0.74)
    ban_h = int(size * 0.12)
    ban_x = (size - ban_w) // 2
    ban_y = int(size * 0.81)

    ban_shadow = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    ImageDraw.Draw(ban_shadow).rounded_rectangle([ban_x, ban_y + 8, ban_x + ban_w, ban_y + ban_h + 10], radius=ban_h // 2, fill=(0, 0, 0, 160))
    ban_shadow = ban_shadow.filter(ImageFilter.GaussianBlur(radius=10))
    img = Image.alpha_composite(img, ban_shadow)

    # 3D Emerald Pill Ribbon
    ban_layer = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    bnd = ImageDraw.Draw(ban_layer)
    # Bottom 3D lip
    bnd.rounded_rectangle([ban_x, ban_y + 6, ban_x + ban_w, ban_y + ban_h + 6], radius=ban_h // 2, fill=(4, 120, 87, 255))
    # Main face
    bnd.rounded_rectangle([ban_x, ban_y, ban_x + ban_w, ban_y + ban_h], radius=ban_h // 2, fill=(16, 185, 129, 255), outline=(255, 255, 255, 240), width=4)
    # Glossy top highlight
    bnd.rounded_rectangle([ban_x + 6, ban_y + 4, ban_x + ban_w - 6, ban_y + ban_h // 2], radius=ban_h // 2, fill=(255, 255, 255, 65))

    title_font_size = int(ban_h * 0.52)
    try:
        title_font = ImageFont.truetype("C:/Windows/Fonts/arialbd.ttf", title_font_size)
    except Exception:
        title_font = font
    title_text = "WORD SEARCH"
    tbbox = title_font.getbbox(title_text)
    ttw = tbbox[2] - tbbox[0]
    tth = tbbox[3] - tbbox[1]
    tx = ban_x + (ban_w - ttw) // 2 - tbbox[0]
    ty = ban_y + (ban_h - tth) // 2 - tbbox[1] - 3

    bnd.text((tx, ty + 3), title_text, font=title_font, fill=(4, 80, 50, 240))
    bnd.text((tx, ty), title_text, font=title_font, fill=(255, 255, 255, 255))
    img = Image.alpha_composite(img, ban_layer)

    # 7. Circular Magnifying Glass badge on board corner (overlapping board edge)
    badge_x = bx + bw - 20
    badge_y = by + bh - 20
    badge_r = 62

    bdg_shadow = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    ImageDraw.Draw(bdg_shadow).ellipse([badge_x - badge_r, badge_y - badge_r + 6, badge_x + badge_r, badge_y + badge_r + 8], fill=(0, 0, 0, 150))
    bdg_shadow = bdg_shadow.filter(ImageFilter.GaussianBlur(radius=8))
    img = Image.alpha_composite(img, bdg_shadow)

    bdg_layer = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    bdg = ImageDraw.Draw(bdg_layer)
    bdg.ellipse([badge_x - badge_r, badge_y - badge_r, badge_x + badge_r, badge_y + badge_r], fill=(245, 158, 11, 255), outline=(254, 243, 199, 255), width=5)
    bdg.ellipse([badge_x - badge_r + 6, badge_y - badge_r + 6, badge_x + badge_r - 6, badge_y + badge_r - 6], outline=(251, 191, 36, 255), width=2)
    
    # Magnifying glass inside badge
    mx = badge_x - 5
    my = badge_y - 5
    mr = 24
    bdg.ellipse([mx - mr, my - mr, mx + mr, my + mr], outline=(255, 255, 255, 255), width=6)
    bdg.ellipse([mx - mr + 4, my - mr + 4, mx + mr - 4, my + mr - 4], fill=(254, 240, 138, 140))
    hx1 = mx + int(mr * 0.70)
    hy1 = my + int(mr * 0.70)
    hx2 = hx1 + 18
    hy2 = hy1 + 18
    bdg.line([hx1, hy1, hx2, hy2], fill=(255, 255, 255, 255), width=7)
    img = Image.alpha_composite(img, bdg_layer)
    img = add_star(img, badge_x - badge_r + 8, badge_y - badge_r + 8, 14, 255)

    return img

def export_all_densities():
    master = create_game_icon(1024)
    # Save master
    os.makedirs("assets/icons", exist_ok=True)
    master.save("assets/icons/app_icon.png", "PNG")
    master.save("scratch/master_icon.png", "PNG")
    print("Master 1024x1024 icon saved.")
    
    # Android densities:
    densities = {
        "mipmap-mdpi": 48,
        "mipmap-hdpi": 72,
        "mipmap-xhdpi": 96,
        "mipmap-xxhdpi": 144,
        "mipmap-xxxhdpi": 192,
    }
    
    base_res = "android/app/src/main/res"
    for folder, dim in densities.items():
        target_dir = os.path.join(base_res, folder)
        os.makedirs(target_dir, exist_ok=True)
        # Resample with high quality Lanczos
        resized = master.resize((dim, dim), Image.Resampling.LANCZOS)
        out_path = os.path.join(target_dir, "ic_launcher.png")
        resized.save(out_path, "PNG")
        print(f"Saved {out_path} ({dim}x{dim})")

    # Round launcher icons for circular launchers
    round_mask = Image.new("L", (1024, 1024), 0)
    ImageDraw.Draw(round_mask).ellipse([0, 0, 1024, 1024], fill=255)
    round_master = Image.composite(master, Image.new("RGBA", (1024, 1024), (0, 0, 0, 0)), round_mask)
    
    for folder, dim in densities.items():
        target_dir = os.path.join(base_res, folder)
        round_resized = round_master.resize((dim, dim), Image.Resampling.LANCZOS)
        round_out = os.path.join(target_dir, "ic_launcher_round.png")
        round_resized.save(round_out, "PNG")

    print("All mipmap densities exported successfully!")

if __name__ == "__main__":
    export_all_densities()
