import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:utopia_music/widgets/common/auto_scroll_text.dart';

void main() {
  testWidgets('AutoScrollText stays static for short text and scrolls when overflowing', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 240,
            child: AutoScrollText(text: 'Short Title'),
          ),
        ),
      ),
    );
    expect(find.text('Short Title'), findsOneWidget);
    expect(find.byType(SingleChildScrollView), findsNothing);

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 100,
            child: AutoScrollText(
              text:
                  'A Very Long Track Title That Overflows The Narrow Container Width',
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.byType(SingleChildScrollView), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 3));
  });
}
