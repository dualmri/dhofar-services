import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../core/app_strings.dart';
import '../models/report.dart';
import 'status_chip.dart';

/// One report in a list. [trailing] lets the admin screen add a menu.
class ReportTile extends StatelessWidget {
  final Report report;
  final Widget? trailing;
  final bool showEmail;

  const ReportTile({
    super.key,
    required this.report,
    this.trailing,
    this.showEmail = false,
  });

  @override
  Widget build(BuildContext context) {
    final date = report.createdAt == null
        ? ''
        : DateFormat('yyyy-MM-dd HH:mm').format(report.createdAt!);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (report.photoUrl != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  report.photoUrl!,
                  width: 70,
                  height: 70,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) =>
                      const Icon(Icons.broken_image, size: 70),
                ),
              ),
            if (report.photoUrl != null) const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          context.tr('cat_${report.category}'),
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                      StatusChip(status: report.status),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(report.description,
                      maxLines: 3, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 4),
                  Text(
                    [
                      date,
                      if (showEmail) report.userEmail,
                      if (report.latitude != null)
                        '📍 ${report.latitude!.toStringAsFixed(4)}, ${report.longitude!.toStringAsFixed(4)}',
                    ].where((s) => s.isNotEmpty).join('  •  '),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            if (trailing != null) trailing!,
          ],
        ),
      ),
    );
  }
}
