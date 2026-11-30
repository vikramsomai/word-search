import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static const _coins='coins', _hints='hints', _completed='completed';
  Future<int> getCoins() async => (await SharedPreferences.getInstance()).getInt(_coins)??100;
  Future<void> setCoins(int v) async => (await SharedPreferences.getInstance()).setInt(_coins,v);
  Future<int> getHints() async => (await SharedPreferences.getInstance()).getInt(_hints)??3;
  Future<void> setHints(int v) async => (await SharedPreferences.getInstance()).setInt(_hints,v);
  Future<Set<String>> getCompleted() async => ((await SharedPreferences.getInstance()).getStringList(_completed)??[]).toSet();
  Future<void> addCompleted(String k) async {
    final p=await SharedPreferences.getInstance();
    final l=p.getStringList(_completed)??[];
    if(!l.contains(k)){ l.add(k); await p.setStringList(_completed,l); }
  }
}

