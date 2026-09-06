import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class AppStore extends ChangeNotifier {
  Set<String> favorites = {'bmi','cha2ds2vasc','crcl','pedsfluids','corrna'};
  Map<String,dynamic> patient = {};
  List<Map<String,dynamic>> history = [];
  List<Map<String,dynamic>> doseLog = [];

  Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    final fav = p.getStringList('favorites');
    if(fav!=null) favorites = fav.toSet();
    final pat = p.getString('patient');
    if(pat!=null) try{ patient = Map<String,dynamic>.from(jsonDecode(pat)); }catch(_){}
    final hist = p.getString('history');
    if(hist!=null) try{ history = List<Map<String,dynamic>>.from(jsonDecode(hist)); }catch(_){}
    final dlog = p.getString('doseLog');
    if(dlog!=null) try{ doseLog = List<Map<String,dynamic>>.from(jsonDecode(dlog)); }catch(_){}
    notifyListeners();
  }
  Future<void> _save() async {
    final p = await SharedPreferences.getInstance();
    p.setStringList('favorites', favorites.toList());
    p.setString('patient', jsonEncode(patient));
    p.setString('history', jsonEncode(history.take(50).toList()));
    p.setString('doseLog', jsonEncode(doseLog.take(50).toList()));
  }
  void toggleFavorite(String id){ if(favorites.contains(id)) favorites.remove(id); else favorites.add(id); _save(); notifyListeners(); }
  void setPatient(Map<String,dynamic> v){ patient.addAll(v); _save(); notifyListeners(); }
  void addHistory(Map<String,dynamic> e){ history.insert(0,e); if(history.length>50) history=history.sublist(0,50); _save(); notifyListeners(); }
  void addDoseLog(Map<String,dynamic> e){ doseLog.insert(0,e); if(doseLog.length>50) doseLog=doseLog.sublist(0,50); _save(); notifyListeners(); }
  void clearHistory(){ history.clear(); _save(); notifyListeners(); }
}
