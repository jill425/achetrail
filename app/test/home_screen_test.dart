import 'package:ache_trail/diary/entry.dart';
import 'package:ache_trail/diary/store.dart';
import 'package:ache_trail/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

DateTime fixedToday() => DateTime(2027, 3, 20);

Future<DiaryStore> storeWith(List<HeadacheEntry> entries) async {
  final store = DiaryStore(MemoryStorage(entries));
  await store.load();
  return store;
}

void main() {
  testWidgets('adding an entry updates the monthly counts', (tester) async {
    final store = await storeWith([]);
    await tester.pumpWidget(AcheTrailApp(store: store, today: fixedToday));
    expect(find.text('本月頭痛 0 天'), findsOneWidget);

    await tester.tap(find.byKey(const Key('add-entry')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('medicine-triptan')));
    await tester.tap(find.byKey(const Key('save')));
    await tester.pumpAndSettle();

    expect(find.text('本月頭痛 1 天'), findsOneWidget);
    expect(find.text('本月吃止痛藥 1 天'), findsOneWidget);
    expect((store.storage as MemoryStorage).saved, hasLength(1));
  });

  testWidgets('the medicine notice shows when triptan days reach the threshold', (tester) async {
    final store = await storeWith([
      for (var d = 1; d <= 10; d++) HeadacheEntry(day: DateTime(2027, 3, d), intensity: 5, medicines: const [MedicineClass.triptan]),
    ]);
    await tester.pumpWidget(AcheTrailApp(store: store, today: fixedToday));
    expect(find.byKey(const Key('moh-notice')), findsOneWidget);
  });

  testWidgets('no medicine notice shows for a light month', (tester) async {
    final store = await storeWith([HeadacheEntry(day: DateTime(2027, 3, 1), intensity: 5)]);
    await tester.pumpWidget(AcheTrailApp(store: store, today: fixedToday));
    expect(find.byKey(const Key('moh-notice')), findsNothing);
  });
}
