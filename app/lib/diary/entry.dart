enum MedicineClass { simpleAnalgesic, triptan, ergot, opioid, combination }

class HeadacheEntry {
  const HeadacheEntry({required this.day, required this.intensity, this.medicines = const []});

  final DateTime day;
  final int intensity;
  final List<MedicineClass> medicines;

  DateTime get date => DateTime(day.year, day.month, day.day);

  Map<String, Object> toJson() => {
        'day': date.toIso8601String().substring(0, 10),
        'intensity': intensity,
        'medicines': medicines.map((m) => m.name).toList(),
      };

  factory HeadacheEntry.fromJson(Map<String, dynamic> json) => HeadacheEntry(
        day: DateTime.parse(json['day'] as String),
        intensity: json['intensity'] as int,
        medicines: (json['medicines'] as List).map((name) => MedicineClass.values.byName(name as String)).toList(),
      );
}

bool inMonth(DateTime day, DateTime month) => day.year == month.year && day.month == month.month;

int headacheDays(Iterable<HeadacheEntry> entries, DateTime month) =>
    entries.where((e) => inMonth(e.date, month)).map((e) => e.date).toSet().length;

int medicineDays(Iterable<HeadacheEntry> entries, DateTime month, Set<MedicineClass> classes) => entries
    .where((e) => inMonth(e.date, month) && e.medicines.any(classes.contains))
    .map((e) => e.date)
    .toSet()
    .length;
