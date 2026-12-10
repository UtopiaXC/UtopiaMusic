import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:utopia_music/widgets/common/mobile_bottom_sheet.dart';

void main() {
  testWidgets(
    'MobileDraggableSheet renders handle bar, expands upward, and auto-dismisses below min height',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () {
                  showMobileBottomSheet(
                    context: context,
                    minChildSize: 0.5,
                    builder: (_, scrollController) => ListView.builder(
                      controller: scrollController,
                      itemCount: 20,
                      itemBuilder: (_, i) => ListTile(title: Text('Row $i')),
                    ),
                  );
                },
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      expect(find.byType(MobileDraggableSheet), findsOneWidget);
      expect(find.text('Row 0'), findsOneWidget);

      final initialBox = tester.getRect(
        find.byType(DraggableScrollableSheet),
      );
      final screenHeight = tester.getSize(find.byType(Scaffold)).height;
      // Starts around 0.5 of screen height
      expect(initialBox.height, closeTo(screenHeight * 0.5, 40));

      // Drag the top handle bar upward -> expands toward top of screen
      final handleStart = Offset(initialBox.center.dx, initialBox.top + 12);
      await tester.dragFrom(handleStart, Offset(0, -screenHeight * 0.35));
      await tester.pumpAndSettle();

      final expandedBox = tester.getRect(
        find.byType(DraggableScrollableSheet),
      );
      expect(expandedBox.height, greaterThan(initialBox.height + 100));

      // Drag handle downward below minChildSize -> auto-dismisses
      final expandedHandle = Offset(expandedBox.center.dx, expandedBox.top + 12);
      await tester.dragFrom(expandedHandle, Offset(0, screenHeight * 0.55));
      await tester.pumpAndSettle();

      expect(find.byType(MobileDraggableSheet), findsNothing);
    },
  );

  testWidgets(
    'MobileDraggableSheet honors minChildHeight to fit compact sheets without excessive empty area',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () {
                  showMobileBottomSheet(
                    context: context,
                    minChildSize: 0.28,
                    minChildHeight: 226.0,
                    builder: (_, scrollController) => ListView(
                      controller: scrollController,
                      padding: EdgeInsets.zero,
                      children: const [SizedBox(height: 187, child: Text('Compact Content'))],
                    ),
                  );
                },
                child: const Text('Open Compact'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open Compact'));
      await tester.pumpAndSettle();

      final sheetBox = tester.getRect(find.byType(DraggableScrollableSheet));
      expect(sheetBox.height, closeTo(226.0, 20.0));

      // Still drags upward smoothly toward top of screen
      final screenHeight = tester.getSize(find.byType(Scaffold)).height;
      await tester.dragFrom(
        Offset(sheetBox.center.dx, sheetBox.top + 12),
        Offset(0, -screenHeight * 0.4),
      );
      await tester.pumpAndSettle();
      final expandedBox = tester.getRect(find.byType(DraggableScrollableSheet));
      expect(expandedBox.height, greaterThan(sheetBox.height + 100));
    },
  );
}
