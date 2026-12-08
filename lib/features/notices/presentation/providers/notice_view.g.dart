// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notice_view.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(NoticeViewController)
final noticeViewControllerProvider = NoticeViewControllerProvider._();

final class NoticeViewControllerProvider extends $NotifierProvider<NoticeViewController, NoticeView> {
  NoticeViewControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'noticeViewControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noticeViewControllerHash();

  @$internal
  @override
  NoticeViewController create() => NoticeViewController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(NoticeView value) {
    return $ProviderOverride(origin: this, providerOverride: $SyncValueProvider<NoticeView>(value));
  }
}

String _$noticeViewControllerHash() => r'99dbdb501dcf235fa30d8e860e408ccc3f99081d';

abstract class _$NoticeViewController extends $Notifier<NoticeView> {
  NoticeView build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<NoticeView, NoticeView>;
    final element =
        ref.element as $ClassProviderElement<AnyNotifier<NoticeView, NoticeView>, NoticeView, Object?, Object?>;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(visibleNotices)
final visibleNoticesProvider = VisibleNoticesProvider._();

final class VisibleNoticesProvider extends $FunctionalProvider<List<Notice>, List<Notice>, List<Notice>>
    with $Provider<List<Notice>> {
  VisibleNoticesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'visibleNoticesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$visibleNoticesHash();

  @$internal
  @override
  $ProviderElement<List<Notice>> $createElement($ProviderPointer pointer) => $ProviderElement(pointer);

  @override
  List<Notice> create(Ref ref) {
    return visibleNotices(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<Notice> value) {
    return $ProviderOverride(origin: this, providerOverride: $SyncValueProvider<List<Notice>>(value));
  }
}

String _$visibleNoticesHash() => r'30743c9a2999365b9db588a2ea9c07e2fb662501';

@ProviderFor(unreadCount)
final unreadCountProvider = UnreadCountProvider._();

final class UnreadCountProvider extends $FunctionalProvider<int, int, int> with $Provider<int> {
  UnreadCountProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'unreadCountProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$unreadCountHash();

  @$internal
  @override
  $ProviderElement<int> $createElement($ProviderPointer pointer) => $ProviderElement(pointer);

  @override
  int create(Ref ref) {
    return unreadCount(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(origin: this, providerOverride: $SyncValueProvider<int>(value));
  }
}

String _$unreadCountHash() => r'7ad81e28b16749bdc7d0554e1cc64c83c228f970';
