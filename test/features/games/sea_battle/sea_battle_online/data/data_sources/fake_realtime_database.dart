import 'dart:async';
import 'dart:convert';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:mocktail/mocktail.dart';

/// An in-memory Realtime Database, with just enough of it for the online
/// data sources: values, listeners, multi-path updates, server timestamps,
/// on-disconnect writes and the `.info/connected` flag.
///
/// The database rules are not applied here — they are tested against the
/// emulator. [writeError] stands in for a refusal.
class FakeRealtimeDatabase extends Mock implements FirebaseDatabase {
  FakeRealtimeDatabase({DateTime Function()? now}) : _now = now ?? DateTime.now;

  static const _connectedPath = '.info/connected';

  final DateTime Function() _now;
  final _root = <String, Object?>{};
  final _listeners = <_Listener>[];

  /// Writes the server makes once this client's connection drops.
  final _onDisconnect = <String, Object?>{};

  final _heldWrites = <(Map<String, Object?>, Completer<void>)>[];

  bool _isConnected = true;

  /// Refuses a write at a path, as the rules would; null lets it through.
  FirebaseException? Function(String path)? writeError;

  /// Holds writes back without failing them, as Firebase does offline.
  bool holdWrites = false;

  /// Paths with an on-disconnect write waiting, and what it writes.
  Map<String, Object?> get onDisconnectWrites => Map.unmodifiable(
    _onDisconnect,
  );

  @override
  DatabaseReference ref([String? path]) => FakeReference(this, _clean(path));

  /// The value at [path], as the server has it.
  Object? valueAt(String path) => _copy(_valueAt(_clean(path)));

  /// Writes [value] at [path], as the other player would.
  void serverSet(String path, Object? value) => _apply({_clean(path): value});

  /// The connection drops: the server makes this client's on-disconnect
  /// writes.
  void disconnect() {
    _isConnected = false;
    final writes = {..._onDisconnect};
    _onDisconnect.clear();
    _apply(writes);
  }

  /// The connection comes back, and so do the held writes.
  void reconnect() {
    _isConnected = true;
    holdWrites = false;
    _notify();
    for (final (changes, done) in [..._heldWrites]) {
      _apply(changes);
      done.complete();
    }
    _heldWrites.clear();
  }

  Future<void> _write(Map<String, Object?> changes) {
    for (final path in changes.keys) {
      if (writeError?.call(path) case final error?) return Future.error(error);
    }
    if (holdWrites) {
      final done = Completer<void>();
      _heldWrites.add((changes, done));
      return done.future;
    }
    _apply(changes);
    return Future.value();
  }

  void _apply(Map<String, Object?> changes) {
    changes.forEach((path, value) => _setAt(path, _resolve(value)));
    _notify();
  }

  Stream<DatabaseEvent> _watch(String path) {
    late final _Listener listener;
    final controller = StreamController<DatabaseEvent>(
      onCancel: () => _listeners.remove(listener),
    );
    listener = _Listener(path, controller);
    _listeners.add(listener);
    _emit(listener);
    return controller.stream;
  }

  /// Sends every listener its value, if it changed.
  void _notify() {
    [..._listeners].forEach(_emit);
  }

  void _emit(_Listener listener) {
    final value = listener.path == _connectedPath
        ? _isConnected
        : _valueAt(listener.path);
    final json = jsonEncode(value);
    if (json == listener.lastJson) return;
    listener
      ..lastJson = json
      ..controller.add(FakeEvent(_copy(value)));
  }

  Object? _valueAt(String path) {
    Object? node = _root;
    for (final segment in _segments(path)) {
      if (node is! Map) return null;
      node = node[segment];
    }
    return node;
  }

  void _setAt(String path, Object? value) {
    final segments = _segments(path);
    if (segments.isEmpty) {
      _root
        ..clear()
        ..addAll((value as Map?)?.cast() ?? {});
      return;
    }
    // The maps on the way down, to remove the ones left empty.
    final parents = <Map<String, Object?>>[_root];
    for (final segment in segments.take(segments.length - 1)) {
      final next = parents.last[segment];
      if (next is Map<String, Object?>) {
        parents.add(next);
      } else if (value == null) {
        return;
      } else {
        parents.add(parents.last[segment] = <String, Object?>{});
      }
    }
    if (value == null) {
      parents.last.remove(segments.last);
      for (var i = parents.length - 1; i > 0; i--) {
        if (parents[i].isNotEmpty) break;
        parents[i - 1].remove(segments[i - 1]);
      }
    } else {
      parents.last[segments.last] = value;
    }
  }

  /// Fills in server timestamps, and stores maps the way they are read.
  Object? _resolve(Object? value) => switch (value) {
    {'.sv': 'timestamp'} => _now().millisecondsSinceEpoch,
    Map() => <String, Object?>{
      for (final MapEntry(:key, :value) in value.entries)
        '$key': _resolve(value),
    },
    List() => [for (final item in value) _resolve(item)],
    _ => value,
  };

  static Object? _copy(Object? value) =>
      value == null ? null : jsonDecode(jsonEncode(value));

  static String _clean(String? path) => _segments(path ?? '').join('/');

  static List<String> _segments(String path) =>
      path.split('/').where((segment) => segment.isNotEmpty).toList();
}

class _Listener {
  _Listener(this.path, this.controller);

  final String path;
  final StreamController<DatabaseEvent> controller;

  /// The value last sent, to send only changes, as Firebase does.
  String? lastJson;
}

class FakeReference extends Mock implements DatabaseReference {
  FakeReference(this._database, this.path);

  final FakeRealtimeDatabase _database;

  @override
  final String path;

  @override
  String? get key => path.isEmpty ? null : path.split('/').last;

  @override
  DatabaseReference child(String path) =>
      FakeReference(_database, '${this.path}/$path');

  @override
  Future<void> set(Object? value) => _database._write({path: value});

  @override
  Future<void> update(Map<String, Object?> value) => _database._write({
    for (final MapEntry(:key, :value) in value.entries) '$path/$key': value,
  });

  @override
  Future<void> remove() => set(null);

  @override
  Stream<DatabaseEvent> get onValue => _database._watch(path);

  @override
  Future<DataSnapshot> get() async => FakeSnapshot(_database.valueAt(path));

  @override
  Future<DatabaseEvent> once([
    DatabaseEventType eventType = DatabaseEventType.value,
  ]) async => FakeEvent(_database.valueAt(path));

  @override
  OnDisconnect onDisconnect() => FakeOnDisconnect(_database, path);
}

class FakeOnDisconnect extends Mock implements OnDisconnect {
  FakeOnDisconnect(this._database, this._path);

  final FakeRealtimeDatabase _database;
  final String _path;

  @override
  Future<void> set(Object? value) async =>
      _database._onDisconnect[_path] = value;

  @override
  Future<void> remove() => set(null);

  /// Cancels the writes at this path and below it, as Firebase does.
  @override
  Future<void> cancel() async => _database._onDisconnect.removeWhere(
    (path, _) => path == _path || path.startsWith('$_path/'),
  );
}

class FakeEvent extends Mock implements DatabaseEvent {
  FakeEvent(Object? value) : snapshot = FakeSnapshot(value);

  @override
  final DataSnapshot snapshot;
}

class FakeSnapshot extends Mock implements DataSnapshot {
  FakeSnapshot(this.value);

  @override
  final Object? value;

  @override
  bool get exists => value != null;
}
