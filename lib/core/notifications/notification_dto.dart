class NotificationDto {
  final String id;
  final String notificationType;
  final String notificationChannel;
  final String title;
  final String body;
  final String? payload;
  final bool isRead;
  final DateTime? createdAt;
  final String? createdBy;
  final DateTime? updatedAt;
  final String? updatedBy;
  final bool isSoftDeleted;

  NotificationDto({
    required this.id,
    required this.notificationType,
    required this.notificationChannel,
    required this.title,
    required this.body,
    this.payload,
    required this.isRead,
    this.createdAt,
    this.createdBy,
    this.updatedAt,
    this.updatedBy,
    required this.isSoftDeleted,
  });

  factory NotificationDto.fromJson(Map<String, dynamic> json) {
    return NotificationDto(
      id: json['id']?.toString() ?? '',
      notificationType: json['notificationType'] ?? '',
      notificationChannel: json['notificationChannel'] ?? '',
      title: json['title'] ?? '',
      body: json['body'] ?? '',
      payload: json['payload'],
      isRead: json['isRead'] ?? false,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'])
          : null,
      createdBy: json['createdBy'],
      updatedAt: json['updatedAt'] != null
          ? DateTime.tryParse(json['updatedAt'])
          : null,
      updatedBy: json['updatedBy'],
      isSoftDeleted: json['isSoftDeleted'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'notificationType': notificationType,
      'notificationChannel': notificationChannel,
      'title': title,
      'body': body,
      'payload': payload,
      'isRead': isRead,
      'createdAt': createdAt?.toIso8601String(),
      'createdBy': createdBy,
      'updatedAt': updatedAt?.toIso8601String(),
      'updatedBy': updatedBy,
      'isSoftDeleted': isSoftDeleted,
    };
  }
}