import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice101/features/notices/presentation/pages/notices_page.dart';
import 'package:notice101/features/notices/presentation/providers/notices_notifier.dart';
import 'package:notice101/features/notices/domain/entities/notice.dart';
import 'package:notice101/features/notices/presentation/widgets/notices_skeleton.dart';

import 'helpers/fakes.dart';
import 'helpers/pump_app.dart';

void main() {
  setUpAll(() => WidgetController.hitTestWarningShouldBeFatal = true);

  FakeRepository repoWith(List<Notice> notices) => FakeRepository(feedOf(notices));

  final sample = [
    notice('a', category: NoticeCategory.exams, hoursAgo: 2),
    notice('b', category: NoticeCategory.classes, hoursAgo: 30, read: true),
    notice('c', hoursAgo: 60, link: 'https://example.com/files/routine.pdf'),
  ];

  testWidgets('shows the skeleton while loading, not the list', (tester) async {
    final repo = repoWith(sample)..fetchGate = Completer<void>();
    await pumpApp(tester, repo);

    expect(find.byType(NoticesSkeleton), findsOneWidget);
    expect(find.text('Title a'), findsNothing);
    expect(find.text('Notices'), findsOneWidget);
  });

  testWidgets('shows the empty state, and pull to refresh works on it', (tester) async {
    final repo = repoWith([]);
    await pumpApp(tester, repo);
    expect(find.text('No notices yet'), findsOneWidget);

    repo.feed = feedOf([notice('a')]);
    await tester.fling(find.byType(CustomScrollView), const Offset(0, 400), 1500);
    await tester.pumpAndSettle();
    expect(repo.fetchCalls, 2);
    expect(find.text('Title a'), findsOneWidget);
  });

  testWidgets('shows the error state without raw errors, and Retry loads the list', (tester) async {
    final repo = repoWith(sample)..failFetch = true;
    await pumpApp(tester, repo);
    expect(find.text("Couldn't load notices"), findsOneWidget);
    expect(find.textContaining('Failure'), findsNothing);

    repo.failFetch = false;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('Title a'), findsOneWidget);
    expect(find.text("Couldn't load notices"), findsNothing);
  });

  testWidgets('Retry goes back to the skeleton, and a second reload does not fetch again', (tester) async {
    final repo = repoWith(sample)..failFetch = true;
    await pumpApp(tester, repo);
    expect(find.byType(NoticesSkeleton), findsNothing);

    repo.failFetch = false;
    repo.fetchGate = Completer<void>();
    await tester.tap(find.text('Retry'));
    await tester.pump();
    expect(find.byType(NoticesSkeleton), findsOneWidget);
    expect(find.text("Couldn't load notices"), findsNothing);

    final calls = repo.fetchCalls;
    final container = ProviderScope.containerOf(tester.element(find.byType(NoticesPage)));
    await container.read(noticesProvider.notifier).reload();
    expect(repo.fetchCalls, calls);

    repo.fetchGate!.complete();
    await tester.pumpAndSettle();
    expect(find.text('Title a'), findsOneWidget);
  });

  testWidgets('a failed pull to refresh on the error panel tells the user', (tester) async {
    final repo = repoWith(sample)..failFetch = true;
    await pumpApp(tester, repo);

    await tester.fling(find.byType(CustomScrollView), const Offset(0, 400), 1500);
    await tester.pumpAndSettle();
    expect(find.text("Couldn't load notices"), findsOneWidget);
    expect(find.text("Still couldn't load notices."), findsOneWidget);
  });

  testWidgets('chips and Mark all read are hidden until there is a list', (tester) async {
    await pumpApp(tester, repoWith([]));
    expect(find.text('No notices yet'), findsOneWidget);
    expect(find.text('Unread'), findsNothing);
    expect(find.text('Mark all read'), findsNothing);
  });

  testWidgets('collapsing keeps the text while it animates out', (tester) async {
    await pumpApp(tester, repoWith(sample), reduceMotion: false);
    await tester.pump(const Duration(seconds: 2));

    await tester.tap(find.text('Title a'));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('Body of a'), findsOneWidget);

    await tester.tap(find.text('Title a'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Body of a'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('Body of a'), findsNothing);
  });

  testWidgets('the expanded notice has a visible mark as unread button', (tester) async {
    final repo = repoWith(sample);
    await pumpApp(tester, repo);

    await tester.tap(find.text('Title a'));
    await tester.pumpAndSettle();
    expect(find.text('1'), findsOneWidget);

    await tester.tap(find.text('Mark as unread'));
    await tester.pumpAndSettle();
    expect(find.text('2'), findsOneWidget);
    expect(find.text('Mark as read'), findsOneWidget);
  });

  testWidgets('a failed pull to refresh keeps the list and shows a snackbar', (tester) async {
    final repo = repoWith(sample);
    await pumpApp(tester, repo);

    repo.failFetch = true;
    await tester.fling(find.byType(CustomScrollView), const Offset(0, 400), 1500);
    await tester.pumpAndSettle();
    expect(find.text('Title a'), findsOneWidget);
    expect(find.textContaining("Couldn't refresh"), findsOneWidget);
  });

  testWidgets('opening a notice expands it, reads it and drops the badge at once', (tester) async {
    final repo = repoWith(sample);
    await pumpApp(tester, repo);
    expect(find.text('2'), findsOneWidget);
    expect(find.text('New'), findsNWidgets(2));
    expect(find.text('Body of a'), findsNothing);

    await tester.tap(find.text('Title a'));
    await tester.pumpAndSettle();
    expect(find.text('Body of a'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
    expect(find.text('New'), findsOneWidget);
    expect(repo.saveCalls, 1);

    await tester.tap(find.text('Title a'));
    await tester.pumpAndSettle();
    expect(find.text('Body of a'), findsNothing);
    expect(repo.saveCalls, 1);
  });

  testWidgets('shows an attachment chip for a notice with a link', (tester) async {
    await pumpApp(tester, repoWith(sample));
    await tester.tap(find.text('Title c'));
    await tester.pumpAndSettle();
    expect(find.textContaining('routine.pdf'), findsOneWidget);
  });

  testWidgets('a failed save rolls back, offers RETRY and the New label returns', (tester) async {
    final repo = repoWith(sample)..failSave = true;
    await pumpApp(tester, repo);

    await tester.tap(find.text('Title a'));
    await tester.pumpAndSettle();
    expect(find.text("Couldn't mark as read"), findsOneWidget);
    expect(find.text('RETRY'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    expect(find.text('New'), findsNWidgets(2));

    repo.failSave = false;
    await tester.tap(find.text('RETRY'));
    await tester.pumpAndSettle();
    expect(find.text('1'), findsOneWidget);
  });

  testWidgets('several failures show one snackbar, not a queue', (tester) async {
    final repo = repoWith(sample)..failSave = true;
    await pumpApp(tester, repo);

    await tester.tap(find.text('Title a'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Title c'));
    await tester.pumpAndSettle();
    expect(find.text("Couldn't mark as read"), findsOneWidget);
  });

  testWidgets('Mark all read clears the badge and then hides itself', (tester) async {
    final repo = repoWith(sample);
    await pumpApp(tester, repo);

    await tester.tap(find.text('Mark all read'));
    await tester.pumpAndSettle();
    expect(find.text('New'), findsNothing);
    expect(find.text('Mark all read'), findsNothing);
    expect(repo.saveCalls, 1);
  });

  testWidgets('the Unread filter says caught up, and keeps a just-opened notice until collapsed', (tester) async {
    final repo = repoWith([notice('a'), notice('b', read: true)]);
    await pumpApp(tester, repo);

    await tester.tap(find.text('Unread'));
    await tester.pumpAndSettle();
    expect(find.text('Title b'), findsNothing);

    await tester.tap(find.text('Title a'));
    await tester.pumpAndSettle();
    expect(find.text('Title a'), findsOneWidget);
    expect(find.text('Body of a'), findsOneWidget);

    await tester.tap(find.text('Title a'));
    await tester.pumpAndSettle();
    expect(find.text("You're all caught up"), findsOneWidget);
  });

  testWidgets('an empty category has its own friendly text', (tester) async {
    await pumpApp(tester, repoWith([notice('a')]));
    await tester.tap(find.text('Exams'));
    await tester.pumpAndSettle();
    expect(find.text('Nothing in Exams'), findsOneWidget);
    expect(find.text('No notices yet'), findsNothing);
  });

  testWidgets('switching language is live and does not fetch again', (tester) async {
    final repo = repoWith(sample);
    await pumpApp(tester, repo);

    await tester.tap(find.byIcon(Icons.tune_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.text('বাংলা'));
    await tester.pumpAndSettle();

    expect(find.text('Title a'), findsNothing);
    expect(find.text('ভাষা'), findsOneWidget);
    expect(repo.fetchCalls, 1);
  });

  for (final language in ['en', 'bn']) {
    testWidgets('nothing overflows at 320x568 with text scale 1.5 ($language)', (tester) async {
      final repo = repoWith(sample);
      await pumpApp(tester, repo, language: language, size: const Size(320, 568), textScale: 1.5);
      expect(tester.takeException(), isNull);

      final titleC = find.text(language == 'en' ? 'Title c' : 'শিরোনাম c');
      final scrollable = find.descendant(of: find.byType(CustomScrollView), matching: find.byType(Scrollable));
      await tester.scrollUntilVisible(titleC, 100, scrollable: scrollable);
      await tester.ensureVisible(titleC);
      await tester.pumpAndSettle();
      await tester.tap(titleC);
      await tester.pumpAndSettle();
      expect(find.textContaining('routine.pdf'), findsOneWidget);
      final titleA = find.text(language == 'en' ? 'Title a' : 'শিরোনাম a');
      tester.state<ScrollableState>(scrollable).position.jumpTo(0);
      await tester.pumpAndSettle();
      await tester.tap(titleA);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      repo.failFetch = true;
      await tester.fling(find.byType(CustomScrollView), const Offset(0, 400), 1500);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('error, empty and settings fit at 320x568 with text scale 1.5 ($language)', (tester) async {
      final repo = repoWith(sample)..failFetch = true;
      await pumpApp(tester, repo, language: language, size: const Size(320, 568), textScale: 1.5);
      expect(tester.takeException(), isNull);

      repo.failFetch = false;
      repo.feed = feedOf([]);
      await tester.tap(find.text(language == 'en' ? 'Retry' : 'আবার চেষ্টা করুন'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tester.tap(find.byIcon(Icons.tune_rounded));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
}
