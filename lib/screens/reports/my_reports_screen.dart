import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_strings.dart';
import '../../models/report.dart';
import '../../providers/auth_provider.dart';
import '../../services/report_service.dart';
import '../../widgets/report_tile.dart';

/// Live list of the user's reports.
///
/// StreamBuilder listens to Firestore. When an admin changes a status in
/// the console or the admin tab, this list updates instantly with no
/// refresh button: that is the "real-time" part of Firestore.
class MyReportsScreen extends StatefulWidget {
  const MyReportsScreen({super.key});

  @override
  State<MyReportsScreen> createState() => _MyReportsScreenState();
}

class _MyReportsScreenState extends State<MyReportsScreen> {
  late final Stream<List<Report>> _stream;

  @override
  void initState() {
    super.initState();
    // Create the stream ONCE. Creating it inside build() would open a new
    // Firestore listener on every rebuild.
    final uid = context.read<AuthProvider>().user!.uid;
    _stream = context.read<ReportService>().myReports(uid);
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Report>>(
      stream: _stream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          debugPrint('My reports error: ${snapshot.error}');
          return Center(child: Text(context.tr('errServer')));
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final reports = snapshot.data!;
        if (reports.isEmpty) {
          return Center(child: Text(context.tr('noReports')));
        }
        return ListView.builder(
          padding: const EdgeInsets.only(bottom: 88), // room for the FAB
          itemCount: reports.length,
          itemBuilder: (_, i) => ReportTile(report: reports[i]),
        );
      },
    );
  }
}
