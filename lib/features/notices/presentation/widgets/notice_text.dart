import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:notice101/common/l10n/l10n.dart';
import 'package:notice101/features/notices/domain/entities/notice.dart';

extension NoticeText on Notice {
  String title(BuildContext context) => context.isBangla ? titleBn : titleEn;

  String body(BuildContext context) => context.isBangla ? bodyBn : bodyEn;

  String categoryLabel(BuildContext context) => context.t('category.${category.name}');

  String? get attachmentName => link == null ? null : Uri.tryParse(link!)?.pathSegments.lastOrNull;
}

String relativeTime(BuildContext context, DateTime at, DateTime now) {
  final diff = now.difference(at);
  if (diff.inMinutes < 1) return context.t('time.now');
  if (diff.inMinutes < 60) return context.t('time.minutes_ago', args: {'n': context.digits(diff.inMinutes)});
  final days = DateTime.utc(now.year, now.month, now.day).difference(DateTime.utc(at.year, at.month, at.day)).inDays;
  if (days <= 0) return context.t('time.hours_ago', args: {'n': context.digits(diff.inHours)});
  if (days == 1) return context.t('time.yesterday');
  final locale = context.locale.toString();
  return days < 7 ? DateFormat.E(locale).format(at) : DateFormat.MMMd(locale).format(at);
}
