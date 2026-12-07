import 'dart:collection';

import 'ReaderSession.dart';

class ReaderSessionCache {
  ReaderSessionCache({this.capacity = 3});

  final int capacity;
  final LinkedHashMap<int, ReaderSession> _sessions = LinkedHashMap();

  ReaderSession? get(int novelId) {
    final session = _sessions.remove(novelId);
    if (session != null) _sessions[novelId] = session;
    return session;
  }

  void put(int novelId, ReaderSession session) {
    _sessions.remove(novelId);
    _sessions[novelId] = session;
    while (_sessions.length > capacity) {
      _sessions.remove(_sessions.keys.first);
    }
  }
}
