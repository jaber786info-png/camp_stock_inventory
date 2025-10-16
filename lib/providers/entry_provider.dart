import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/entry.dart';

class EntryProvider with ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper.instance;
  List<Entry> _entries = [];
  bool _isLoading = false;
  String? _searchQuery;
  String? _filterType;

  List<Entry> get entries => _entries;
  bool get isLoading => _isLoading;

  Future<void> loadEntries({String? search, String? filter}) async {
    _isLoading = true;
    _searchQuery = search;
    _filterType = filter;
    notifyListeners();

    _entries = await _db.getEntries(search: search, filter: filter);
    _isLoading = false;
    notifyListeners();
  }

  Future<void> addEntry(Entry entry) async {
    await _db.insertEntry(entry);
    await loadEntries(search: _searchQuery, filter: _filterType);
  }

  Future<void> deleteEntry(int id) async {
    await _db.deleteEntry(id);
    await loadEntries(search: _searchQuery, filter: _filterType);
  }

  Future<Entry?> getEntry(int id) async {
    return await _db.getEntry(id);
  }

  Future<List<Entry>> getUnsyncedEntries() async {
    return await _db.getUnsyncedEntries();
  }

  Future<void> updateEntrySyncStatus(int id, bool synced) async {
    await _db.updateEntrySyncStatus(id, synced);
    await loadEntries(search: _searchQuery, filter: _filterType);
  }

  Future<Map<String, int>> getSyncStats() async {
    return await _db.getSyncStats();
  }
}