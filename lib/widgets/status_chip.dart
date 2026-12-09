import 'package:flutter/material.dart';

import '../core/app_strings.dart';
import '../models/report.dart';

/// Small coloured label showing a report status.
class StatusChip extends StatelessWidget {
  final ReportStatus status;
  const StatusChip({super.key, required this.status});

  Color get _color => switch (status) {
        ReportStatus.newReport => Colors.blue,
        ReportStatus.inProgress => Colors.orange,
        ReportStatus.done => Colors.green,
      };

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: _color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        context.tr('status_${status.value}'),
        style: TextStyle(color: _color, fontWeight: FontWeight.bold),
      ),
    );
  }
}
