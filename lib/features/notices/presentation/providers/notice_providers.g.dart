// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notice_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(noticeRepository)
final noticeRepositoryProvider = NoticeRepositoryProvider._();

final class NoticeRepositoryProvider extends $FunctionalProvider<NoticeRepository, NoticeRepository, NoticeRepository>
    with $Provider<NoticeRepository> {
  NoticeRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'noticeRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noticeRepositoryHash();

  @$internal
  @override
  $ProviderElement<NoticeRepository> $createElement($ProviderPointer pointer) => $ProviderElement(pointer);

  @override
  NoticeRepository create(Ref ref) {
    return noticeRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(NoticeRepository value) {
    return $ProviderOverride(origin: this, providerOverride: $SyncValueProvider<NoticeRepository>(value));
  }
}

String _$noticeRepositoryHash() => r'fb8e1c088efbfb0517cef3a3d8977ff0db12c8a4';

@ProviderFor(noticeEvents)
final noticeEventsProvider = NoticeEventsProvider._();

final class NoticeEventsProvider extends $FunctionalProvider<NoticeEvents, NoticeEvents, NoticeEvents>
    with $Provider<NoticeEvents> {
  NoticeEventsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'noticeEventsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noticeEventsHash();

  @$internal
  @override
  $ProviderElement<NoticeEvents> $createElement($ProviderPointer pointer) => $ProviderElement(pointer);

  @override
  NoticeEvents create(Ref ref) {
    return noticeEvents(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(NoticeEvents value) {
    return $ProviderOverride(origin: this, providerOverride: $SyncValueProvider<NoticeEvents>(value));
  }
}

String _$noticeEventsHash() => r'fc73aac92c230c0ed1d848e5409b819d1b09a0f3';
