import 'package:flutter/material.dart';
import 'features/dashboard/dashboard_page.dart';
import 'features/calculators/calculator_browser_page.dart';
import 'features/paeds/paeds_page.dart';

class AppShell extends StatefulWidget { const AppShell({super.key}); @override State<AppShell> createState()=> _S(); }
class _S extends State<AppShell>{
  int tab=0;
  @override Widget build(BuildContext context){
    final pages=[ DashboardPage(onNavigate:(i)=> setState(()=> tab=i)), const CalculatorBrowserPage(), const PaedsPage()];
    return Scaffold(
      appBar: AppBar(title: Row(children:[Container(padding: const EdgeInsets.all(6), decoration: BoxDecoration(color: Theme.of(context).colorScheme.primary, borderRadius: BorderRadius.circular(8)), child: const Icon(Icons.medical_services, color: Colors.white, size:18)), const SizedBox(width:8), const Text('CliniKit'), const SizedBox(width:6), const Text('The Clinician\'s Toolkit', style: TextStyle(fontSize:12, color: Colors.grey))]), actions:[IconButton(onPressed:(){ final isDark=Theme.of(context).brightness==Brightness.dark; ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(isDark?'Light mode':'Dark mode'))); }, icon: const Icon(Icons.brightness_6))]),
      body: pages[tab],
      bottomNavigationBar: NavigationBar(selectedIndex:tab, onDestinationSelected:(i)=> setState(()=> tab=i), destinations: const [
        NavigationDestination(icon: Icon(Icons.dashboard), label: 'Dashboard'),
        NavigationDestination(icon: Icon(Icons.calculate), label: 'Calculators'),
        NavigationDestination(icon: Icon(Icons.child_care), label: 'Peds Dose'),
      ]),
      bottomSheet: Container(width: double.infinity, color: Theme.of(context).colorScheme.surfaceContainerHighest, padding: const EdgeInsets.all(10), child: Row(children:[const Icon(Icons.shield, size:16, color: Colors.green), const SizedBox(width:6), const Expanded(child: Text('Clinical decision support only — verify against local protocols.', style: TextStyle(fontSize:11))) ])),
    );
  }
}
