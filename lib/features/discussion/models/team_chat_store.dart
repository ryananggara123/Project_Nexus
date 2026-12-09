import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../../../core/cloud/cloud_store.dart';
import '../../../core/storage/local_database.dart';
import '../../../core/storage/seed_data.dart';
import 'team_message.dart';

/// Ruang diskusi tim. Pesan setiap proyek diambil dari server hanya ketika
/// ruangnya dibuka, lalu disimpan juga di database lokal.
class TeamChatStore extends ChangeNotifier with CloudSync {
  /// [seed] hanya dipakai bila database lokal belum berisi data.
  TeamChatStore({
    this.database,
    DateTime Function()? clock,
    SeedData seed = SeedData.empty,
  }) : _clock = clock ?? DateTime.now {
    final stored = database?.readList(LocalDatabase.teamMessagesKey);
    _messages.addAll(
      stored == null
          ? seed.messages
          : decodeAll(stored, TeamMessage.tryFromJson),
    );
  }

  static const collection = 'team_messages';

  /// Jumlah pesan terbaru per proyek yang disimpan di perangkat.
  static const cachedPerProject = 200;

  final LocalDatabase? database;
  final DateTime Function() _clock;
  final List<TeamMessage> _messages = [];
  final Set<String> _watched = {};
  final _random = Random();

  /// Pesan [projectId] dari yang paling lama.
  List<TeamMessage> messagesFor(String projectId) => [
    for (final message in _messages)
      if (message.projectId == projectId) message,
  ]..sort((a, b) => a.sentAt.compareTo(b.sentAt));

  TeamMessage? lastMessage(String projectId) {
    final messages = messagesFor(projectId);
    return messages.isEmpty ? null : messages.last;
  }

  /// Mengirim pesan. Mengembalikan `false` bila pesannya kosong.
  bool send({
    required String projectId,
    required String sender,
    required String text,
  }) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return false;
    final time = _clock();
    final message = TeamMessage(
      id: 'msg-${time.microsecondsSinceEpoch}-${_random.nextInt(1 << 30)}',
      projectId: projectId,
      sender: sender.trim(),
      text: trimmed.length > TeamMessage.maxLength
          ? trimmed.substring(0, TeamMessage.maxLength)
          : trimmed,
      sentAt: time,
    );
    _messages.add(message);
    _changed();
    upload(collection, message.id, message.toJson());
    return true;
  }

  void startSync(CloudStore cloud) {
    beginSync(cloud);
    _watched.clear();
  }

  /// Mulai mendengarkan pesan [projectId] dari server bila belum.
  void watch(String projectId) {
    if (cloud == null || !_watched.add(projectId)) return;
    listenRemote(collection, field: 'projectId', isEqualTo: projectId, (
      documents,
    ) {
      _messages
        ..removeWhere((message) => message.projectId == projectId)
        ..addAll(decodeAll(documents, TeamMessage.tryFromJson));
      _changed();
    });
  }

  @override
  void stopSync() {
    _watched.clear();
    super.stopSync();
  }

  void _changed() {
    notifyListeners();
    final byProject = <String, List<TeamMessage>>{};
    for (final message in _messages) {
      byProject.putIfAbsent(message.projectId, () => []).add(message);
    }
    unawaited(
      database?.writeList(LocalDatabase.teamMessagesKey, [
        for (final messages in byProject.values)
          for (final message
              in (messages..sort((a, b) => a.sentAt.compareTo(b.sentAt)))
                  .reversed
                  .take(cachedPerProject))
            message.toJson(),
      ]),
    );
  }
}
