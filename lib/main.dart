import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/store/app_store.dart';
import 'core/theme.dart';
import 'app_shell.dart';
import 'package:hive_flutter/hive_flutter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  final store=AppStore();
  await store.load();
  runApp(ChangeNotifierProvider.value(value: store, child: const MyApp()));
}
class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override Widget build(BuildContext context){
    final store = context.watch<AppStore>();
    return MaterialApp(
      title: 'CliniKit — The Clinician\'s Toolkit',
      theme: lightTheme,
      darkTheme: darkTheme,
      themeMode: store.themeMode,
      home: const AppShell(),
      debugShowCheckedModeBanner:false,
    );
  }
}
