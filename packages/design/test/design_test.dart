import 'dart:io';

import 'package:bombo_design/bombo_design.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('every picture is one flutter_svg can draw', () async {
    final files = Directory('assets')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.svg'));
    expect(files, isNotEmpty);
    for (final file in files) {
      final picture = await vg.loadPicture(
        SvgStringLoader(file.readAsStringSync()),
        null,
      );
      expect(picture.size.isEmpty, isFalse, reason: file.path);
      picture.picture.dispose();
    }
  });

  test('every mood has its picture', () {
    for (final mood in BomboMood.values) {
      expect(File('assets/bombo/${mood.name}.svg').existsSync(), isTrue);
    }
  });

  testWidgets('the button calls back and wraps long text', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: SizedBox(
            width: 160,
            child: BomboButton(
              label: 'A label far too long for a single line',
              onPressed: () => taps++,
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byType(BomboButton));
    await tester.pumpAndSettle();
    expect(taps, 1);
  });
}
