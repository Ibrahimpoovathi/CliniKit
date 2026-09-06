import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/store/app_store.dart';
import 'features/dashboard/dashboard_page.dart';
import 'features/calculators/calculator_browser_page.dart';
import 'features/paeds/paeds_page.dart';
import 'features/history/history_page.dart';

class AppShell extends StatefulWidget { const AppShell({super.key}); @override State<AppShell> createState()=> _S(); }
class _S extends State<AppShell> with SingleTickerProviderStateMixin {
  int tab=0;
  late AnimationController _ac;
  bool _shownOnboard=false;
  @override void initState(){ super.initState(); _ac=AnimationController(vsync:this, duration: const Duration(milliseconds: 280)); _ac.forward(); WidgetsBinding.instance.addPostFrameCallback((_)=> _maybeOnboard()); }
  @override void dispose(){ _ac.dispose(); super.dispose();}
  void _maybeOnboard(){
    if(_shownOnboard) return;
    final s=context.read<AppStore>();
    if(s.patient['onboarded']==true) return;
    _shownOnboard=true;
    showDialog(context: context, barrierDismissible:false, builder:(c)=> AlertDialog(
      title: Row(children:[Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: Theme.of(context).colorScheme.primaryContainer, borderRadius: BorderRadius.circular(10)), child: Icon(Icons.waving_hand_rounded, color: Theme.of(context).colorScheme.primary)), const SizedBox(width:10), const Text('Welcome to CliniKit')]),
      content: const Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children:[
        Text('Offline • Private • Validated', style: TextStyle(fontWeight: FontWeight.w800, fontSize:12, letterSpacing:0.6)),
        SizedBox(height:8),
        Text('51 calculators, 13 paediatric drugs, and a 9-item resuscitation card — all run 100% on-device. No network, no sync.', style: TextStyle(fontSize:12, height:1.5)),
        SizedBox(height:10),
        Text('⚠️ Clinical decision support only — always verify against local protocols.', style: TextStyle(fontSize:11, color: Colors.grey, fontWeight: FontWeight.w600)),
      ]),
      actions:[ FilledButton(onPressed:(){ s.setPatient({'onboarded':true}); Navigator.pop(c); }, child: const Text('Get started'))],
    ));
  }
  void _setTab(int i){ if(i==tab) return; setState(()=> tab=i); _ac.forward(from:0); }
  @override Widget build(BuildContext context){
    final store = context.watch<AppStore>();
    final pages=[ DashboardPage(onNavigate:(i)=> _setTab(i)), const CalculatorBrowserPage(), const PaedsPage(), const HistoryPage()];
    final isDark = Theme.of(context).brightness==Brightness.dark;
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 62,
        title: Row(children:[
          Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(gradient: LinearGradient(colors:[Theme.of(context).colorScheme.primary, Theme.of(context).colorScheme.primary.withOpacity(0.7)]), borderRadius: BorderRadius.circular(10), boxShadow:[BoxShadow(color: Theme.of(context).colorScheme.primary.withOpacity(0.25), blurRadius: 10, offset: const Offset(0,4))]), child: const Icon(Icons.medical_services_rounded, color: Colors.white, size:18)),
          const SizedBox(width:10),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children:[
            const Text('CliniKit'),
            Text('The Clinician\'s Toolkit', style: TextStyle(fontSize:11, color: isDark? Colors.white70: Colors.grey.shade600, fontWeight: FontWeight.w500, letterSpacing: 0.2)),
          ]),
          const SizedBox(width:8),
          Container(padding: const EdgeInsets.symmetric(horizontal:8, vertical:3), decoration: BoxDecoration(color: Theme.of(context).colorScheme.primaryContainer, borderRadius: BorderRadius.circular(20)), child: Row(children:[Container(width:7,height:7,decoration: BoxDecoration(color: Colors.green.shade600, shape: BoxShape.circle)), const SizedBox(width:5), const Text('OFFLINE', style: TextStyle(fontSize:9, fontWeight: FontWeight.w800, letterSpacing:0.8))])),
        ]),
        actions:[
          IconButton(tooltip: 'Toggle theme', onPressed:(){
            final m = Theme.of(context).brightness==Brightness.dark? ThemeMode.light: ThemeMode.dark;
            context.read<AppStore>().setThemeMode(m);
          }, icon: AnimatedSwitcher(duration: const Duration(milliseconds: 250), child: Icon(isDark? Icons.light_mode_rounded: Icons.dark_mode_rounded, key: ValueKey(isDark)))),
          const SizedBox(width:4),
          Padding(padding: const EdgeInsets.only(right:12), child: Badge(label: Text('${store.history.length + store.doseLog.length}'), child: IconButton(onPressed:()=> _setTab(3), icon: const Icon(Icons.history_rounded)))),
        ],
        bottom: PreferredSize(preferredSize: const Size.fromHeight(1), child: Container(height:1, color: Theme.of(context).dividerColor)),
      ),
      body: Column(children:[
        Expanded(child: AnimatedSwitcher(duration: const Duration(milliseconds: 260), switchInCurve: Curves.easeOutCubic, switchOutCurve: Curves.easeInCubic, child: KeyedSubtree(key: ValueKey(tab), child: pages[tab]))),
        _DisclaimerBar(),
      ]),
      bottomNavigationBar: NavigationBar(selectedIndex:tab>2?0:tab, onDestinationSelected:(i)=> _setTab(i), destinations: const [
        NavigationDestination(icon: Icon(Icons.dashboard_rounded), selectedIcon: Icon(Icons.dashboard_rounded), label: 'Dashboard'),
        NavigationDestination(icon: Icon(Icons.calculate_rounded), selectedIcon: Icon(Icons.calculate_rounded), label: 'Calculators'),
        NavigationDestination(icon: Icon(Icons.child_care_rounded), selectedIcon: Icon(Icons.child_care_rounded), label: 'Peds Dose'),
      ]),
    );
  }
}

class _DisclaimerBar extends StatelessWidget {
  @override Widget build(BuildContext context){
    return Container(width: double.infinity, padding: const EdgeInsets.symmetric(horizontal:14, vertical:9), decoration: BoxDecoration(color: Theme.of(context).colorScheme.surfaceContainerHighest.withOpacity(0.9), border: Border(top: BorderSide(color: Theme.of(context).dividerColor))), child: Row(children:[
      Container(padding: const EdgeInsets.all(4), decoration: BoxDecoration(color: Colors.amber.shade100, borderRadius: BorderRadius.circular(6)), child: Icon(Icons.shield_rounded, size:13, color: Colors.amber.shade800)),
      const SizedBox(width:8),
      const Expanded(child: Text('Clinical decision support only — verify against local protocols. Not a substitute for clinical judgment.', style: TextStyle(fontSize:11, fontWeight: FontWeight.w500, height:1.3))),
    ]));
  }
}
