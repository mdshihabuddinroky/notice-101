// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notices_notifier.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(Notices)
final noticesProvider = NoticesProvider._();

final class NoticesProvider extends $AsyncNotifierProvider<Notices, NoticeFeed> {
  NoticesProvider._()
    : super(
        from: null,
        argument: null,
        retry: noRetry,
        name: r'noticesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noticesHash();

  @$internal
  @override
  Notices create() => Notices();
}

String _$noticesHash() => r'f43fa7bdd18dcc76a26837d4a3046b6841213ec9';

abstract class _$Notices extends $AsyncNotifier<NoticeFeed> {
  FutureOr<NoticeFeed> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<NoticeFeed>, NoticeFeed>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<NoticeFeed>, NoticeFeed>,
              AsyncValue<NoticeFeed>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
