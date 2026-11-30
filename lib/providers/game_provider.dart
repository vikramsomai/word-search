import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/word_entry.dart';
import '../services/puzzle_generator.dart';
import '../services/storage_service.dart';

class GameProvider extends ChangeNotifier {
  final storage=StorageService();
  Puzzle? puzzle;
  String difficulty='Easy';
  String category='Animals';
  Set<String> foundWords={};
  List<int> selected=[];
  int coins=100, hints=3;
  String? lastFound;
  bool timeMode=false;
  int timeLeft=120;
  bool daily=false;

  Future<void> load() async { coins=await storage.getCoins(); hints=await storage.getHints(); notifyListeners(); }

  void newPuzzle({String? cat,String? diff,bool time=false,bool dailyMode=false}) {
    category=cat??category; difficulty=diff??difficulty; timeMode=time; daily=dailyMode;
    if(dailyMode){ puzzle=PuzzleGenerator.daily(); }
    else { puzzle=PuzzleGenerator.generate(category:category,difficulty:difficulty); }
    foundWords.clear(); selected.clear();
    timeLeft=difficulty=='Easy'?90:difficulty=='Medium'?120:150;
    notifyListeners();
  }

  void selectCell(int idx){
    if(selected.contains(idx)) return;
    selected.add(idx);
    notifyListeners();
  }
  void clearSelection(){ selected.clear(); notifyListeners(); }

  bool checkSelection(){
    final p=puzzle; if(p==null) return false;
    final sel=selected.toSet();
    for(final w in p.words){
      final wset=w.indices.toSet();
      if(wset.length==sel.length && wset.containsAll(sel)){
        foundWords.add(w.word);
        lastFound=w.word;
        HapticFeedback.mediumImpact();
        if(timeMode) timeLeft+=10;
        coins+=5; storage.setCoins(coins);
        selected.clear();
        notifyListeners();
        return true;
      }
    }
    return false;
  }

  Future<void> hint() async {
    if(hints<=0 && coins<10) return;
    if(hints>0){ hints--; } else { coins-=10; }
    await storage.setHints(hints); await storage.setCoins(coins);
    notifyListeners();
  }

  bool get allFound => puzzle!=null && foundWords.length==puzzle!.words.length;
}

