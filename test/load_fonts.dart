import 'dart:io';

import 'package:flutter/services.dart';

/// Tests draw text as wide boxes unless the app's fonts are loaded.
Future<void> loadAppFonts() async {
  Future<void> load(String family, List<String> paths) async {
    final loader = FontLoader(family);
    for (final path in paths) {
      loader.addFont(File(path).readAsBytes().then(ByteData.sublistView));
    }
    await loader.load();
  }

  final icons = '${Platform.environment['FLUTTER_ROOT']}'
      '/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf';
  await load('Changa', ['assets/fonts/Changa-700.ttf']);
  await load('ReadexPro', [for (final w in [400, 500, 600]) 'assets/fonts/ReadexPro-$w.ttf']);
  if (File(icons).existsSync()) await load('MaterialIcons', [icons]);
}
