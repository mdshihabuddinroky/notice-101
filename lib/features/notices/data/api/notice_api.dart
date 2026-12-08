import 'package:dio/dio.dart';
import 'package:notice101/features/notices/data/models/notice_model.dart';

typedef NoticesPayload = ({DateTime serverTime, List<NoticeModel> notices});

class NoticeApi {
  const NoticeApi(this._dio);

  final Dio _dio;

  Future<NoticesPayload> getNotices({bool unreadOnly = false}) async {
    final res = await _dio.get<Map<String, dynamic>>(
      '/notices',
      queryParameters: unreadOnly ? {'filter': 'unread'} : null,
    );
    final data = res.data!;
    return (
      serverTime: DateTime.parse(data['server_time'] as String),
      notices: [
        for (final item in data['notices'] as List<dynamic>) NoticeModel.fromJson(item as Map<String, dynamic>),
      ],
    );
  }

  Future<void> markRead(String id) => _dio.post<void>('/notices/$id/read');

  Future<void> markUnread(String id) => _dio.post<void>('/notices/$id/unread');

  Future<int> markAllRead() async {
    final res = await _dio.post<Map<String, dynamic>>('/notices/read-all');
    return res.data!['updated'] as int;
  }
}
