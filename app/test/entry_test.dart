import 'dart:io';

import 'package:ache_trail/diary/entry.dart';
import 'package:ache_trail/diary/store.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('headache days count each date once', () {
    final entries = [
      HeadacheEntry(day: DateTime(2027, 3, 1, 9), intensity: 3),
      HeadacheEntry(day: DateTime(2027, 3, 1, 18), intensity: 7),
      HeadacheEntry(day: DateTime(2027, 3, 2), intensity: 4),
    ];
    expect(headacheDays(entries, DateTime(2027, 3)), 2);
  });

  test('an entry survives a round trip through JSON', () {
    final entry = HeadacheEntry(day: DateTime(2027, 3, 1), intensity: 6, medicines: const [MedicineClass.triptan]);
    final copy = HeadacheEntry.fromJson(entry.toJson());
    expect(copy.toJson(), entry.toJson());
  });

  test('file storage saves and loads entries', () async {
    final folder = await Directory.systemTemp.createTemp('achetrail');
    final storage = FileStorage(File('${folder.path}/diary.json'));
    expect(await storage.load(), isEmpty);
    await storage.save([HeadacheEntry(day: DateTime(2027, 3, 1), intensity: 2)]);
    expect((await storage.load()).single.intensity, 2);
    await folder.delete(recursive: true);
  });
}
