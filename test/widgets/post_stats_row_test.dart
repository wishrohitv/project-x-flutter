import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memer_in/features/post/presentation/widgets/post_stats_row.dart';

import '../helpers/fakes.dart';

void main() {
  Future<void> pumpRow(WidgetTester tester, Widget row) =>
      tester.pumpWidget(MaterialApp(home: Scaffold(body: row)));

  testWidgets('shows non-zero stats, quotes included, in one style', (
    tester,
  ) async {
    final post = testPost(
      1,
      repostCount: 1,
      likeCount: 2,
    ).copyWith(quoteCount: 3);

    await pumpRow(tester, PostStatsRow(post: post));

    expect(find.text('1 repost'), findsOneWidget);
    expect(find.text('3 quotes'), findsOneWidget);
    expect(find.text('2 likes'), findsOneWidget);
    expect(find.textContaining('bookmark'), findsNothing);

    final spans = tester
        .widgetList<Text>(
          find.descendant(
            of: find.byType(PostStatsRow),
            matching: find.byType(Text),
          ),
        )
        .map((text) => text.textSpan)
        .whereType<TextSpan>()
        .toList();
    expect(spans, hasLength(3));
    // Same count style and same label style for every stat.
    expect(spans.map((span) => span.children![0].style).toSet(), hasLength(1));
    expect(spans.map((span) => span.children![1].style).toSet(), hasLength(1));
  });

  test('hasStats is false when every count is zero', () {
    expect(PostStatsRow.hasStats(testPost(1)), isFalse);
    expect(PostStatsRow.hasStats(testPost(1).copyWith(quoteCount: 1)), isTrue);
  });
}
