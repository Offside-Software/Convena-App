class CertificateSignatory {
  final String name;
  final String title;
  final String? idNumber;
  final String? signatureQrValue;

  const CertificateSignatory({
    required this.name,
    required this.title,
    this.idNumber,
    this.signatureQrValue,
  });

  factory CertificateSignatory.fromJson(Map<String, dynamic> json) {
    return CertificateSignatory(
      name: json['name']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      idNumber: json['idNumber']?.toString(),
      signatureQrValue: json['signatureQrValue']?.toString(),
    );
  }
}

class Certificate {
  final String id;
  final String eventId;
  final String? templateId;
  final String certificateNumber;
  final String recipientName;
  final String recipientEmail;
  final String? studentId;
  final String company;
  final String eventTitle;
  final String organizationName;
  final String issueDate;
  final String role;
  final String? category;
  final String? recipientType;
  final String? groupName;
  final List<String> groupMembers;
  final String? rank;
  final String? roleLabel;
  final bool verified;
  final String? qrCodeUrl;
  final List<CertificateSignatory> signatories;
  final Map<String, dynamic>? templateSnapshot;

  const Certificate({
    required this.id,
    required this.eventId,
    this.templateId,
    required this.certificateNumber,
    required this.recipientName,
    required this.recipientEmail,
    this.studentId,
    required this.company,
    required this.eventTitle,
    required this.organizationName,
    required this.issueDate,
    required this.role,
    this.category,
    this.recipientType,
    this.groupName,
    this.groupMembers = const [],
    this.rank,
    this.roleLabel,
    required this.verified,
    this.qrCodeUrl,
    this.signatories = const [],
    this.templateSnapshot,
  });

  String get displayTitle {
    final title = templateSnapshot?['title']?.toString().trim();
    if (title != null && title.isNotEmpty) return title;
    return 'SERTIFIKAT PENGHARGAAN';
  }

  String get displaySubtitle {
    final subtitle = templateSnapshot?['subtitle']?.toString().trim();
    if (subtitle != null && subtitle.isNotEmpty) return subtitle;
    return 'Diberikan dengan bangga kepada:';
  }

  String get displayRoleLabel {
    if (roleLabel != null && roleLabel!.trim().isNotEmpty) return roleLabel!;
    return role.toUpperCase();
  }

  factory Certificate.fromJson(Map<String, dynamic> json) {
    final rawMembers = json['groupMembers'];
    final members = rawMembers is List
        ? rawMembers.map((e) => e.toString()).toList()
        : <String>[];

    final rawSignatories = json['signatories'];
    final sigs = rawSignatories is List
        ? rawSignatories
              .whereType<Map<String, dynamic>>()
              .map(CertificateSignatory.fromJson)
              .toList()
        : <CertificateSignatory>[];

    final snapshot = json['templateSnapshot'] is Map<String, dynamic>
        ? json['templateSnapshot'] as Map<String, dynamic>
        : null;

    return Certificate(
      id: json['id']?.toString() ?? '',
      eventId: json['eventId']?.toString() ?? '',
      templateId: json['templateId']?.toString(),
      certificateNumber: json['certificateNumber']?.toString() ?? '',
      recipientName: json['recipientName']?.toString() ?? '',
      recipientEmail: json['recipientEmail']?.toString() ?? '',
      studentId: json['studentId']?.toString(),
      company: json['company']?.toString() ?? '',
      eventTitle: json['eventTitle']?.toString() ?? '',
      organizationName: json['organizationName']?.toString() ?? '',
      issueDate: json['issueDate']?.toString() ?? '',
      role: json['role']?.toString() ?? 'attendee',
      category: json['category']?.toString(),
      recipientType: json['recipientType']?.toString(),
      groupName: json['groupName']?.toString(),
      groupMembers: members,
      rank: json['rank']?.toString(),
      roleLabel: json['roleLabel']?.toString(),
      verified: json['verified'] == true,
      qrCodeUrl: json['qrCodeUrl']?.toString(),
      signatories: sigs,
      templateSnapshot: snapshot,
    );
  }
}
