/// Report types
enum ReportType {
  wrongInfo,
  closed,
  spam,
  inappropriate,
  other;

  String get displayName {
    switch (this) {
      case ReportType.wrongInfo:
        return 'Thông tin sai';
      case ReportType.closed:
        return 'Đã đóng cửa';
      case ReportType.spam:
        return 'Spam';
      case ReportType.inappropriate:
        return 'Nội dung không phù hợp';
      case ReportType.other:
        return 'Khác';
    }
  }

  String get description {
    switch (this) {
      case ReportType.wrongInfo:
        return 'Thông tin quán không chính xác';
      case ReportType.closed:
        return 'Quán đã đóng cửa';
      case ReportType.spam:
        return 'Nội dung spam';
      case ReportType.inappropriate:
        return 'Nội dung vi phạm';
      case ReportType.other:
        return 'Lý do khác';
    }
  }

  static ReportType fromString(String? value) {
    switch (value?.toLowerCase()) {
      case 'wronginfo':
        return ReportType.wrongInfo;
      case 'closed':
        return ReportType.closed;
      case 'spam':
        return ReportType.spam;
      case 'inappropriate':
        return ReportType.inappropriate;
      default:
        return ReportType.other;
    }
  }
}

/// Report status
enum ReportStatus {
  pending,
  reviewed,
  resolved,
  rejected,
  dismissed;

  String get displayName {
    switch (this) {
      case ReportStatus.pending:
        return 'Chờ xử lý';
      case ReportStatus.reviewed:
        return 'Đang xem xét';
      case ReportStatus.resolved:
        return 'Đã xử lý';
      case ReportStatus.rejected:
        return 'Từ chối';
      case ReportStatus.dismissed:
        return 'Bỏ qua';
    }
  }

  static ReportStatus fromString(String? value) {
    switch (value?.toLowerCase()) {
      case 'reviewed':
        return ReportStatus.reviewed;
      case 'resolved':
        return ReportStatus.resolved;
      case 'rejected':
        return ReportStatus.rejected;
      case 'dismissed':
        return ReportStatus.dismissed;
      default:
        return ReportStatus.pending;
    }
  }
}

extension ReportTypeExtension on ReportType {
  static ReportType fromString(String? value) => ReportType.fromString(value);
}

extension ReportStatusExtension on ReportStatus {
  static ReportStatus fromString(String? value) => ReportStatus.fromString(value);
}
