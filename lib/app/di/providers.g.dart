// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(sharedPreferences)
final sharedPreferencesProvider = SharedPreferencesProvider._();

final class SharedPreferencesProvider
    extends $FunctionalProvider<SharedPreferences, SharedPreferences, SharedPreferences>
    with $Provider<SharedPreferences> {
  SharedPreferencesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'sharedPreferencesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$sharedPreferencesHash();

  @$internal
  @override
  $ProviderElement<SharedPreferences> $createElement($ProviderPointer pointer) => $ProviderElement(pointer);

  @override
  SharedPreferences create(Ref ref) {
    return sharedPreferences(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SharedPreferences value) {
    return $ProviderOverride(origin: this, providerOverride: $SyncValueProvider<SharedPreferences>(value));
  }
}

String _$sharedPreferencesHash() => r'cbe12b364b0ddafbfd401419d88d2a87b286bc14';

@ProviderFor(debugFaults)
final debugFaultsProvider = DebugFaultsProvider._();

final class DebugFaultsProvider extends $FunctionalProvider<DebugFaults, DebugFaults, DebugFaults>
    with $Provider<DebugFaults> {
  DebugFaultsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'debugFaultsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$debugFaultsHash();

  @$internal
  @override
  $ProviderElement<DebugFaults> $createElement($ProviderPointer pointer) => $ProviderElement(pointer);

  @override
  DebugFaults create(Ref ref) {
    return debugFaults(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DebugFaults value) {
    return $ProviderOverride(origin: this, providerOverride: $SyncValueProvider<DebugFaults>(value));
  }
}

String _$debugFaultsHash() => r'de59ad5098d229341582f13db4aef6f21a8165b3';
