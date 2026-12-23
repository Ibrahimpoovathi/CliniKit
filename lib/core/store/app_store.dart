import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class AppStore extends ChangeNotifier {
  Set<String> favorites = {'bmi','cha2ds2vasc','crcl','pedsfluids','corrna'};
  Map<String,dynamic> patient = {};
  List<Map<String,dynamic>> history = [];
  List<Map<String,dynamic>> doseLog = [];
  ThemeMode themeMode = ThemeMode.system;
  String searchSort = 'popular'; // popular | name | category

  Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    final fav = p.getStringList('favorites');
    if(fav!=null) favorites = fav.toSet();
    final pat = p.getString('patient');
    if(pat!=null) try{ patient = Map<String,dynamic>.from(jsonDecode(pat)); }catch(_){}
    final hist = p.getString('history');
    if(hist!=null) try{
      final dec = jsonDecode(hist);
      if(dec is List) history = dec.map((e)=> Map<String,dynamic>.from(e as Map)).toList();
    }catch(_){}
    final dlog = p.getString('doseLog');
    if(dlog!=null) try{
      final dec = jsonDecode(dlog);
      if(dec is List) doseLog = dec.map((e)=> Map<String,dynamic>.from(e as Map)).toList();
    }catch(_){}
    final tm = p.getString('themeMode');
    if(tm=='light') themeMode=ThemeMode.light;
    else if(tm=='dark') themeMode=ThemeMode.dark;
    else themeMode=ThemeMode.system;
    final ss = p.getString('searchSort');
    if(ss!=null) searchSort=ss;
    notifyListeners();
  }
  Future<void> _save() async {
    final p = await SharedPreferences.getInstance();
    p.setStringList('favorites', favorites.toList());
    p.setString('patient', jsonEncode(patient));
    p.setString('history', jsonEncode(history.take(50).toList()));
    p.setString('doseLog', jsonEncode(doseLog.take(50).toList()));
    p.setString('themeMode', themeMode==ThemeMode.dark?'dark': themeMode==ThemeMode.light?'light':'system');
    p.setString('searchSort', searchSort);
  }
  void toggleFavorite(String id){ if(favorites.contains(id)) favorites.remove(id); else favorites.add(id); _save(); notifyListeners(); }
  void setPatient(Map<String,dynamic> v){ patient.addAll(v); _save(); notifyListeners(); }
  void addHistory(Map<String,dynamic> e){ history.insert(0,e); if(history.length>50) history=history.sublist(0,50); _save(); notifyListeners(); }
  void addDoseLog(Map<String,dynamic> e){ doseLog.insert(0,e); if(doseLog.length>50) doseLog=doseLog.sublist(0,50); _save(); notifyListeners(); }
  void clearHistory(){ history.clear(); _save(); notifyListeners(); }
  void clearDoseLog(){ doseLog.clear(); _save(); notifyListeners(); }
  void setThemeMode(ThemeMode m){ themeMode=m; _save(); notifyListeners(); }
  void setSearchSort(String v){ searchSort=v; _save(); notifyListeners(); }
  Map<String,int> historyCountByCategory(){
    final map=<String,int>{};
    for(final h in history){ final c=(h['category']??'').toString(); map[c]=(map[c]??0)+1; }
    return map;
  }
  /// Plain-text history for pasting into a message or notes.
  String historySummary(){
    String when(dynamic iso){
      final d=DateTime.tryParse('$iso'); if(d==null) return '';
      String two(int n)=> n.toString().padLeft(2,'0');
      return '${two(d.day)}/${two(d.month)}/${d.year} ${two(d.hour)}:${two(d.minute)}';
    }
    return [
      'CliniKit history',
      if(history.isNotEmpty) ...['', 'Calculations', for(final e in history) '${when(e['createdAt'])}  ${e['calculatorName']}: ${e['primaryValue']} ${e['primaryUnit']??''}'.trimRight()],
      if(doseLog.isNotEmpty) ...['', 'Paediatric doses', for(final e in doseLog) '${when(e['createdAt'])}  ${e['drugName']} (${e['formulation']}): ${e['doseMg']} mg${e['volumeMl']!=null?' = ${e['volumeMl']} mL':''}, ${e['weightKg']} kg'],
    ].join('\n');
  }
}
