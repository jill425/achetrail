import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

import 'diary/store.dart';
import 'screens/home_screen.dart';
import 'text.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final folder = await getApplicationSupportDirectory();
  final store = DiaryStore(FileStorage(File('${folder.path}/diary.json')));
  await store.load();
  runApp(AcheTrailApp(store: store, today: DateTime.now));
}

class AcheTrailApp extends StatelessWidget {
  const AcheTrailApp({super.key, required this.store, required this.today});

  final DiaryStore store;
  final DateTime Function() today;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: appTitle,
      theme: ThemeData(colorSchemeSeed: Colors.indigo),
      home: HomeScreen(store: store, today: today),
    );
  }
}
