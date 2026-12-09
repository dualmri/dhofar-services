import 'package:cloud_firestore/cloud_firestore.dart';

/// The three statuses a report can have. Stored in Firestore as a string.
enum ReportStatus {
  newReport('new'),
  inProgress('in_progress'),
  done('done');

  final String value;
  const ReportStatus(this.value);

  static ReportStatus fromValue(String? value) => ReportStatus.values
      .firstWhere((s) => s.value == value, orElse: () => ReportStatus.newReport);
}

/// A citizen report (one document in the `reports` collection).
class Report {
  final String id;
  final String userId;
  final String userEmail;
  final String category;
  final String description;
  final String? photoUrl;
  final double? latitude;
  final double? longitude;
  final ReportStatus status;
  final DateTime? createdAt;

  const Report({
    required this.id,
    required this.userId,
    required this.userEmail,
    required this.category,
    required this.description,
    required this.status,
    this.photoUrl,
    this.latitude,
    this.longitude,
    this.createdAt,
  });

  /// Build a Report from a Firestore document (JSON-like map -> Dart object).
  factory Report.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return Report(
      id: doc.id,
      userId: data['userId'] as String? ?? '',
      userEmail: data['userEmail'] as String? ?? '',
      category: data['category'] as String? ?? 'other',
      description: data['description'] as String? ?? '',
      photoUrl: data['photoUrl'] as String?,
      latitude: (data['latitude'] as num?)?.toDouble(),
      longitude: (data['longitude'] as num?)?.toDouble(),
      status: ReportStatus.fromValue(data['status'] as String?),
      // createdAt is null for a split second while the server timestamp
      // is pending, so it must be nullable.
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
    );
  }
}
