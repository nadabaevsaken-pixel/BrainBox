import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Msg {
  final String role; // 'user' | 'assistant'
  final String text;
  Msg(this.role, this.text);

  Map<String, dynamic> toJson() => {'r': role, 't': text};
  factory Msg.fromJson(Map<String, dynamic> j) => Msg(j['r'], j['t']);
}

class ChatSession {
  final String id;
  String title;
  String? topic;
  List<Msg> messages;
  DateTime updated;

  ChatSession({
    required this.id,
    required this.title,
    this.topic,
    required this.messages,
    required this.updated,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'topic': topic,
        'updated': updated.toIso8601String(),
        'messages': messages.map((m) => m.toJson()).toList(),
      };

  factory ChatSession.fromJson(Map<String, dynamic> j) => ChatSession(
        id: j['id'],
        title: j['title'],
        topic: j['topic'],
        updated: DateTime.parse(j['updated']),
        messages: (j['messages'] as List)
            .map((m) => Msg.fromJson(Map<String, dynamic>.from(m)))
            .toList(),
      );
}

/// Чат тарихын құрылғыда (shared_preferences) сақтайды.
class ChatStore extends ChangeNotifier {
  static final ChatStore i = ChatStore._();
  ChatStore._();

  List<ChatSession> sessions = [];

  Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    final raw = p.getString('chats');
    if (raw != null) {
      sessions = (jsonDecode(raw) as List)
          .map((e) => ChatSession.fromJson(Map<String, dynamic>.from(e)))
          .toList();
      _sort();
    }
    notifyListeners();
  }

  void _sort() => sessions.sort((a, b) => b.updated.compareTo(a.updated));

  Future<void> _save() async {
    final p = await SharedPreferences.getInstance();
    await p.setString(
        'chats', jsonEncode(sessions.map((s) => s.toJson()).toList()));
  }

  /// Жаңартылған чат әрқашан ең жаңасы болады, сондықтан басына қойылады.
  /// Толық сұрыптаудың орнына O(n) жою + O(1) қосу.
  Future<void> upsert(ChatSession s) async {
    sessions.removeWhere((e) => e.id == s.id);
    s.updated = DateTime.now();
    sessions.insert(0, s);
    notifyListeners();
    await _save();
  }

  Future<void> remove(String id) async {
    sessions.removeWhere((s) => s.id == id);
    notifyListeners();
    await _save();
  }

  Future<void> clear() async {
    sessions.clear();
    notifyListeners();
    await _save();
  }
}