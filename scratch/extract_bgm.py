import subprocess
import os

apk_path = '/data/app/~~J3iMD6iPuPQJgeR4NG0dew==/com.mobilegame.wordsearch-onZw6SGrKvDJjt-0m7mWjA==/base.apk'
out_dir = 'assets/audio'
os.makedirs(out_dir, exist_ok=True)

extract_map = {
    'assets/audio/music/game_Bgm.ogg': 'game_bgm.ogg',
    'assets/audio/music/bgm_night.ogg': 'bgm_night.ogg',
    'assets/audio/sound/link_wrong.ogg': 'link_wrong.ogg',
    'assets/audio/sound/collectIntoDict.ogg': 'collect_dict.ogg',
    'assets/audio/sound/button_open.ogg': 'dialog_open.ogg',
    'assets/audio/sound/button_close.ogg': 'dialog_close.ogg',
}

for src, dst in extract_map.items():
    dst_path = os.path.join(out_dir, dst)
    cmd = ['adb', '-s', '6PMBUC69USZXKJXS', 'shell', f'unzip -p "{apk_path}" "{src}"']
    res = subprocess.run(cmd, stdout=subprocess.PIPE, stderr=subprocess.PIPE)
    if res.returncode == 0 and len(res.stdout) > 0:
        with open(dst_path, 'wb') as f:
            f.write(res.stdout)
        print(f'Extracted {dst} ({len(res.stdout)} bytes)')
    else:
        print(f'Failed {src}: {res.stderr.decode()}')
