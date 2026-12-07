import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../features/auth/state/auth_notifier.dart';
import '../../features/catalog/ui/catalog_screen.dart';
import '../../features/plans/state/plans_notifier.dart';
import '../../features/plans/ui/plans_screen.dart';
import '../../features/settings/ui/settings_screen.dart';
import 'app_info.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    context.read<AuthNotifier>().loadUser();
  }

  void _select(int index) => setState(() => _tab = index);

  @override
  Widget build(BuildContext context) {
    // select: the badge rebuilds only when the count changes, not on every
    // plans notification (loading, busy, filter).
    final toBuy = context.select<PlansNotifier, int>((p) => p.toBuyCount);
    final planIcon = Badge(
      isLabelVisible: toBuy > 0,
      label: Text('$toBuy'),
      child: const Icon(Icons.checklist),
    );
    final pages = IndexedStack(
      index: _tab,
      children: [
        const CatalogScreen(),
        PlansScreen(onBrowseCatalogue: () => _select(0)),
        const SettingsScreen(),
      ],
    );
    return LayoutBuilder(
      builder: (context, constraints) =>
          constraints.maxWidth >= AppInfo.wideBreakpoint
          ? _wide(pages, planIcon)
          : _narrow(pages, planIcon),
    );
  }

  Widget _wide(Widget pages, Widget planIcon) => Scaffold(
    body: Row(
      children: [
        NavigationRail(
          selectedIndex: _tab,
          onDestinationSelected: _select,
          labelType: NavigationRailLabelType.all,
          destinations: [
            const NavigationRailDestination(
              icon: Icon(Icons.storefront),
              label: Text('Catalogue'),
            ),
            NavigationRailDestination(
              icon: planIcon,
              label: const Text('My plan'),
            ),
            const NavigationRailDestination(
              icon: Icon(Icons.person_outline),
              label: Text('Profile'),
            ),
          ],
        ),
        const VerticalDivider(width: 1),
        Expanded(child: pages),
      ],
    ),
  );

  Widget _narrow(Widget pages, Widget planIcon) => Scaffold(
    body: pages,
    bottomNavigationBar: NavigationBar(
      selectedIndex: _tab,
      onDestinationSelected: _select,
      destinations: [
        const NavigationDestination(
          icon: Icon(Icons.storefront),
          label: 'Catalogue',
        ),
        NavigationDestination(icon: planIcon, label: 'My plan'),
        const NavigationDestination(
          icon: Icon(Icons.person_outline),
          label: 'Profile',
        ),
      ],
    ),
  );
}
