import 'dart:ui' show FontFeature;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/store/app_store.dart';
import 'features/dashboard/dashboard_page.dart';
import 'features/calculators/calculator_browser_page.dart';
import 'features/paeds/paeds_page.dart';
import 'features/history/history_page.dart';
import 'core/widgets/command_palette.dart';
import 'core/data/registry.dart';
import 'core/data/drugs.dart';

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
      content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children:[
        const Text('Offline • Private • Validated', style: TextStyle(fontWeight: FontWeight.w800, fontSize:12, letterSpacing:0.6)),
        const SizedBox(height:8),
        Text('${calculators.length} calculators, ${drugs.length} paediatric drugs, and a 9-item resuscitation card — all run 100% on-device. No network, no sync.', style: const TextStyle(fontSize:12, height:1.5)),
        const SizedBox(height:10),
        const Text('⚠️ Clinical decision support only — always verify against local protocols.', style: TextStyle(fontSize:11, color: Colors.grey, fontWeight: FontWeight.w600)),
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
        toolbarHeight: 64,
        backgroundColor: Theme.of(context).colorScheme.surface.withOpacity(0.85),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 1,
        title: Row(children:[
          MouseRegion(
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              onTap: ()=> _setTab(0),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                decoration: BoxDecoration(borderRadius: BorderRadius.circular(8)),
                child: Row(children:[
                  Container(
                    height: 36, width: 36,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(colors:[Theme.of(context).colorScheme.primary, Theme.of(context).colorScheme.primary.withOpacity(0.7)]),
                      borderRadius: BorderRadius.circular(12),
                      boxShadow:[BoxShadow(color: Theme.of(context).colorScheme.primary.withOpacity(0.15), blurRadius: 8, offset: const Offset(0,2))],
                    ),
                    child: const Icon(Icons.medical_services_rounded, color: Colors.white, size:20),
                  ),
                  const SizedBox(width:10),
                  Column(crossAxisAlignment: CrossAxisAlignment.start, children:[
                    Row(children:[
                      const Text('CliniKit', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, letterSpacing: -0.4)),
                      Text('Kit', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, letterSpacing: -0.4, color: Theme.of(context).colorScheme.primary)),
                    ]),
                    Text('The Clinician\'s Toolkit', style: TextStyle(fontSize: 11, color: Theme.of(context).colorScheme.onSurfaceVariant, fontWeight: FontWeight.w500, letterSpacing: 0.2)),
                  ]),
                ]),
              ),
            ),
          ),
          const SizedBox(width:12),
          if (MediaQuery.of(context).size.width > 700)
            Expanded(child: Align(alignment: Alignment.center, child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 320),
              child: InkWell(
                onTap: ()=> showDialog(context: context, builder: (_)=> Dialog(
                  insetPadding: const EdgeInsets.all(16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: SizedBox(height: 400, child: CommandPalette(onNavigate: (i)=> _setTab(i), onOpenCalculator: (id){ _setTab(1); ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Open $id"))); }, onOpenDrug: (id){ _setTab(2); })),
                )),
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  height: 36,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surfaceContainerHighest.withOpacity(0.4),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Theme.of(context).dividerColor.withOpacity(0.8)),
                  ),
                  child: Row(children:[
                    Icon(Icons.search_rounded, size:16, color: Theme.of(context).colorScheme.onSurfaceVariant),
                    const SizedBox(width:8),
                    Flexible(child: Text('Search calculators, drugs…', style: TextStyle(fontSize: 13, color: Theme.of(context).colorScheme.onSurfaceVariant), overflow: TextOverflow.ellipsis)),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal:6, vertical:2),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surface,
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: Theme.of(context).dividerColor),
                        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), offset: const Offset(0,1), blurRadius: 2)],
                      ),
                      child: const Text('⌘K', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, fontFeatures: [FontFeature.tabularFigures()])),
                    ),
                  ]),
                ),
              ),
            ))),
          if (MediaQuery.of(context).size.width > 900)
            Container(
              margin: const EdgeInsets.only(left:8),
              padding: const EdgeInsets.symmetric(horizontal:10, vertical:4),
              decoration: BoxDecoration(
                color: const Color(0xFFECFDF5),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: const Color(0xFF6EE7B7)),
              ),
              child: Row(mainAxisSize: MainAxisSize.min, children:[
                const Icon(Icons.shield_rounded, size:12, color: Color(0xFF007A54)),
                const SizedBox(width:4),
                const Text('Decision support · not a prescription', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: Color(0xFF007A54))),
              ]),
            ),
          const SizedBox(width:8),
          Container(padding: const EdgeInsets.symmetric(horizontal:8, vertical:3), decoration: BoxDecoration(color: const Color(0xFFECFDF5), borderRadius: BorderRadius.circular(999), border: Border.all(color: const Color(0xFF6EE7B7))), child: Row(mainAxisSize: MainAxisSize.min, children:[Container(width:7,height:7,decoration: const BoxDecoration(color: Color(0xFF007A54), shape: BoxShape.circle)), const SizedBox(width:5), const Text('OFFLINE', style: TextStyle(fontSize:9, fontWeight: FontWeight.w800, letterSpacing:0.8, color: Color(0xFF007A54)))])),
        ]),
        actions:[
          IconButton(tooltip: isDark? 'Switch to light mode' : 'Switch to dark mode', onPressed:(){
            final m = Theme.of(context).brightness==Brightness.dark? ThemeMode.light: ThemeMode.dark;
            context.read<AppStore>().setThemeMode(m);
          }, icon: AnimatedSwitcher(duration: const Duration(milliseconds: 250), child: Icon(isDark? Icons.light_mode_rounded: Icons.dark_mode_rounded, key: ValueKey(isDark), size:20))),
          const SizedBox(width:4),
          Padding(padding: const EdgeInsets.only(right:12), child: Badge(label: Text('${store.history.length + store.doseLog.length}'), backgroundColor: const Color(0xFF007A54), child: IconButton(onPressed:()=> _setTab(3), icon: const Icon(Icons.history_rounded, size:20)))),
        ],
        bottom: PreferredSize(preferredSize: const Size.fromHeight(1), child: Container(height:1, color: Theme.of(context).dividerColor.withOpacity(0.8))),
      ),
      body: Column(children:[
        Expanded(child: AnimatedSwitcher(duration: const Duration(milliseconds: 300), switchInCurve: Curves.easeOut, switchOutCurve: Curves.easeIn, child: KeyedSubtree(key: ValueKey(tab), child: pages[tab]))),
        _DisclaimerBar(),
      ]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab.clamp(0,3),
        onDestinationSelected:(i)=> _setTab(i),
        height: 56,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard_rounded, size:20), selectedIcon: Icon(Icons.dashboard_rounded, size:20), label: 'Dashboard'),
          NavigationDestination(icon: Icon(Icons.calculate_rounded, size:20), selectedIcon: Icon(Icons.calculate_rounded, size:20), label: 'Calculators'),
          NavigationDestination(icon: Icon(Icons.child_care_rounded, size:20), selectedIcon: Icon(Icons.child_care_rounded, size:20), label: 'Peds Dose'),
          NavigationDestination(icon: Icon(Icons.history_rounded, size:20), selectedIcon: Icon(Icons.history_rounded, size:20), label: 'History'),
        ],
      ),
    );
  }
}

class _DisclaimerBar extends StatelessWidget {
  @override Widget build(BuildContext context){
    final isDark = Theme.of(context).brightness==Brightness.dark;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal:16, vertical:12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest.withOpacity(0.6),
        border: Border(top: BorderSide(color: Theme.of(context).dividerColor)),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1280),
          child: Row(children:[
            Container(padding: const EdgeInsets.all(4), decoration: BoxDecoration(color: isDark ? const Color(0xFF451A03) : const Color(0xFFFEF3C7), borderRadius: BorderRadius.circular(6)), child: Icon(Icons.shield_rounded, size:13, color: isDark ? const Color(0xFFFBBF24) : const Color(0xFF92400E))),
            const SizedBox(width:8),
            Expanded(child: Text('Clinical decision support only — verify against local protocols. Not a substitute for clinical judgment. • CliniKit • ${calculators.length} calculators • ${drugs.length} paediatric drugs • 100% offline • v1.11', style: TextStyle(fontSize:11, fontWeight: FontWeight.w500, height:1.3, fontFeatures: const [FontFeature.tabularFigures()]))),
          ]),
        ),
      ),
    );
  }
}
