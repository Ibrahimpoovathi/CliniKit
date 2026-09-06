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
    return MaterialApp(
      title: 'CliniKit',
      theme: lightTheme,
      darkTheme: darkTheme,
      home: const AppShell(),
      debugShowCheckedModeBanner:false,
    );
  }
}
