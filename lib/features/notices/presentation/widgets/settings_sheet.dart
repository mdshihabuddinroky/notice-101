import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:notice101/app/di/providers.dart';
import 'package:notice101/common/l10n/l10n.dart';
import 'package:notice101/common/style/app_theme.dart';
import 'package:notice101/common/style/theme_provider.dart';
import 'package:notice101/widgets/common/app_chip.dart';

Future<void> showSettingsSheet(BuildContext context) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (_) => const _SettingsSheet(),
);

class _SettingsSheet extends ConsumerWidget {
  const _SettingsSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final m = context.metrics;
    final mode = ref.watch(themeModeControllerProvider);
    final faults = ref.watch(debugFaultsProvider);
    final text = Theme.of(context).textTheme;
    return SingleChildScrollView(
      // the sheet's SafeArea leaves the bottom to us
      padding: EdgeInsets.fromLTRB(m.gutter, 0, m.gutter, m.s24 + MediaQuery.viewPaddingOf(context).bottom),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text(context.t('settings.title'), style: text.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
          ),
          SizedBox(height: m.s24),
          _Label(context.t('settings.language')),
          Wrap(
            spacing: m.s8,
            children: [
              for (final (code, key) in const [('en', 'settings.lang_en'), ('bn', 'settings.lang_bn')])
                AppChip(
                  label: context.t(key),
                  selected: context.locale.languageCode == code,
                  onTap: () => context.setLocale(Locale(code)),
                ),
            ],
          ),
          SizedBox(height: m.s16),
          _Label(context.t('settings.theme')),
          Wrap(
            spacing: m.s8,
            children: [
              for (final (value, key) in const [
                (ThemeMode.system, 'settings.theme_system'),
                (ThemeMode.light, 'settings.theme_light'),
                (ThemeMode.dark, 'settings.theme_dark'),
              ])
                AppChip(
                  label: context.t(key),
                  selected: mode == value,
                  onTap: () => ref.read(themeModeControllerProvider.notifier).set(value),
                ),
            ],
          ),
          SizedBox(height: m.s16),
          _Label(context.t('settings.debug')),
          _FaultSwitch(label: context.t('settings.fail_load'), flag: faults.failNextLoad),
          _FaultSwitch(label: context.t('settings.fail_save'), flag: faults.failNextSave),
          Text(
            context.t('settings.debug_hint'),
            style: text.bodySmall?.copyWith(color: context.colors.mutedInk, height: 1.4),
          ),
        ],
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: context.metrics.s4),
    child: Text(
      text,
      style: Theme.of(context).textTheme.labelLarge
          ?.copyWith(color: context.colors.mutedInk, fontWeight: FontWeight.w700),
    ),
  );
}

class _FaultSwitch extends StatelessWidget {
  const _FaultSwitch({required this.label, required this.flag});

  final String label;
  final ValueNotifier<bool> flag;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<bool>(
    valueListenable: flag,
    builder: (context, on, _) => SwitchListTile.adaptive(
      contentPadding: EdgeInsets.zero,
      title: Text(label),
      value: on,
      activeTrackColor: context.colors.action,
      onChanged: (v) => flag.value = v,
    ),
  );
}
