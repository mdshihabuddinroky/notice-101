import 'package:notice101/features/notices/domain/entities/notice.dart';

class NoticeModel {
  const NoticeModel({
    required this.id,
    required this.category,
    required this.titleEn,
    required this.titleBn,
    required this.bodyEn,
    required this.bodyBn,
    required this.publishedAt,
    required this.isRead,
    this.link,
  });

  factory NoticeModel.fromJson(Map<String, dynamic> json) => NoticeModel(
    id: json['id'] as String,
    category: json['category'] as String,
    titleEn: json['title_en'] as String,
    titleBn: json['title_bn'] as String,
    bodyEn: json['body_en'] as String,
    bodyBn: json['body_bn'] as String,
    publishedAt: DateTime.parse(json['published_at'] as String),
    isRead: json['is_read'] as bool,
    link: json['link'] as String?,
  );

  final String id;
  final String category;
  final String titleEn;
  final String titleBn;
  final String bodyEn;
  final String bodyBn;
  final DateTime publishedAt;
  final bool isRead;
  final String? link;

  Map<String, dynamic> toJson() => {
    'id': id,
    'category': category,
    'title_en': titleEn,
    'title_bn': titleBn,
    'body_en': bodyEn,
    'body_bn': bodyBn,
    'published_at': publishedAt.toUtc().toIso8601String(),
    'is_read': isRead,
    'link': ?link,
  };

  NoticeModel copyWith({DateTime? publishedAt, bool? isRead}) => NoticeModel(
    id: id,
    category: category,
    titleEn: titleEn,
    titleBn: titleBn,
    bodyEn: bodyEn,
    bodyBn: bodyBn,
    publishedAt: publishedAt ?? this.publishedAt,
    isRead: isRead ?? this.isRead,
    link: link,
  );

  Notice toEntity() => Notice(
    id: id,
    category: NoticeCategory.values.firstWhere((c) => c.name == category, orElse: () => NoticeCategory.general),
    titleEn: titleEn,
    titleBn: titleBn,
    bodyEn: bodyEn,
    bodyBn: bodyBn,
    publishedAt: publishedAt.toLocal(),
    isRead: isRead,
    link: link,
  );
}
