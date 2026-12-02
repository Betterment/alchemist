import 'dart:ui' as ui;

import 'package:alchemist/src/golden_test_runner.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _TextCustomPainter extends CustomPainter {
  const _TextCustomPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paragraphBuilder = ui.ParagraphBuilder(ui.ParagraphStyle())
      ..pushStyle(ui.TextStyle(color: const Color(0xFF0000FF)))
      ..addText('blue text');
    final paragraph = paragraphBuilder.build()
      ..layout(ui.ParagraphConstraints(width: size.width));
    canvas.drawParagraph(paragraph, Offset.zero);
  }

  @override
  bool shouldRepaint(covariant _TextCustomPainter oldDelegate) {
    return true;
  }
}

void main() {
  group('BlockedTextPaintingContext', () {
    const goldenFilePath = 'blocked_text_image_reference.png';

    Future<void> setUpSurface(WidgetTester tester) async {
      final originalSize = tester.view.physicalSize;
      const adjustedSize = Size(250, 100);

      tester.view.physicalSize = adjustedSize;
      await tester.binding.setSurfaceSize(adjustedSize);
      tester.view.devicePixelRatio = 1.0;

      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(() => tester.binding.setSurfaceSize(originalSize));
      addTearDown(tester.view.resetDevicePixelRatio);
    }

    Widget buildSubject({Key? key}) {
      return MaterialApp(
        key: key,
        debugShowCheckedModeBanner: false,
        home: const Scaffold(
          backgroundColor: Color(0x0f000000),
          body: Padding(
            padding: EdgeInsets.all(8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('black text', style: TextStyle(color: Color(0xFF000000))),
                SizedBox(height: 3),
                Text('red text', style: TextStyle(color: Color(0xFFFF0000))),
                SizedBox(height: 3),
                CustomPaint(painter: _TextCustomPainter(), size: Size(250, 20)),
              ],
            ),
          ),
        ),
      );
    }

    testWidgets('paints paragraphs in colored blocks', (tester) async {
      await setUpSurface(tester);

      const rootKey = Key('root');
      await tester.pumpWidget(buildSubject(key: rootKey));

      final image = await goldenTestAdapter.getBlockedTextImage(
        finder: find.byKey(rootKey),
        tester: tester,
      );

      await expectLater(image, matchesGoldenFile(goldenFilePath));
    });

    testWidgets('paints editable text in its text color', (tester) async {
      await setUpSurface(tester);

      const rootKey = Key('root');
      const red = Color(0xFFFF0000);
      await tester.pumpWidget(
        MaterialApp(
          key: rootKey,
          home: Scaffold(
            body: TextFormField(
              initialValue: 'red text',
              style: const TextStyle(color: red),
            ),
          ),
        ),
      );

      final image = await goldenTestAdapter.getBlockedTextImage(
        finder: find.byKey(rootKey),
        tester: tester,
      );
      addTearDown(image.dispose);
      final bytes = await tester.runAsync(image.toByteData);
      final pixels = bytes!.buffer.asUint8List();

      var hasRedPixel = false;
      for (var i = 0; i < pixels.length; i += 4) {
        if (pixels[i] == 0xFF && pixels[i + 1] == 0 && pixels[i + 2] == 0) {
          hasRedPixel = true;
          break;
        }
      }
      expect(hasRedPixel, isTrue);
    });
  });
}
