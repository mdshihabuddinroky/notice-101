import 'package:go_router/go_router.dart';
import 'package:notice101/features/notices/presentation/pages/notices_page.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'router.g.dart';

@Riverpod(keepAlive: true)
GoRouter router(Ref ref) {
  final router = GoRouter(
    routes: [GoRoute(path: '/', builder: (context, state) => const NoticesPage())],
  );
  ref.onDispose(router.dispose);
  return router;
}
