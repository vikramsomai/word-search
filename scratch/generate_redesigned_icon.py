import os
import math
from PIL import Image, ImageDraw, ImageFont, ImageFilter

def create_redesigned_icon(size=1024):
    img = Image.new('RGBA', (size, size), (0, 0, 0, 255))
    
    # 1. Background: Deep Royal Sapphire to Midnight Gradient
    for y in range(size):
        ty = y / size
        for x in range(size):
            tx = x / size
            # Distance from center-top glow (512, 350)
            dx = (x - size * 0.5) / (size * 0.6)
            dy = (y - size * 0.35) / (size * 0.6)
            dist = math.sqrt(dx * dx + dy * dy)
            glow = max(0.0, 1.0 - dist * 0.8)
            
            # Base gradient: #0F172A (bottom) to #1E40AF (top)
            r = int(12 * (1 - ty) + 20 * ty + 30 * glow)
            g = int(24 * (1 - ty) + 60 * ty + 70 * glow)
            b = int(60 * (1 - ty) + 160 * ty + 100 * glow)
            
            img.putpixel((x, y), (min(255, r), min(255, g), min(255, b), 255))
            
    # Draw faint decorative word search matrix grid in the background
    grid_layer = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    gd = ImageDraw.Draw(grid_layer)
    spacing = 80
    for gx in range(0, size, spacing):
        gd.line([(gx, 0), (gx, size)], fill=(255, 255, 255, 12), width=2)
    for gy in range(0, size, spacing):
        gd.line([(0, gy), (size, gy)], fill=(255, 255, 255, 12), width=2)
    img = Image.alpha_composite(img, grid_layer)
    
    # Helper to draw diamond starbursts
    def add_starburst(base, cx, cy, radius, alpha=240, color=(255, 255, 255)):
        s_layer = Image.new('RGBA', (size, size), (0, 0, 0, 0))
        sd = ImageDraw.Draw(s_layer)
        pts = [
            (cx, cy - radius),
            (cx + radius * 0.22, cy - radius * 0.22),
            (cx + radius, cy),
            (cx + radius * 0.22, cy + radius * 0.22),
            (cx, cy + radius),
            (cx - radius * 0.22, cy + radius * 0.22),
            (cx - radius, cy),
            (cx - radius * 0.22, cy - radius * 0.22),
        ]
        sd.polygon(pts, fill=(color[0], color[1], color[2], alpha))
        sd.ellipse([cx - radius * 0.3, cy - radius * 0.3, cx + radius * 0.3, cy + radius * 0.3],
                   fill=(255, 255, 255, alpha))
        glow = s_layer.filter(ImageFilter.GaussianBlur(radius=2.5))
        return Image.alpha_composite(Image.alpha_composite(base, glow), s_layer)

    img = add_starburst(img, 150, 150, 32, 230)
    img = add_starburst(img, 874, 160, 36, 250, (255, 240, 180))
    img = add_starburst(img, 140, 870, 28, 200)
    img = add_starburst(img, 512, 70, 20, 180)
    img = add_starburst(img, 880, 860, 30, 220)

    # 2. Game Board Base (660 x 660 px, centered at 512, 490)
    bw = 680
    bh = 680
    bx = (size - bw) // 2  # 172
    by = 150               # 150 to 830
    
    # Board Drop Shadow
    b_shadow = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    ImageDraw.Draw(b_shadow).rounded_rectangle(
        [bx - 4, by + 16, bx + bw + 4, by + bh + 32],
        radius=52,
        fill=(0, 0, 0, 175)
    )
    b_shadow = b_shadow.filter(ImageFilter.GaussianBlur(radius=26))
    img = Image.alpha_composite(img, b_shadow)
    
    # Board Frame & Surface
    b_layer = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    bd = ImageDraw.Draw(b_layer)
    # 3D lower lip (darker metallic blue-slate)
    bd.rounded_rectangle([bx, by + 12, bx + bw, by + bh + 14], radius=48, fill=(15, 23, 42, 255))
    # Outer light bevel (#CBD5E1)
    bd.rounded_rectangle([bx, by, bx + bw, by + bh], radius=48, fill=(226, 232, 240, 255))
    # Inner face gradient (#F8FAFC to #EDF2F7)
    bd.rounded_rectangle([bx + 8, by + 8, bx + bw - 8, by + bh - 8], radius=40, fill=(241, 245, 249, 255), outline=(255, 255, 255, 220), width=4)
    img = Image.alpha_composite(img, b_layer)

    # 3. 4x4 Tiles Matrix Setup
    # Row 0: W - O - R - D  (Highlight Capsule!)
    # Row 1: S - E - A - R
    # Row 2: C - H - I - N
    # Row 3: G - A - M - E
    cols = 4
    rows = 4
    pad = 28
    grid_w = bw - pad * 2
    grid_h = bh - pad * 2
    cell_w = grid_w // cols
    cell_h = grid_h // rows
    
    tile_w = int(cell_w * 0.88)
    tile_h = int(cell_h * 0.88)
    
    matrix = [
        ['W', 'O', 'R', 'D'],
        ['S', 'E', 'A', 'R'],
        ['C', 'H', 'I', 'N'],
        ['G', 'A', 'M', 'E']
    ]
    
    # 4. First draw Unhighlighted Tiles (Rows 1, 2, 3)
    tiles_layer = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    td = ImageDraw.Draw(tiles_layer)
    
    try:
        letter_font = ImageFont.truetype('C:/Windows/Fonts/segoeuib.ttf', int(tile_h * 0.62))
    except Exception:
        letter_font = ImageFont.load_default()
        
    for r in range(1, rows):
        for c in range(cols):
            cx = bx + pad + c * cell_w + cell_w // 2
            cy = by + pad + r * cell_h + cell_h // 2
            tx = cx - tile_w // 2
            ty = cy - tile_h // 2
            
            # Tile shadow
            td.rounded_rectangle([tx + 2, ty + 6, tx + tile_w + 2, ty + tile_h + 8], radius=22, fill=(180, 195, 215, 140))
            # 3D bottom bevel
            td.rounded_rectangle([tx, ty + 5, tx + tile_w, ty + tile_h + 5], radius=20, fill=(203, 213, 225, 255))
            # Tile face
            td.rounded_rectangle([tx, ty, tx + tile_w, ty + tile_h], radius=20, fill=(255, 255, 255, 255))
            # Top subtle specular edge
            td.rounded_rectangle([tx + 2, ty + 2, tx + tile_w - 2, ty + int(tile_h * 0.45)], radius=18, fill=(255, 255, 255, 80))
            
            # Letter
            char = matrix[r][c]
            bbox = letter_font.getbbox(char)
            cw = bbox[2] - bbox[0]
            ch = bbox[3] - bbox[1]
            lx = cx - cw // 2 - bbox[0]
            ly = cy - ch // 2 - bbox[1] - 2
            td.text((lx, ly), char, font=letter_font, fill=(30, 41, 59, 255))

    img = Image.alpha_composite(img, tiles_layer)

    # 5. Row 0: Vibrant Solved Capsule for [W O R D]
    cap_x1 = bx + pad + 4
    cap_y1 = by + pad + 4
    cap_x2 = bx + bw - pad - 4
    cap_y2 = by + pad + cell_h - 4
    cap_rad = (cap_y2 - cap_y1) // 2
    
    # Outer Glow for the Solved Capsule
    cap_glow = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    ImageDraw.Draw(cap_glow).rounded_rectangle(
        [cap_x1 - 8, cap_y1 - 6, cap_x2 + 8, cap_y2 + 10],
        radius=cap_rad + 6,
        fill=(255, 145, 0, 160)
    )
    cap_glow = cap_glow.filter(ImageFilter.GaussianBlur(radius=18))
    img = Image.alpha_composite(img, cap_glow)

    # Capsule 3D Body
    cap_layer = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    cd = ImageDraw.Draw(cap_layer)
    # 3D bottom bevel (Deep burnt amber #E65100)
    cd.rounded_rectangle([cap_x1, cap_y1 + 8, cap_x2, cap_y2 + 8], radius=cap_rad, fill=(230, 81, 0, 255))
    # Main vibrant face: Sunset Gold #FF9800 to #FFB300
    cd.rounded_rectangle([cap_x1, cap_y1, cap_x2, cap_y2], radius=cap_rad, fill=(255, 152, 0, 255), outline=(255, 243, 224, 255), width=4)
    # Glossy top reflection curve
    cd.rounded_rectangle([cap_x1 + 6, cap_y1 + 4, cap_x2 - 6, cap_y1 + (cap_y2 - cap_y1) // 2], radius=cap_rad // 2, fill=(255, 255, 255, 90))
    img = Image.alpha_composite(img, cap_layer)

    # Highlighted individual tiles inside capsule (W O R D)
    w_layer = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    wd = ImageDraw.Draw(w_layer)
    for c in range(cols):
        cx = bx + pad + c * cell_w + cell_w // 2
        cy = by + pad + cell_h // 2
        tx = cx - tile_w // 2
        ty = cy - tile_h // 2
        
        # Subtle tile separation pill inside the capsule
        wd.rounded_rectangle([tx + 4, ty + 6, tx + tile_w - 4, ty + tile_h - 2], radius=18, fill=(255, 255, 255, 45))
        
        char = matrix[0][c]
        bbox = letter_font.getbbox(char)
        cw = bbox[2] - bbox[0]
        ch = bbox[3] - bbox[1]
        lx = cx - cw // 2 - bbox[0]
        ly = cy - ch // 2 - bbox[1] - 3
        
        # Letter 3D drop shadow
        wd.text((lx + 2, ly + 4), char, font=letter_font, fill=(191, 54, 12, 255))
        # Pure crisp white letter
        wd.text((lx, ly), char, font=letter_font, fill=(255, 255, 255, 255))

    img = Image.alpha_composite(img, w_layer)
    # Sparkle on the 'D' of WORD
    img = add_starburst(img, cap_x2 - 14, cap_y1 + 10, 16, 255, (255, 255, 255))

    # 6. Magnificent 3D Golden Magnifying Glass resting on bottom right
    # Center of lens: (740, 720)
    mx = 746
    my = 730
    mr = 120
    
    # Glass Shadow
    mg_shadow = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    ImageDraw.Draw(mg_shadow).ellipse([mx - mr - 4, my - mr + 16, mx + mr + 4, my + mr + 24], fill=(0, 0, 0, 160))
    # Handle shadow extending down-right
    ImageDraw.Draw(mg_shadow).line([(mx + 80, my + 80), (mx + 175, my + 175)], fill=(0, 0, 0, 160), width=44)
    mg_shadow = mg_shadow.filter(ImageFilter.GaussianBlur(radius=16))
    img = Image.alpha_composite(img, mg_shadow)

    # Magnifying Glass Handle
    h_layer = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    hd = ImageDraw.Draw(h_layer)
    # Connector
    hx1 = mx + int(mr * 0.68)
    hy1 = my + int(mr * 0.68)
    hx2 = hx1 + 84
    hy2 = hy1 + 84
    # Golden ring root
    hd.line([(hx1 - 4, hy1 - 4), (hx1 + 16, hy1 + 16)], fill=(255, 179, 0, 255), width=28)
    # Dark amber grip with glossy highlights
    hd.line([(hx1 + 12, hy1 + 12), (hx2, hy2)], fill=(120, 53, 15, 255), width=24)
    hd.line([(hx1 + 12, hy1 + 10), (hx2 - 2, hy2 - 4)], fill=(217, 119, 6, 255), width=18)
    hd.line([(hx1 + 16, hy1 + 14), (hx2 - 4, hy2 - 6)], fill=(251, 191, 36, 180), width=8)
    # Handle end cap (Golden sphere)
    hd.ellipse([hx2 - 12, hy2 - 12, hx2 + 16, hy2 + 16], fill=(255, 193, 7, 255), outline=(255, 248, 225, 255), width=3)
    img = Image.alpha_composite(img, h_layer)

    # Magnifying Glass Golden Rim & Lens
    lens_layer = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    ld = ImageDraw.Draw(lens_layer)
    # Outer 3D bevel (dark gold #C77700)
    ld.ellipse([mx - mr, my - mr + 6, mx + mr, my + mr + 6], fill=(199, 119, 0, 255))
    # Golden Ring (#FFC107 to #FFE082)
    ld.ellipse([mx - mr, my - mr, mx + mr, my + mr], fill=(255, 193, 7, 255), outline=(255, 253, 231, 255), width=6)
    # Inner gold step
    ld.ellipse([mx - mr + 8, my - mr + 8, mx + mr - 8, my + mr - 8], fill=(255, 160, 0, 255))
    
    # Crystal Lens Glass (translucent cyan-white #E0F7FA)
    lr = mr - 16
    ld.ellipse([mx - lr, my - lr, mx + lr, my + lr], fill=(224, 247, 250, 110), outline=(255, 255, 255, 220), width=4)
    # Lens curved glare reflection
    ld.arc([mx - lr + 10, my - lr + 10, mx + lr - 10, my + lr - 10], start=190, end=300, fill=(255, 255, 255, 240), width=12)
    img = Image.alpha_composite(img, lens_layer)

    # Big brilliant sparkle star on top-left of magnifying lens rim
    img = add_starburst(img, mx - int(mr * 0.72), my - int(mr * 0.72), 26, 255, (255, 255, 255))

    return img

if __name__ == '__main__':
    print('Generating redesigned master icon...')
    master = create_redesigned_icon(1024)
    os.makedirs('scratch', exist_ok=True)
    master.save('scratch/redesigned_master.png', 'PNG')
    print('Saved scratch/redesigned_master.png')
