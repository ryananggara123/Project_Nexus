import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../../../core/cloud/cloud_store.dart';
import '../../../core/storage/local_database.dart';

/// Foto sertifikat resmi dari penyelenggara lomba, diunggah ketua tim
/// sebagai bukti hasil lomba dan diperiksa guru pendamping. Disimpan sebagai
/// base64 di koleksi `result_proofs` (dibatasi 700 KB, seperti foto karya)
/// dan hanya dapat dibaca anggota tim dan guru pendampingnya.
class ResultProofStore extends ChangeNotifier with CloudSync {
  ResultProofStore({this.database});

  static const collection = 'result_proofs';

  final LocalDatabase? database;
  final Map<String, Uint8List> _proofs = {};
  final Set<String> _downloading = {};

  /// Satu bukti per proyek; bukti baru menggantikan yang lama.
  static String idFor(String projectId) => 'bukti-$projectId';

  /// Menyimpan bukti dan mengembalikan ID-nya untuk dicatat pada proyek.
  String save({
    required String projectId,
    required String owner,
    required Uint8List photo,
  }) {
    final id = idFor(projectId);
    _proofs[id] = photo;
    notifyListeners();
    unawaited(database?.writeBytes(_key(id), photo));
    upload(collection, id, {
      'id': id,
      'projectId': projectId,
      'owner': owner.trim(),
      'data': base64Encode(photo),
    });
    return id;
  }

  /// Foto bukti [id]. Bila belum ada di perangkat, diunduh dari server lalu
  /// tampilan diberi tahu.
  Uint8List? proofFor(String id) {
    final cached = _proofs[id];
    if (cached != null) return cached;
    final stored = database?.readBytes(_key(id));
    if (stored != null) return _proofs[id] = stored;
    _download(id);
    return null;
  }

  void _download(String id) {
    final cloud = this.cloud;
    if (cloud == null || !_downloading.add(id)) return;
    cloud
        .get(collection, id)
        .then((document) {
          final data = document?['data'];
          if (data is! String) return;
          final bytes = base64Decode(data);
          _proofs[id] = bytes;
          unawaited(database?.writeBytes(_key(id), bytes));
          notifyListeners();
        })
        .catchError((Object error) => debugPrint('Bukti gagal diunduh: $error'))
        .whenComplete(() => _downloading.remove(id));
  }

  void startSync(CloudStore cloud) => beginSync(cloud);

  static String _key(String id) => 'result_proof:$id';
}
