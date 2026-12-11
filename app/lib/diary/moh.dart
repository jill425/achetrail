import 'entry.dart';

enum MohLevel { belowThreshold, nearThreshold, overThreshold }

const simpleAnalgesicThreshold = 15;
const otherAcuteThreshold = 10;
const nearMargin = 3;
const sustainedMonths = 3;

const otherAcuteClasses = {MedicineClass.triptan, MedicineClass.ergot, MedicineClass.opioid, MedicineClass.combination};

class MohCheck {
  const MohCheck({
    required this.simpleAnalgesicDays,
    required this.otherAcuteDays,
    required this.allAcuteDays,
    required this.classesUsed,
  });

  final int simpleAnalgesicDays;
  final int otherAcuteDays;
  final int allAcuteDays;
  final int classesUsed;

  MohLevel get level {
    if (simpleAnalgesicDays >= simpleAnalgesicThreshold || otherAcuteDays >= otherAcuteThreshold || allAcuteDays >= otherAcuteThreshold && classesUsed > 1) {
      return MohLevel.overThreshold;
    }
    if (simpleAnalgesicDays >= simpleAnalgesicThreshold - nearMargin || otherAcuteDays >= otherAcuteThreshold - nearMargin) {
      return MohLevel.nearThreshold;
    }
    return MohLevel.belowThreshold;
  }
}

MohCheck checkMonth(Iterable<HeadacheEntry> entries, DateTime month) => MohCheck(
      simpleAnalgesicDays: medicineDays(entries, month, {MedicineClass.simpleAnalgesic}),
      otherAcuteDays: medicineDays(entries, month, otherAcuteClasses),
      allAcuteDays: medicineDays(entries, month, MedicineClass.values.toSet()),
      classesUsed: entries.where((e) => inMonth(e.date, month)).expand((e) => e.medicines).toSet().length,
    );

int monthsOverThresholdInARow(Iterable<HeadacheEntry> entries, DateTime month) {
  var count = 0;
  var current = DateTime(month.year, month.month);
  while (checkMonth(entries, current).level == MohLevel.overThreshold) {
    count++;
    current = DateTime(current.year, current.month - 1);
  }
  return count;
}

bool sustainedOverThreshold(Iterable<HeadacheEntry> entries, DateTime month) =>
    monthsOverThresholdInARow(entries, month) >= sustainedMonths;
