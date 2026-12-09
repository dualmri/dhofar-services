import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_exception.dart';
import '../../core/app_strings.dart';
import '../../models/report.dart';
import '../../services/report_service.dart';
import '../../widgets/report_tile.dart';

/// Municipality staff view: all reports, with a menu to change status.
/// Changing a status triggers the Cloud Function, which pushes a
/// notification to the citizen who created the report.
///
/// Hiding this tab is NOT the security. Even if a normal user hacked the
/// app to show this screen, firestore.rules would reject the queries and
/// updates because they are not in the `admins` collection.
class AdminReportsScreen extends StatefulWidget {
  const AdminReportsScreen({super.key});

  @override
  State<AdminReportsScreen> createState() => _AdminReportsScreenState();
}

class _AdminReportsScreenState extends State<AdminReportsScreen> {
  late final Stream<List<Report>> _stream;

  @override
  void initState() {
    super.initState();
    _stream = context.read<ReportService>().allReports();
  }

  Future<void> _changeStatus(Report report, ReportStatus status) async {
    try {
      await context.read<ReportService>().updateStatus(report.id, status);
    } on AppException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.tr(e.messageKey))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Report>>(
      stream: _stream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          debugPrint('Admin reports error: ${snapshot.error}');
          return Center(child: Text(context.tr('errPermission')));
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final reports = snapshot.data!;
        if (reports.isEmpty) {
          return Center(child: Text(context.tr('noReports')));
        }
        return ListView.builder(
          itemCount: reports.length,
          itemBuilder: (_, i) {
            final r = reports[i];
            return ReportTile(
              report: r,
              showEmail: true,
              trailing: PopupMenuButton<ReportStatus>(
                tooltip: context.tr('changeStatus'),
                onSelected: (s) => _changeStatus(r, s),
                itemBuilder: (_) => ReportStatus.values
                    .map((s) => PopupMenuItem(
                          value: s,
                          enabled: s != r.status,
                          child: Text(context.tr('status_${s.value}')),
                        ))
                    .toList(),
              ),
            );
          },
        );
      },
    );
  }
}
