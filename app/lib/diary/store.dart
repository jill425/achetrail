import 'dart:convert';
import 'dart:io';

import 'package:material_ui/material_ui.dart';

import 'entry.dart';

abstract class EntryStorage {
  Future<List<HeadacheEntry>> load();
  Future<void> save(List<HeadacheEntry> entries);
}

class MemoryStorage implements EntryStorage {
  MemoryStorage([List<HeadacheEntry>? entries]) : saved = [...?entries];

  List<HeadacheEntry> saved;

  @override
  Future<List<HeadacheEntry>> load() async => [...saved];

  @override
  Future<void> save(List<HeadacheEntry> entries) async => saved = [...entries];
}

class FileStorage implements EntryStorage {
  FileStorage(this.file);

  final File file;

  @override
  Future<List<HeadacheEntry>> load() async {
    if (!await file.exists()) return [];
    final rows = jsonDecode(await file.readAsString()) as List;
    return rows.map((row) => HeadacheEntry.fromJson(row as Map<String, dynamic>)).toList();
  }

  @override
  Future<void> save(List<HeadacheEntry> entries) async {
    await file.parent.create(recursive: true);
    await file.writeAsString(jsonEncode(entries.map((e) => e.toJson()).toList()));
  }
}

class DiaryStore extends ChangeNotifier {
  DiaryStore(this.storage);

  final EntryStorage storage;
  List<HeadacheEntry> _entries = [];

  List<HeadacheEntry> get entries => List.unmodifiable(_entries..sort((a, b) => b.date.compareTo(a.date)));

  Future<void> load() async {
    _entries = await storage.load();
    notifyListeners();
  }

  Future<void> add(HeadacheEntry entry) async {
    _entries = [..._entries, entry];
    await storage.save(_entries);
    notifyListeners();
  }
}
