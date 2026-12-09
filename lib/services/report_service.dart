import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/app_exception.dart';
import '../core/constants.dart';
import '../models/report.dart';

/// Reads and writes reports in Cloud Firestore.
class ReportService {
  final CollectionReference<Map<String, dynamic>> _reports =
      FirebaseFirestore.instance.collection(AppConstants.reportsCollection);

  Future<void> createReport({
    required String userId,
    required String userEmail,
    required String category,
    required String description,
    String? photoUrl,
    double? latitude,
    double? longitude,
  }) async {
    try {
      await _reports.add({
        'userId': userId,
        'userEmail': userEmail,
        'category': category,
        'description': description.trim(),
        'photoUrl': photoUrl,
        'latitude': latitude,
        'longitude': longitude,
        'status': ReportStatus.newReport.value, // always starts as "new"
        // Server time, not phone time (the phone clock can be wrong or faked).
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } on FirebaseException catch (e) {
      throw AppException(mapFirestoreError(e.code));
    }
  }

  /// LIVE list of the current user's reports.
  ///
  /// snapshots() keeps a connection open: when an admin changes a status,
  /// Firestore pushes the change and the list rebuilds by itself.
  ///
  /// We filter by userId (the security rules REQUIRE this filter, otherwise
  /// the query is rejected) and sort on the phone to avoid needing a
  /// composite index.
  Stream<List<Report>> myReports(String userId) {
    return _reports.where('userId', isEqualTo: userId).snapshots().map(
      (snapshot) {
        final list = snapshot.docs.map(Report.fromFirestore).toList();
        list.sort((a, b) => (b.createdAt ?? DateTime.now())
            .compareTo(a.createdAt ?? DateTime.now()));
        return list;
      },
    );
  }

  /// All reports, newest first. Only works for admins (rules check it).
  Stream<List<Report>> allReports() {
    return _reports
        .orderBy('createdAt', descending: true)
        .limit(100) // paginate in a real app
        .snapshots()
        .map((s) => s.docs.map(Report.fromFirestore).toList());
  }

  Future<void> updateStatus(String reportId, ReportStatus status) async {
    try {
      await _reports.doc(reportId).update({
        'status': status.value,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } on FirebaseException catch (e) {
      throw AppException(mapFirestoreError(e.code));
    }
  }

  static String mapFirestoreError(String code) {
    switch (code) {
      case 'permission-denied':
        return 'errPermission';
      case 'unavailable':
        return 'errNetwork';
      default:
        return 'errServer';
    }
  }
}
