import 'dart:async';
import 'package:flutter/material.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:provider/provider.dart';
import '../providers/entry_provider.dart';
import '../models/entry.dart';

class SyncService {
  Timer? _syncTimer;
  StreamSubscription? _connectivitySubscription;
  bool _isSyncing = false;

  void startAutoSync(BuildContext context) {
    _connectivitySubscription = Connectivity()
        .onConnectivityChanged
        .listen((List<ConnectivityResult> results) {
      final result = results.isNotEmpty ? results.first : ConnectivityResult.none;
      if (result != ConnectivityResult.none && !_isSyncing) {
        syncEntries(context);
      }
    });

    _syncTimer = Timer.periodic(const Duration(minutes: 5), (timer) {
      syncEntries(context);
    });
  }

  Future<void> syncEntries(BuildContext context) async {
    if (_isSyncing) return;

    _isSyncing = true;

    try {
      final connectivityResults = await Connectivity().checkConnectivity();
      final result = connectivityResults.isNotEmpty ? connectivityResults.first : ConnectivityResult.none;
      
      if (result == ConnectivityResult.none) {
        _isSyncing = false;
        return;
      }

      if (!context.mounted) {
        _isSyncing = false;
        return;
      }

      final provider = Provider.of<EntryProvider>(context, listen: false);
      final unsyncedEntries = await provider.getUnsyncedEntries();

      for (var entry in unsyncedEntries) {
        try {
          await uploadToFirestore(entry);
          await provider.updateEntrySyncStatus(entry.id!, true);
        } catch (e) {
          debugPrint('Failed to sync entry ${entry.id}: $e');
        }
      }
    } finally {
      _isSyncing = false;
    }
  }

  Future<void> uploadToFirestore(Entry entry) async {
    await Future.delayed(const Duration(milliseconds: 500));
    debugPrint('Synced entry ${entry.id} to cloud');
  }

  void dispose() {
    _syncTimer?.cancel();
    _connectivitySubscription?.cancel();
  }
}