import 'package:flutter/material.dart';
import 'package:notice101/common/l10n/l10n.dart';
import 'package:notice101/common/style/app_theme.dart';
import 'package:notice101/widgets/common/skeleton.dart';

class NoticesSkeleton extends StatelessWidget {
  const NoticesSkeleton({super.key, this.rows = 6});

  final int rows;

  @override
  Widget build(BuildContext context) {
    final m = context.metrics;
    return Semantics(
      label: context.t('loading.label'),
      excludeSemantics: true,
      child: Pulse(
        child: Column(
          children: [
            for (var i = 0; i < rows; i++)
              Padding(
                padding: EdgeInsets.only(bottom: m.s12),
                child: Row(
                  children: [
                    SkeletonBox(width: m.hit + m.s4, height: m.hit + m.s4, radius: m.radiusTile),
                    SizedBox(width: m.s12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SkeletonBox(height: 14),
                          SizedBox(height: m.s8),
                          SkeletonBox(width: m.s48 * 2, height: 12),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
