import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const forbidden = ['診斷', '治療', '預測你', '你會偏頭痛', '你即將', 'diagnos', 'treatment'];

void main() {
  test('app text makes no diagnostic or treatment claims', () {
    final files = Directory('lib').listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.dart'));
    final hits = [
      for (final file in files)
        for (final word in forbidden)
          if (file.readAsStringSync().contains(word)) '${file.path}: $word',
    ];
    expect(hits, isEmpty);
  });
}
