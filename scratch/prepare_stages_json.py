import json
import os

from generate_stages_data import stages_info

os.makedirs('assets/data', exist_ok=True)

# 1. Write compact JSON for word pools
words_dict = {}
for s in stages_info:
    num, name, emoji, color_hex, words = s
    words_dict[name.lower()] = words

with open('assets/data/stages_100.json', 'w', encoding='utf-8') as f:
    json.dump(words_dict, f, separators=(',', ':'))

print(f"Wrote assets/data/stages_100.json ({os.path.getsize('assets/data/stages_100.json')} bytes)")

# 2. Write ultra-clean lightweight stages_data.dart
code = '''import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class StageData {
  final int stageNumber;
  final String name;
  final String emoji;
  final Color color;

  const StageData(this.stageNumber, this.name, this.emoji, this.color);

  bool get isMilestone => stageNumber % 10 == 0;
}

const List<StageData> all100Stages = [
'''

for s in stages_info:
    num, name, emoji, color_hex, _ = s
    code += f"  StageData({num}, '{name}', '{emoji}', Color({color_hex})),\n"

code += '''];

Map<String, List<String>> _cachedWords = {};

Future<void> loadStageWordsAsset() async {
  if (_cachedWords.isNotEmpty) return;
  try {
    final str = await rootBundle.loadString('assets/data/stages_100.json');
    final Map<String, dynamic> decoded = json.decode(str);
    _cachedWords = decoded.map((k, v) => MapEntry(k, List<String>.from(v)));
  } catch (_) {}
}

List<String>? getWordsForStage(String stageName) {
  return _cachedWords[stageName.toLowerCase()];
}
'''

with open('lib/data/stages_data.dart', 'w', encoding='utf-8') as f:
    f.write(code)

print("Wrote lightweight lib/data/stages_data.dart")
