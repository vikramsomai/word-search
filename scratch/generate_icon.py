"""
Generate a simple Word Search app icon using Python built-in modules.
Creates a 1024x1024 PNG with colorful letter tiles on a gradient background.
"""
import struct
import zlib
import math

def make_png(width, height, pixels):
    """
    pixels: flat list of (R, G, B, A) tuples, row by row top-to-bottom
    """
    def write_chunk(chunk_type, data):
        c = chunk_type + data
        return struct.pack('>I', len(data)) + c + struct.pack('>I', zlib.crc32(c) & 0xffffffff)

    # IHDR
    ihdr_data = struct.pack('>IIBBBBB', width, height, 8, 2, 0, 0, 0)
    ihdr = write_chunk(b'IHDR', ihdr_data)

    # IDAT - build raw scanlines
    raw = bytearray()
    for y in range(height):
        raw.append(0)  # filter type None
        for x in range(width):
            r, g, b, a = pixels[y * width + x]
            raw.extend([r, g, b])

    compressed = zlib.compress(bytes(raw), 9)
    idat = write_chunk(b'IDAT', compressed)

    # IEND
    iend = write_chunk(b'IEND', b'')

    return b'\x89PNG\r\n\x1a\n' + ihdr + idat + iend


def lerp_color(c1, c2, t):
    return tuple(int(c1[i] + (c2[i] - c1[i]) * t) for i in range(3))


def draw_rounded_rect(pixels, w, h, x, y, bw, bh, radius, color):
    for py in range(y, y + bh):
        for px in range(x, x + bw):
            if 0 <= px < w and 0 <= py < h:
                dx = max(x + radius - px, px - (x + bw - radius - 1), 0)
                dy = max(y + radius - py, py - (y + bh - radius - 1), 0)
                if dx * dx + dy * dy <= radius * radius:
                    r, g, b, _ = color
                    pixels[py * w + px] = (r, g, b, 255)


SIZE = 512
pixels = [(0, 0, 0, 0)] * (SIZE * SIZE)

# Background gradient: deep blue -> purple
for y in range(SIZE):
    for x in range(SIZE):
        t = (x + y) / (SIZE * 2)
        c = lerp_color((30, 58, 138), (99, 102, 241), t)
        pixels[y * SIZE + x] = (*c, 255)

# Draw 4 letter tiles in a 2x2 arrangement
letters = [
    ('W', (59, 130, 246)),   # Blue
    ('O', (16, 185, 129)),   # Green
    ('R', (245, 158, 11)),   # Amber
    ('D', (239, 68, 68)),    # Red
]

tile_size = 170
tile_gap = 16
grid_w = tile_size * 2 + tile_gap
grid_h = tile_size * 2 + tile_gap
start_x = (SIZE - grid_w) // 2
start_y = (SIZE - grid_h) // 2 - 20

for i, (letter, color) in enumerate(letters):
    row = i // 2
    col = i % 2
    tx = start_x + col * (tile_size + tile_gap)
    ty = start_y + row * (tile_size + tile_gap)

    # Tile shadow
    draw_rounded_rect(pixels, SIZE, SIZE, tx + 4, ty + 6, tile_size, tile_size, 24,
                      (0, 0, 0, 80))

    # Tile background (white)
    draw_rounded_rect(pixels, SIZE, SIZE, tx, ty, tile_size, tile_size, 24,
                      (255, 255, 255, 255))

    # Colored inner tile (lighter tint)
    tint = tuple(min(255, c + 180) for c in color)
    draw_rounded_rect(pixels, SIZE, SIZE, tx + 8, ty + 8, tile_size - 16, tile_size - 16, 18,
                      (*tint, 255))

    # Center of tile for letter
    cx = tx + tile_size // 2
    cy = ty + tile_size // 2

# Magnifying glass circle overlay at bottom right
cx_mag, cy_mag = SIZE - 110, SIZE - 95
r_outer = 60
r_inner = 44
for py in range(cy_mag - r_outer - 10, cy_mag + r_outer + 10):
    for px in range(cx_mag - r_outer - 10, cx_mag + r_outer + 10):
        if 0 <= px < SIZE and 0 <= py < SIZE:
            dist = math.sqrt((px - cx_mag)**2 + (py - cy_mag)**2)
            if r_inner <= dist <= r_outer:
                pixels[py * SIZE + px] = (255, 255, 255, 255)
            elif dist < r_inner:
                # inside lens: lighter tint
                t = dist / r_inner
                c = lerp_color((200, 220, 255), (220, 235, 255), t)
                pixels[py * SIZE + px] = (*c, 255)
# Handle bar
for t_i in range(50):
    t = t_i / 50
    px = int(cx_mag + r_outer * 0.65 + t * 32)
    py = int(cy_mag + r_outer * 0.65 + t * 32)
    for dx in range(-8, 9):
        for dy in range(-8, 9):
            dist = math.sqrt(dx**2 + dy**2)
            if dist <= 8 and 0 <= px + dx < SIZE and 0 <= py + dy < SIZE:
                pixels[(py + dy) * SIZE + (px + dx)] = (255, 255, 255, 255)

png_data = make_png(SIZE, SIZE, pixels)

with open('assets/icons/app_icon.png', 'wb') as f:
    f.write(png_data)

print(f"Generated app_icon.png ({SIZE}x{SIZE}, {len(png_data)} bytes)")
