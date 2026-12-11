import 'package:material_ui/material_ui.dart';

import '../diary/entry.dart';
import '../diary/store.dart';
import '../text.dart';

class AddEntryScreen extends StatefulWidget {
  const AddEntryScreen({super.key, required this.store, required this.today});

  final DiaryStore store;
  final DateTime today;

  @override
  State<AddEntryScreen> createState() => _AddEntryScreenState();
}

class _AddEntryScreenState extends State<AddEntryScreen> {
  late DateTime day = widget.today;
  int intensity = 5;
  final Set<MedicineClass> medicines = {};

  Future<void> pickDay() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: day,
      firstDate: widget.today.subtract(const Duration(days: 90)),
      lastDate: widget.today,
    );
    if (picked != null) setState(() => day = picked);
  }

  Future<void> save() async {
    await widget.store.add(HeadacheEntry(day: day, intensity: intensity, medicines: medicines.toList()));
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(addEntryTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ListTile(
            title: const Text(dayLabel),
            subtitle: Text(day.toIso8601String().substring(0, 10)),
            onTap: pickDay,
          ),
          Text('$intensityLabel：$intensity'),
          Slider(
            key: const Key('intensity'),
            value: intensity.toDouble(),
            max: 10,
            divisions: 10,
            label: '$intensity',
            onChanged: (value) => setState(() => intensity = value.round()),
          ),
          const Text(medicinesLabel),
          Wrap(
            spacing: 8,
            children: [
              for (final medicine in MedicineClass.values)
                FilterChip(
                  key: Key('medicine-${medicine.name}'),
                  label: Text(medicineNames[medicine]!),
                  selected: medicines.contains(medicine),
                  onSelected: (on) => setState(() => on ? medicines.add(medicine) : medicines.remove(medicine)),
                ),
            ],
          ),
          const SizedBox(height: 24),
          FilledButton(key: const Key('save'), onPressed: save, child: const Text(saveLabel)),
        ],
      ),
    );
  }
}
