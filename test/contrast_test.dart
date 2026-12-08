import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice101/common/style/app_colors.dart';

double contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  return (la > lb ? la + 0.05 : lb + 0.05) / (la > lb ? lb + 0.05 : la + 0.05);
}

void main() {
  for (final (name, c) in [('light', AppColors.light), ('dark', AppColors.dark)]) {
    test('$name palette: chip outline reaches 3:1', () {
      expect(contrast(c.outline, c.background), greaterThanOrEqualTo(3));
    });

    test('$name palette: every text pair reaches 4.5:1', () {
      final pairs = <String, (Color, Color)>{
        'ink on background': (c.ink, c.background),
        'ink on unread card': (c.ink, c.unreadCard),
        'muted on unread card': (c.mutedInk, c.unreadCard),
        'read title on read card': (c.readInk, c.readCard),
        'read meta on read card': (c.readMuted, c.readCard),
        'read icon on read tile': (c.readMuted, c.skeleton),
        'action text on background': (c.action, c.background),
        'action text on unread card': (c.action, c.unreadCard),
        'action text on tint': (c.action, c.tint),
        'label on action button': (c.onAction, c.action),
        'muted on background': (c.mutedInk, c.background),
        'snack text': (c.onSnackBar, c.snackBar),
        'snack action': (c.snackAction, c.snackBar),
      };
      for (final entry in pairs.entries) {
        expect(contrast(entry.value.$1, entry.value.$2), greaterThanOrEqualTo(4.5), reason: entry.key);
      }
    });
  }
}
