import subprocess
import os

apk_path = "/data/app/~~J3iMD6iPuPQJgeR4NG0dew==/com.mobilegame.wordsearch-onZw6SGrKvDJjt-0m7mWjA==/base.apk"
out_dir = "assets/audio"
os.makedirs(out_dir, exist_ok=True)

audio_mapping = {
    "assets/audio/sound/1.ogg": "note_1.ogg",
    "assets/audio/sound/2.ogg": "note_2.ogg",
    "assets/audio/sound/3.ogg": "note_3.ogg",
    "assets/audio/sound/4.ogg": "note_4.ogg",
    "assets/audio/sound/5.ogg": "note_5.ogg",
    "assets/audio/sound/6.ogg": "note_6.ogg",
    "assets/audio/sound/7.ogg": "note_7.ogg",
    "assets/audio/sound/8.ogg": "note_8.ogg",
    "assets/audio/sound/link_right.ogg": "word_found.ogg",
    "assets/audio/sound/win.ogg": "level_win.ogg",
    "assets/audio/sound/hint.ogg": "hint.ogg",
    "assets/audio/sound/btDown.ogg": "button_tap.ogg",
    "assets/audio/sound/gianCoin.ogg": "coin.ogg",
}

for src, dst in audio_mapping.items():
    dst_path = os.path.join(out_dir, dst)
    cmd = ["adb", "-s", "6PMBUC69USZXKJXS", "shell", f"unzip -p '{apk_path}' '{src}'"]
    result = subprocess.run(cmd, stdout=subprocess.PIPE, stderr=subprocess.PIPE)
    if result.returncode == 0 and len(result.stdout) > 0:
        with open(dst_path, "wb") as f:
            f.write(result.stdout)
        print(f"Extracted {dst} ({len(result.stdout)} bytes)")
    else:
        print(f"Failed to extract {src}: {result.stderr.decode()}")
