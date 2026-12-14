import 'dart:convert';
import 'dart:math';
import 'package:http/http.dart' as http;

/// Claude API арқылы нақты жасанды интеллект жауабы.
///
/// Кілтті кодқа жазбаңыз. Іске қосқанда беріңіз:
///   flutter run --dart-define=ANTHROPIC_API_KEY=sk-ant-...
class AiService {
  static const apiKey = String.fromEnvironment('ANTHROPIC_API_KEY');
  static const model =
      String.fromEnvironment('ANTHROPIC_MODEL', defaultValue: 'claude-sonnet-5-5');

  static const _system =
      'Сен BrainBox қосымшасының жасанды интеллект көмекшісісің. '
      'Әрдайым қазақ тілінде, түсінікті және достық үнмен жауап бер. '
      'Жауабың қысқа әрі нақты болсын; қажет болса нөмірленген тізім қолдан. '
      'Пайдаланушы басқа тілде жазса да, қазақша жауап бер, егер ол басқаша сұрамаса.';

  static const _retryCodes = {429, 500, 502, 503, 504};
  static const _historyLimit = 12000;
  static final _rng = Random();

  /// Контекст терезесі: соңғы хабарламалар таңбалар бюджетіне сыяды.
  /// Кері бағытта жүреді, O(n). Тізім әрқашан «user» хабарламасынан басталады.
  static List<Map<String, String>> trimHistory(List<Map<String, String>> msgs) {
    var sum = 0;
    var k = msgs.length - 1;
    for (var i = msgs.length - 1; i >= 0; i--) {
      sum += msgs[i]['content']!.length;
      if (sum > _historyLimit) break;
      k = i;
    }
    final t = msgs.sublist(k < 0 ? 0 : k);
    while (t.isNotEmpty && t.first['role'] != 'user') {
      t.removeAt(0);
    }
    return t;
  }

  static Future<String> ask(
    List<Map<String, String>> messages, {
    String? topic,
  }) async {
    if (apiKey.isEmpty) {
      throw Exception(
          'API кілті берілмеген. --dart-define=ANTHROPIC_API_KEY=... арқылы іске қосыңыз.');
    }
    final system = topic == null
        ? _system
        : '$_system Қазіргі әңгіме тақырыбы: $topic.';
    final history = trimHistory(messages);

    // Қайталау: экспоненциалды кідіріс + full jitter (0.5–1.0 × d).
    late http.Response res;
    var delayMs = 1200;
    for (var attempt = 0;; attempt++) {
      res = await http
          .post(
            Uri.parse('https://api.anthropic.com/v1/messages'),
            headers: {
              'content-type': 'application/json',
              'x-api-key': apiKey,
              'anthropic-version': '2023-06-01',
              // Веб нұсқада браузерден тікелей шақыру үшін қажет.
              'anthropic-dangerous-direct-browser-access': 'true',
            },
            body: jsonEncode({
              'model': model,
              'max_tokens': 1024,
              'system': system,
              'messages': history,
            }),
          )
          .timeout(const Duration(seconds: 60));
      if (attempt >= 2 || !_retryCodes.contains(res.statusCode)) break;
      await Future.delayed(
          Duration(milliseconds: (delayMs * (0.5 + _rng.nextDouble() * 0.5)).round()));
      delayMs *= 2;
    }

    final body = jsonDecode(utf8.decode(res.bodyBytes));
    if (res.statusCode != 200) {
      final msg = (body is Map && body['error'] is Map)
          ? body['error']['message']
          : 'HTTP ${res.statusCode}';
      throw Exception('AI қатесі: $msg');
    }
    final parts = (body['content'] as List)
        .where((b) => b['type'] == 'text')
        .map((b) => b['text'] as String);
    return parts.join().trim();
  }

  static String errorText(Object e) =>
      e.toString().replaceFirst('Exception: ', '');
}