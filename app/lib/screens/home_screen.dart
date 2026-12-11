import 'package:material_ui/material_ui.dart';

import '../diary/entry.dart';
import '../diary/moh.dart';
import '../diary/store.dart';
import '../text.dart';
import 'add_entry_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.store, required this.today});

  final DiaryStore store;
  final DateTime Function() today;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(appTitle)),
      floatingActionButton: FloatingActionButton(
        key: const Key('add-entry'),
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => AddEntryScreen(store: store, today: today())),
        ),
        child: const Icon(Icons.add),
      ),
      body: ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          final entries = store.entries;
          final month = today();
          final level = checkMonth(entries, month).level;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(headacheDaysText(headacheDays(entries, month)), style: Theme.of(context).textTheme.headlineSmall),
              Text(medicineDaysText(medicineDays(entries, month, MedicineClass.values.toSet()))),
              if (level != MohLevel.belowThreshold)
                Card(
                  key: const Key('moh-notice'),
                  child: Padding(padding: const EdgeInsets.all(12), child: Text(mohMessages[level]!)),
                ),
              const Divider(),
              if (entries.isEmpty) const Text(noEntries),
              for (final entry in entries)
                ListTile(
                  title: Text(entry.date.toIso8601String().substring(0, 10)),
                  subtitle: Text([intensityText(entry.intensity), ...entry.medicines.map((m) => medicineNames[m]!)].join('・')),
                ),
              const SizedBox(height: 24),
              Text(notMedicalAdvice, style: Theme.of(context).textTheme.bodySmall),
            ],
          );
        },
      ),
    );
  }
}
