import '../../../../core/utils/network_image_url.dart';

class NotificationModel {
  const NotificationModel({
    required this.id,
    required this.title,
    required this.body,
    required this.type,
    required this.isRead,
    required this.createdAt,
    this.imageUrl = '',
    this.linkUrl = '',
  });

  final int id;
  final String title;
  final String body;
  final String type;
  final bool isRead;
  final String createdAt;
  final String imageUrl;
  final String linkUrl;

  IconDataForType get iconKind {
    final t = type.toLowerCase().trim();
    if (t.contains('order')) return IconDataForType.order;
    if (t.contains('appoint') || t.contains('booking')) {
      return IconDataForType.appointment;
    }
    if (t.contains('offer') || t.contains('promo') || t.contains('coupon')) {
      return IconDataForType.offer;
    }
    return IconDataForType.general;
  }

  String get timeLabel {
    final raw = createdAt.trim();
    if (raw.isEmpty) return '';
    try {
      final normalized = raw.contains('T') ? raw : raw.replaceFirst(' ', 'T');
      final dt = DateTime.tryParse(normalized)?.toLocal();
      if (dt == null) return raw;
      final now = DateTime.now();
      final diff = now.difference(dt);
      if (diff.inMinutes < 1) return 'Just now';
      if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
      if (diff.inHours < 24) return '${diff.inHours}h ago';
      if (diff.inDays < 7) return '${diff.inDays}d ago';
      const months = [
        'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
      ];
      return '${months[dt.month - 1]} ${dt.day}';
    } catch (_) {
      return raw;
    }
  }

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: _parseInt(json['id'] ?? json['notification_id']),
      title: (json['title'] as String?)?.trim() ??
          (json['subject'] as String?)?.trim() ??
          'Notification',
      body: (json['body'] as String?)?.trim() ??
          (json['message'] as String?)?.trim() ??
          (json['description'] as String?)?.trim() ??
          '',
      type: (json['type'] as String?)?.trim() ??
          (json['notification_type'] as String?)?.trim() ??
          '',
      isRead: json['is_read'] == true ||
          json['is_read'] == 1 ||
          json['is_read']?.toString() == '1' ||
          json['read_at'] != null,
      createdAt: json['created_at']?.toString() ??
          json['date']?.toString() ??
          json['sent_at']?.toString() ??
          '',
      imageUrl: normalizeNetworkImageUrl(
        (json['image_url'] as String?) ?? (json['image'] as String?),
      ),
      linkUrl: (json['link_url'] as String?)?.trim() ??
          (json['action_url'] as String?)?.trim() ??
          '',
    );
  }

  static int _parseInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }
}

enum IconDataForType { order, appointment, offer, general }
