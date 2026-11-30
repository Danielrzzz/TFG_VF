import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:origame/screens/tutorial_detail_screen.dart';
import 'package:origame/widgets/fullscreen_image_viewer.dart';

import 'fixtures/test_tutorials.dart';

void main() {
  testWidgets('tap on tutorial hero image opens fullscreen with close button',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: TutorialDetailScreen(
          tutorial: testTutorials.first,
          isSaved: false,
          isCompleted: false,
          isDownloaded: false,
          onToggleSaved: () {},
          onDownload: () async {},
          onDeleteDownload: () async {},
          onComplete: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(FullscreenImageViewer), findsNothing);

    await tester.tap(find.bySemanticsLabel('Ver imagen a pantalla completa'));
    await tester.pumpAndSettle();

    expect(find.byType(FullscreenImageViewer), findsOneWidget);
    expect(find.byTooltip('Cerrar'), findsOneWidget);

    await tester.tap(find.byTooltip('Cerrar'));
    await tester.pumpAndSettle();

    expect(find.byType(FullscreenImageViewer), findsNothing);
  });
}
