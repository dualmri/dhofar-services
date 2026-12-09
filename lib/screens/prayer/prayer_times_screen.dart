import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_strings.dart';
import '../../models/prayer_times.dart';
import '../../providers/prayer_times_provider.dart';

/// Shows data from a public REST API (Aladhan) for Salalah.
class PrayerTimesScreen extends StatefulWidget {
  const PrayerTimesScreen({super.key});

  @override
  State<PrayerTimesScreen> createState() => _PrayerTimesScreenState();
}

class _PrayerTimesScreenState extends State<PrayerTimesScreen> {
  @override
  void initState() {
    super.initState();
    // Load after the first frame (cannot notify listeners during build).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final p = context.read<PrayerTimesProvider>();
      if (p.times == null) p.load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PrayerTimesProvider>();

    if (provider.isLoading && provider.times == null) {
      return const Center(child: CircularProgressIndicator());
    }
    if (provider.errorKey != null && provider.times == null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(context.tr(provider.errorKey!)),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: provider.load,
              child: Text(context.tr('retry')),
            ),
          ],
        ),
      );
    }
    final times = provider.times;
    if (times == null) return const SizedBox.shrink();

    // Pull down to refresh calls the API again.
    return RefreshIndicator(
      onRefresh: provider.load,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: Theme.of(context).colorScheme.primaryContainer,
            child: ListTile(
              leading: const Icon(Icons.place),
              title: Text(context.tr('salalah')),
              subtitle: Text('${times.readableDate}  •  ${times.hijriDate}'),
            ),
          ),
          const SizedBox(height: 8),
          for (final name in PrayerTimes.names)
            Card(
              child: ListTile(
                leading: const Icon(Icons.access_time),
                title: Text(context.tr(name)),
                trailing: Text(
                  times.timings[name] ?? '--:--',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
