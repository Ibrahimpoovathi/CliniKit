import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/store/app_store.dart';
import 'features/dashboard/dashboard_page.dart';
import 'features/calculators/calculator_browser_page.dart';
import 'features/paeds/paeds_page.dart';
import 'features/history/history_page.dart';
import 'core/widgets/command_palette.dart';
import 'features/calculators/calculator_dialog.dart';
import 'core/data/registry.dart';
import 'core/data/drugs.dart';

class AppShell extends StatefulWidget { const AppShell({super.key}); @override State<AppShell> createState()=> _S(); }
class _S extends State<AppShell> with SingleTickerProviderStateMixin {
  // History is opened from the top bar, so it has no button in the bottom bar.
  static const _historyTab=3;
  int tab=0;
  PaedsRequest? _paedsRequest;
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
      title: Row(children:[Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: Theme.of(context).colorScheme.primaryContainer, borderRadius: BorderRadius.circular(10)), child: Icon(Icons.waving_hand_rounded, color: Theme.of(context).colorScheme.primary)), const SizedBox(width:10), const Flexible(child: Text('Welcome to CliniKit'))]),
      content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children:[
        const Text('Offline • Private', style: TextStyle(fontWeight: FontWeight.w800, fontSize:12, letterSpacing:0.6)),
        const SizedBox(height:8),
        Text('${calculators.length} calculators, ${drugs.length} paediatric drugs, and a 9-item resuscitation card — all run 100% on-device. No network, no sync.', style: const TextStyle(fontSize:12, height:1.5)),
        const SizedBox(height:10),
        const Text('⚠️ Clinical decision support only — always verify against local protocols.', style: TextStyle(fontSize:11, color: Colors.grey, fontWeight: FontWeight.w600)),
      ]),
      actions:[ FilledButton(onPressed:(){ s.setPatient({'onboarded':true}); Navigator.pop(c); }, child: const Text('Get started'))],
    ));
  }
  void _openPaeds(PaedsRequest r){ setState((){ tab=2; _paedsRequest=r; }); }
  void _search()=> showCommandPalette(context, onNavigate: _setTab, onOpenCalculator: (id)=> openCalculator(context, id), onOpenDrug: (id)=> _openPaeds(PaedsRequest(drugId: id)));
  void _setTab(int i){ if(i==tab) return; _paedsRequest=null; setState(()=> tab=i); _ac.forward(from:0); }
  @override Widget build(BuildContext context){
    final store = context.watch<AppStore>();
    final pages=[ DashboardPage(onNavigate:(i)=> _setTab(i), onEmergency: ()=> _openPaeds(PaedsRequest(emergency: true))), const CalculatorBrowserPage(), PaedsPage(request: _paedsRequest), const HistoryPage()];
    final isDark = Theme.of(context).brightness==Brightness.dark;
    final onHistory = tab==_historyTab;
    // Also covers a calculation run from the History page itself.
    if(onHistory && store.newEntries>0) WidgetsBinding.instance.addPostFrameCallback((_)=> store.markHistorySeen());
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 64,
        backgroundColor: Theme.of(context).colorScheme.surface.withOpacity(0.85),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 1,
        title: Row(children:[
          Flexible(flex: MediaQuery.of(context).size.width > 700 ? 0 : 1, child: MouseRegion(
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              onTap: ()=> _setTab(0),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                decoration: BoxDecoration(borderRadius: BorderRadius.circular(8)),
                child: Row(mainAxisSize: MainAxisSize.min, children:[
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
                  Flexible(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[
                    Row(mainAxisSize: MainAxisSize.min, children:[
                      const Text('Clini', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, letterSpacing: -0.4)),
                      Text('Kit', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, letterSpacing: -0.4, color: Theme.of(context).colorScheme.primary)),
                    ]),
                    if(MediaQuery.of(context).size.width>=400) Text('The Clinician\'s Toolkit', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 11, color: Theme.of(context).colorScheme.onSurfaceVariant, fontWeight: FontWeight.w500, letterSpacing: 0.2)),
                  ])),
                ]),
              ),
            ),
          )),
          const SizedBox(width:12),
          if (MediaQuery.of(context).size.width > 700)
            Expanded(child: Align(alignment: Alignment.center, child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 320),
              child: InkWell(
                onTap: _search,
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
                const Text('Decision support · not a prescription', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF007A54))),
              ]),
            ),
          ]),
        actions:[
          if (MediaQuery.of(context).size.width <= 700) IconButton(tooltip: 'Search calculators and drugs', onPressed: _search, icon: const Icon(Icons.search_rounded, size:22)),
          IconButton(tooltip: isDark? 'Switch to light mode' : 'Switch to dark mode', onPressed:(){
            final m = Theme.of(context).brightness==Brightness.dark? ThemeMode.light: ThemeMode.dark;
            context.read<AppStore>().setThemeMode(m);
          }, icon: AnimatedSwitcher(duration: const Duration(milliseconds: 250), child: Icon(isDark? Icons.light_mode_rounded: Icons.dark_mode_rounded, key: ValueKey(isDark), size:20))),
          Padding(padding: const EdgeInsets.only(right:12), child: Badge(isLabelVisible: !onHistory && store.newEntries>0, label: Text('${store.newEntries}'), backgroundColor: const Color(0xFF007A54), child: IconButton(tooltip: 'History', onPressed:()=> _setTab(_historyTab), icon: Icon(Icons.history_rounded, size:20, color: onHistory ? Theme.of(context).colorScheme.primary : null)))),
        ],
        bottom: PreferredSize(preferredSize: const Size.fromHeight(1), child: Container(height:1, color: Theme.of(context).dividerColor.withOpacity(0.8))),
      ),
      body: Column(children:[
        Expanded(child: AnimatedSwitcher(duration: const Duration(milliseconds: 300), switchInCurve: Curves.easeOut, switchOutCurve: Curves.easeIn, child: KeyedSubtree(key: ValueKey(tab), child: pages[tab]))),
        _DisclaimerBar(),
      ]),
      bottomNavigationBar: NavigationBarTheme(data: _navTheme(context, noneSelected: onHistory), child: NavigationBar(
        selectedIndex: onHistory ? 0 : tab,
        onDestinationSelected:(i)=> _setTab(i),
        height: 56,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard_rounded, size:20), selectedIcon: Icon(Icons.dashboard_rounded, size:20), label: 'Dashboard'),
          NavigationDestination(icon: Icon(Icons.calculate_rounded, size:20), selectedIcon: Icon(Icons.calculate_rounded, size:20), label: 'Calculators'),
          NavigationDestination(icon: Icon(Icons.child_care_rounded, size:20), selectedIcon: Icon(Icons.child_care_rounded, size:20), label: 'Peds Dose'),
        ],
      )),
    );
  }
  /// NavigationBar always needs a selected button, so on History that one is drawn like the others.
  NavigationBarThemeData _navTheme(BuildContext context, {required bool noneSelected}){
    final nav = NavigationBarTheme.of(context);
    if(!noneSelected) return nav;
    final color = Theme.of(context).colorScheme.onSurfaceVariant;
    return nav.copyWith(
      indicatorColor: Colors.transparent,
      iconTheme: WidgetStatePropertyAll(IconThemeData(size: 24, color: color)),
      labelTextStyle: WidgetStatePropertyAll(nav.labelTextStyle?.resolve({}) ?? Theme.of(context).textTheme.labelMedium?.copyWith(color: color)),
    );
  }
}

class _DisclaimerBar extends StatelessWidget {
  @override Widget build(BuildContext context){
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness==Brightness.dark;
    return Material(
      color: cs.surfaceContainerHighest,
      child: InkWell(
        onTap: ()=> showDialog(context: context, builder: (c)=> AlertDialog(
          title: const Text('Clinical decision support only'),
          content: const Text('Verify every result and dose against local protocols and a formulary before acting. CliniKit is not a substitute for clinical judgment. Never delay definitive care.'),
          actions:[TextButton(onPressed: ()=> Navigator.pop(c), child: const Text('Close'))],
        )),
        child: Padding(padding: const EdgeInsets.symmetric(horizontal:16, vertical:7), child: Row(children:[
          Icon(Icons.shield_rounded, size:14, color: isDark ? const Color(0xFFFBBF24) : const Color(0xFF92400E)),
          const SizedBox(width:8),
          Expanded(child: Text('Decision support only. Verify every dose.', maxLines:1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize:12, fontWeight: FontWeight.w600, color: cs.onSurface))),
          Icon(Icons.info_outline_rounded, size:16, color: cs.onSurfaceVariant),
        ])),
      ),
    );
  }
}
