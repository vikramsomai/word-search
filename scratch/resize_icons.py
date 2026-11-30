"""
Resize app_icon.png into Android mipmap densities using Python only.
Uses nearest-neighbor scaling to avoid dependencies.
"""
import struct, zlib

def read_png(path):
    with open(path, 'rb') as f:
        data = f.read()
    # Find IHDR chunk
    idx = 8  # skip PNG signature
    w = h = 0
    raw_data = b''
    while idx < len(data):
        length = struct.unpack('>I', data[idx:idx+4])[0]
        chunk_type = data[idx+4:idx+8]
        chunk_data = data[idx+8:idx+8+length]
        if chunk_type == b'IHDR':
            w, h = struct.unpack('>II', chunk_data[:8])
        elif chunk_type == b'IDAT':
            raw_data += chunk_data
        idx += 12 + length
    # Decompress
    raw = zlib.decompress(raw_data)
    # Reconstruct pixels (RGB, filter-byte per row)
    pixels = []
    stride = w * 3 + 1
    for y in range(h):
        row_start = y * stride + 1  # skip filter byte
        for x in range(w):
            off = row_start + x * 3
            pixels.append((raw[off], raw[off+1], raw[off+2], 255))
    return w, h, pixels

def resize_nn(src_pixels, sw, sh, dw, dh):
    out = []
    for y in range(dh):
        for x in range(dw):
            sx = int(x * sw / dw)
            sy = int(y * sh / dh)
            out.append(src_pixels[sy * sw + sx])
    return out

def write_png(path, width, height, pixels):
    def chunk(ct, d):
        c = ct + d
        return struct.pack('>I', len(d)) + c + struct.pack('>I', zlib.crc32(c) & 0xffffffff)
    ihdr = chunk(b'IHDR', struct.pack('>IIBBBBB', width, height, 8, 2, 0, 0, 0))
    raw = bytearray()
    for y in range(height):
        raw.append(0)
        for x in range(width):
            r, g, b, _ = pixels[y * width + x]
            raw.extend([r, g, b])
    idat = chunk(b'IDAT', zlib.compress(bytes(raw), 6))
    iend = chunk(b'IEND', b'')
    with open(path, 'wb') as f:
        f.write(b'\x89PNG\r\n\x1a\n' + ihdr + idat + iend)

import os
sw, sh, pixels = read_png('assets/icons/app_icon.png')

# Android mipmap sizes (ic_launcher.png)
densities = {
    'android/app/src/main/res/mipmap-mdpi':   48,
    'android/app/src/main/res/mipmap-hdpi':   72,
    'android/app/src/main/res/mipmap-xhdpi':  96,
    'android/app/src/main/res/mipmap-xxhdpi': 144,
    'android/app/src/main/res/mipmap-xxxhdpi':192,
}

for folder, size in densities.items():
    os.makedirs(folder, exist_ok=True)
    out_path = f'{folder}/ic_launcher.png'
    resized = resize_nn(pixels, sw, sh, size, size)
    write_png(out_path, size, size, resized)
    print(f'  Written {out_path} ({size}x{size})')

print('Done!')
