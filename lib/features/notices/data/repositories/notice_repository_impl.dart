import 'package:dio/dio.dart';
import 'package:notice101/features/notices/data/api/notice_api.dart';
import 'package:notice101/features/notices/domain/entities/failure.dart';
import 'package:notice101/features/notices/domain/entities/notice.dart';
import 'package:notice101/features/notices/domain/repositories/notice_repository.dart';

class NoticeRepositoryImpl implements NoticeRepository {
  const NoticeRepositoryImpl(this._api);

  final NoticeApi _api;

  @override
  Future<NoticeFeed> fetchNotices({bool unreadOnly = false}) => _guard(() async {
    final payload = await _api.getNotices(unreadOnly: unreadOnly);
    return NoticeFeed(
      serverTime: payload.serverTime.toLocal(),
      notices: [for (final n in payload.notices) n.toEntity()],
    );
  });

  @override
  Future<void> markRead(String id) => _guard(() => _api.markRead(id));

  @override
  Future<void> markUnread(String id) => _guard(() => _api.markUnread(id));

  @override
  Future<int> markAllRead() => _guard(_api.markAllRead);

  Future<T> _guard<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on Failure {
      rethrow;
    } on DioException catch (e) {
      throw switch (e.type) {
        DioExceptionType.badResponse => ServerFailure(e.response?.statusCode),
        DioExceptionType.cancel => const UnexpectedFailure(),
        _ => const NetworkFailure(),
      };
    } catch (_) {
      throw const UnexpectedFailure();
    }
  }
}
