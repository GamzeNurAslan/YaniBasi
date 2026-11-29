import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:yanibasi_app/app/theme.dart';

/// Beş sekme: Ana sayfa (0), Takip (1), Araçlar (2), Randevular (3), Profil (4).
/// Etiketler her zaman görünür; yalnızca yazı ölçeği 1.3'ü aşınca yalnızca
/// seçili sekmenin etiketi gösterilir.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final largeText = MediaQuery.textScalerOf(context).scale(1) > 1.3;

    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: DecoratedBox(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppColors.stone)),
        ),
        child: NavigationBar(
          labelBehavior: largeText
              ? NavigationDestinationLabelBehavior.onlyShowSelected
              : NavigationDestinationLabelBehavior.alwaysShow,
          selectedIndex: navigationShell.currentIndex,
          onDestinationSelected: (index) {
            navigationShell.goBranch(
              index,
              initialLocation: index == navigationShell.currentIndex,
            );
          },
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              label: 'Ana sayfa',
            ),
            NavigationDestination(
              icon: Icon(Icons.monitor_heart_outlined),
              label: 'Takip',
            ),
            NavigationDestination(
              icon: Icon(Icons.grid_view_outlined),
              label: 'Araçlar',
            ),
            NavigationDestination(
              icon: Icon(Icons.event_outlined),
              label: 'Randevular',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline),
              label: 'Profil',
            ),
          ],
        ),
      ),
    );
  }
}
