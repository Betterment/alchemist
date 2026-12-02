import 'package:alchemist/alchemist.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('smoke test', () {
    goldenTest(
      'succeeds for text field with a custom text color',
      fileName: 'text_field_text_color_smoke_test',
      builder: () => SizedBox(
        width: 200,
        child: TextFormField(
          initialValue: 'value',
          style: const TextStyle(color: Colors.red),
        ),
      ),
    );
  });
}
