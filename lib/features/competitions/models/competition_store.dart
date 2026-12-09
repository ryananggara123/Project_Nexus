import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../core/cloud/cloud_store.dart';
import '../../../core/storage/local_database.dart';
import '../../../core/storage/seed_data.dart';
import 'competition.dart';

/// Papan Info Lomba. Lomba disimpan di database lokal dan, bila tersambung,
/// di koleksi `competitions` sehingga lomba yang dipasang guru langsung
/// terlihat oleh semua siswa.
class CompetitionStore extends ChangeNotifier with CloudSync {
  /// [seed] hanya dipakai bila database lokal belum berisi data.
  CompetitionStore({this.database, SeedData seed = SeedData.empty}) {
    final stored = database?.readList(LocalDatabase.competitionsKey);
    _items.addAll(
      stored == null
          ? seed.competitions
          : decodeAll(stored, Competition.tryFromJson),
    );
  }

  static const collection = 'competitions';

  final LocalDatabase? database;
  final List<Competition> _items = [];

  /// Lomba diurutkan dari tenggat terdekat.
  List<Competition> get competitions =>
      [..._items]..sort((a, b) => a.deadline.compareTo(b.deadline));

  Competition? byId(String? id) {
    for (final item in _items) {
      if (item.id == id) return item;
    }
    return null;
  }

  void save(Competition competition) {
    final index = _items.indexWhere((item) => item.id == competition.id);
    if (index == -1) {
      _items.add(competition);
    } else {
      _items[index] = competition;
    }
    _changed();
    upload(collection, competition.id, competition.toJson());
  }

  void remove(Competition competition) {
    _items.removeWhere((item) => item.id == competition.id);
    _changed();
    removeRemote(collection, competition.id);
  }

  void startSync(CloudStore cloud) {
    beginSync(cloud);
    listenRemote(collection, (documents) {
      final merged = mergeById(
        _items,
        decodeAll(documents, Competition.tryFromJson),
        (item) => item.id,
      );
      _items
        ..clear()
        ..addAll(merged);
      _changed();
    });
  }

  void _changed() {
    notifyListeners();
    unawaited(
      database?.writeList(LocalDatabase.competitionsKey, [
        for (final item in _items) item.toJson(),
      ]),
    );
  }
}
