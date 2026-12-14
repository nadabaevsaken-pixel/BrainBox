import 'package:flutter/material.dart';

import '../services/store.dart';
import '../theme.dart';
import '../widgets.dart';
import 'chat.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});
  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  String _q = '';

  String _group(DateTime d) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(d.year, d.month, d.day);
    final diff = today.difference(day).inDays;
    if (diff == 0) return 'Бүгін';
    if (diff == 1) return 'Кеше';
    return 'Ертерек';
  }

  Future<void> _clearAll() async {
    final ok = await confirmDialog(context,
        title: 'Тарихты тазалайсыз ба?',
        text: 'Барлық әңгімелер жойылады. Бұл әрекетті қайтару мүмкін емес.');
    if (ok) await ChatStore.i.clear();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: ChatStore.i,
      builder: (context, _) {
        final all = ChatStore.i.sessions
            .where((s) => s.title.toLowerCase().contains(_q.toLowerCase()))
            .toList();
        final groups = <String, List<ChatSession>>{};
        for (final s in all) {
          groups.putIfAbsent(_group(s.updated), () => []).add(s);
        }
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 8, 0),
              child: Row(
                children: [
                  const Expanded(
                    child: Text('Тарих',
                        style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
                  ),
                  if (ChatStore.i.sessions.isNotEmpty)
                    IconButton(
                        onPressed: _clearAll,
                        icon: const Icon(Icons.delete_sweep_outlined, color: C.sub)),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
              child: TextField(
                onChanged: (v) => setState(() => _q = v),
                decoration: const InputDecoration(
                  hintText: 'Әңгімелерден іздеу...',
                  prefixIcon: Icon(Icons.search, size: 20, color: C.sub),
                ),
              ),
            ),
            Expanded(
              child: all.isEmpty
                  ? Center(
                      child: Text(
                        _q.isEmpty ? 'Әзірге әңгіме жоқ' : 'Ештеңе табылмады',
                        style: const TextStyle(color: C.sub),
                      ),
                    )
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                      children: [
                        for (final g in groups.entries) ...[
                          Padding(
                            padding: const EdgeInsets.fromLTRB(0, 12, 0, 8),
                            child: Text(g.key,
                                style: const TextStyle(
                                    color: C.sub, fontWeight: FontWeight.w600)),
                          ),
                          for (final s in g.value)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: WhiteCard(
                                onTap: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (_) => ChatScreen(session: s)),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(Icons.chat_bubble_outline,
                                        size: 18, color: C.green),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(s.title,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                              fontWeight: FontWeight.w600,
                                              fontSize: 13)),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.delete_outline,
                                          size: 18, color: C.sub),
                                      onPressed: () async {
                                        final ok = await confirmDialog(context,
                                            title: 'Әңгімені тарихтан жоясыз ба?',
                                            text:
                                                'Осы әңгіме тізімнен біржола жойылады.');
                                        if (ok) await ChatStore.i.remove(s.id);
                                      },
                                    ),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ],
                    ),
            ),
          ],
        );
      },
    );
  }
}
