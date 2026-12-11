import 'package:ache_trail/diary/entry.dart';
import 'package:ache_trail/diary/moh.dart';
import 'package:flutter_test/flutter_test.dart';

List<HeadacheEntry> daysWith(int count, List<MedicineClass> medicines, {int month = 3, int year = 2027}) =>
    [for (var d = 1; d <= count; d++) HeadacheEntry(day: DateTime(year, month, d), intensity: 5, medicines: medicines)];

final march = DateTime(2027, 3);

void main() {
  test('simple analgesic on 14 days is near the threshold', () {
    expect(checkMonth(daysWith(14, [MedicineClass.simpleAnalgesic]), march).level, MohLevel.nearThreshold);
  });

  test('simple analgesic on 15 days is over the threshold', () {
    expect(checkMonth(daysWith(15, [MedicineClass.simpleAnalgesic]), march).level, MohLevel.overThreshold);
  });

  test('simple analgesic on 11 days is below the threshold', () {
    expect(checkMonth(daysWith(11, [MedicineClass.simpleAnalgesic]), march).level, MohLevel.belowThreshold);
  });

  test('triptan on 9 days is near and on 10 days is over the threshold', () {
    expect(checkMonth(daysWith(9, [MedicineClass.triptan]), march).level, MohLevel.nearThreshold);
    expect(checkMonth(daysWith(10, [MedicineClass.triptan]), march).level, MohLevel.overThreshold);
  });

  test('two classes together on 10 days are over the threshold', () {
    final entries = [
      ...daysWith(6, [MedicineClass.simpleAnalgesic]),
      for (var d = 7; d <= 10; d++) HeadacheEntry(day: DateTime(2027, 3, d), intensity: 5, medicines: [MedicineClass.triptan]),
    ];
    expect(checkMonth(entries, march).level, MohLevel.overThreshold);
  });

  test('two doses on the same day count as one day', () {
    final entries = [
      HeadacheEntry(day: DateTime(2027, 3, 1, 8), intensity: 5, medicines: [MedicineClass.triptan]),
      HeadacheEntry(day: DateTime(2027, 3, 1, 20), intensity: 6, medicines: [MedicineClass.triptan]),
    ];
    expect(checkMonth(entries, march).otherAcuteDays, 1);
  });

  test('days in other months are not counted', () {
    final entries = [...daysWith(10, [MedicineClass.triptan], month: 2), ...daysWith(2, [MedicineClass.triptan])];
    expect(checkMonth(entries, march).otherAcuteDays, 2);
  });

  test('three months over the threshold in a row is sustained, across a year change', () {
    final entries = [
      ...daysWith(10, [MedicineClass.triptan], month: 11, year: 2026),
      ...daysWith(10, [MedicineClass.triptan], month: 12, year: 2026),
      ...daysWith(10, [MedicineClass.triptan], month: 1, year: 2027),
    ];
    expect(monthsOverThresholdInARow(entries, DateTime(2027, 1)), 3);
    expect(sustainedOverThreshold(entries, DateTime(2027, 1)), isTrue);
    expect(sustainedOverThreshold(entries, DateTime(2026, 12)), isFalse);
  });
}
