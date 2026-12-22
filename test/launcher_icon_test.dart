import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Color;

const _res = 'android/app/src/main/res';

Future<ui.Image> _decode(String path) async {
  final codec = await ui.instantiateImageCodec(File(path).readAsBytesSync());
  return (await codec.getNextFrame()).image;
}

Future<ui.Color> _pixel(ui.Image image, double fx, double fy) async {
  final data = (await image.toByteData())!;
  final x = (image.width * fx).round(), y = (image.height * fy).round();
  final i = (y * image.width + x) * 4;
  return ui.Color.fromARGB(
    data.getUint8(i + 3),
    data.getUint8(i),
    data.getUint8(i + 1),
    data.getUint8(i + 2),
  );
}

double _distance(ui.Color a, ui.Color b) =>
    (a.r - b.r).abs() + (a.g - b.g).abs() + (a.b - b.b).abs();

void main() {
  const legacy = {
    'mdpi': 48,
    'hdpi': 72,
    'xhdpi': 96,
    'xxhdpi': 144,
    'xxxhdpi': 192,
  };

  // The launcher icon keeps the emerald and tangerine the user approved,
  // drawn by tool/make_launcher_icons.py; the app's palette moved on.
  const iconGround = Color(0xFF0F5C45);
  const iconMark = Color(0xFFF28C28);

  testWidgets('every density has an emerald icon with a tangerine mark', (
    tester,
  ) async {
    await tester.runAsync(() async {
      for (final MapEntry(key: density, value: size) in legacy.entries) {
        final image = await _decode('$_res/mipmap-$density/ic_launcher.png');
        expect((image.width, image.height), (size, size), reason: density);
        // Near the edge: the emerald ground. Not Flutter's blue logo.
        final ground = await _pixel(image, 0.2, 0.5);
        expect(
          _distance(ground, iconGround),
          lessThan(0.12),
          reason: '$density ground $ground',
        );
        // The cursor bar under "JS" is tangerine.
        final bar = await _pixel(image, 0.5, 0.735);
        expect(
          _distance(bar, iconMark),
          lessThan(0.12),
          reason: '$density bar $bar',
        );
      }
    });
  });

  test('newer Android gets a shaped, themable icon', () {
    final adaptive = File('$_res/mipmap-anydpi-v26/ic_launcher.xml')
        .readAsStringSync();
    expect(adaptive, contains('@color/ic_launcher_background'));
    expect(adaptive, contains('@mipmap/ic_launcher_foreground'));
    expect(adaptive, contains('<monochrome'));
    expect(
      File('$_res/values/ic_launcher_background.xml').readAsStringSync(),
      contains('#0F5C45'),
    );
    for (final density in legacy.keys) {
      expect(
        File('$_res/mipmap-$density/ic_launcher_foreground.png').existsSync(),
        isTrue,
        reason: density,
      );
    }
    expect(
      File('android/app/src/main/ic_launcher-playstore.png').existsSync(),
      isTrue,
    );
  });
}
