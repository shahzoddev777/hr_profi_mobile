import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import 'app_drawer.dart';

/// Shu kenglikdan boshlab (noutbuk, planshet yonboshi) yon menyu doimiy
/// ochiq turadi, pastki panel yashiriladi va kontent markazlashadi.
const double kWideBreakpoint = 960;

/// Keng ekranda kontentning maksimal kengligi: kartalar va ikonkalar
/// katta monitorda cho'zilib ketmasligi uchun.
const double kContentMaxWidth = 1080;

bool isWideLayout(BuildContext context) =>
    MediaQuery.sizeOf(context).width >= kWideBreakpoint;

/// Xodim va rahbar shell'lari uchun umumiy karkas.
/// - Telefon: chapdan ochiladigan menyu + pastki navigatsiya.
/// - Keng ekran: chapda doimiy yon menyu, o'ngda markazlashgan kontent.
///   Sahifalar kontent ichidagi alohida Navigator'da ochiladi, shuning uchun
///   yon menyu doim ko'rinib turadi.
class ResponsiveShell extends StatefulWidget {
  final int index;
  final List<Widget> pages;
  final List<NavigationDestination> destinations;
  final void Function(int) onTab;

  const ResponsiveShell({
    super.key,
    required this.index,
    required this.pages,
    required this.destinations,
    required this.onTab,
  });

  @override
  State<ResponsiveShell> createState() => _ResponsiveShellState();
}

class _ResponsiveShellState extends State<ResponsiveShell> {
  final _contentNav = GlobalKey<NavigatorState>();

  void _goTab(int i) {
    // Tab almashganda kontentda ochilgan ichki sahifalar yopiladi.
    _contentNav.currentState?.popUntil((r) => r.isFirst);
    widget.onTab(i);
  }

  Future<void> _openPage(WidgetBuilder page) async {
    final nav = _contentNav.currentState;
    if (nav == null) return;
    nav.popUntil((r) => r.isFirst);
    await nav.push(MaterialPageRoute(builder: page));
  }

  @override
  Widget build(BuildContext context) {
    final tabs = IndexedStack(index: widget.index, children: widget.pages);
    if (!isWideLayout(context)) {
      return Scaffold(
        drawer: AppDrawer(currentTab: widget.index, onTab: widget.onTab),
        body: tabs,
        bottomNavigationBar: NavigationBar(
          selectedIndex: widget.index,
          onDestinationSelected: widget.onTab,
          destinations: widget.destinations,
        ),
      );
    }

    return Scaffold(
      backgroundColor: Tokens.canvas,
      body: Row(children: [
        AppDrawer(
          currentTab: widget.index,
          onTab: _goTab,
          docked: true,
          onOpenPage: _openPage,
        ),
        const VerticalDivider(width: 1, thickness: 1, color: Tokens.line),
        Expanded(
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: kContentMaxWidth),
              child: _TabsScope(
                tabs: tabs,
                child: ClipRect(
                  child: Navigator(
                    key: _contentNav,
                    onGenerateRoute: (_) =>
                        MaterialPageRoute(builder: (_) => const _CurrentTabs()),
                  ),
                ),
              ),
            ),
          ),
        ),
      ]),
    );
  }
}

/// Ichki Navigator'ning birinchi sahifasi shell qayta qurilganda ham
/// yangi tablarni ko'rsatishi uchun ularni InheritedWidget orqali uzatamiz.
class _TabsScope extends InheritedWidget {
  final Widget tabs;
  const _TabsScope({required this.tabs, required super.child});

  @override
  bool updateShouldNotify(_TabsScope old) => !identical(old.tabs, tabs);
}

class _CurrentTabs extends StatelessWidget {
  const _CurrentTabs();

  @override
  Widget build(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_TabsScope>()!.tabs;
}
