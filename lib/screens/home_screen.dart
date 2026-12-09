import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_strings.dart';
import '../providers/auth_provider.dart';
import '../providers/locale_provider.dart';
import 'admin/admin_reports_screen.dart';
import 'prayer/prayer_times_screen.dart';
import 'reports/my_reports_screen.dart';
import 'reports/new_report_screen.dart';

/// Main screen with a bottom navigation bar.
/// Admins get a third tab to manage all reports.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final isAdmin = context.watch<AuthProvider>().isAdmin;

    final pages = <Widget>[
      const MyReportsScreen(),
      const PrayerTimesScreen(),
      if (isAdmin) const AdminReportsScreen(),
    ];
    final titles = ['myReports', 'prayerTimes', if (isAdmin) 'allReports'];
    final index = _index < pages.length ? _index : 0;

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr(titles[index])),
        actions: [
          TextButton(
            onPressed: () => context.read<LocaleProvider>().toggle(),
            child: Text(context.tr('language')),
          ),
          IconButton(
            tooltip: context.tr('logout'),
            icon: const Icon(Icons.logout),
            onPressed: () => context.read<AuthProvider>().signOut(),
          ),
        ],
      ),
      // IndexedStack keeps each tab alive (no reload when switching tabs).
      body: IndexedStack(index: index, children: pages),
      floatingActionButton: index == 0
          ? FloatingActionButton.extended(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const NewReportScreen()),
              ),
              icon: const Icon(Icons.add),
              label: Text(context.tr('newReport')),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.list_alt),
            label: context.tr('myReports'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.access_time),
            label: context.tr('prayerTimes'),
          ),
          if (isAdmin)
            NavigationDestination(
              icon: const Icon(Icons.admin_panel_settings),
              label: context.tr('admin'),
            ),
        ],
      ),
    );
  }
}
