import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../services/store.dart';
import '../theme.dart';
import '../widgets.dart';
import 'chat.dart';

class HomeScreen extends StatelessWidget {
  final VoidCallback onOpenHistory;
  const HomeScreen({super.key, required this.onOpenHistory});

  void _open(BuildContext c, {ChatSession? session, String? prompt}) {
    Navigator.push(
      c,
      MaterialPageRoute(
          builder: (_) => ChatScreen(session: session, prompt: prompt)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: ChatStore.i,
      builder: (context, _) {
        final last =
            ChatStore.i.sessions.isEmpty ? null : ChatStore.i.sessions.first;
        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text('BrainBox',
                style: TextStyle(fontWeight: FontWeight.w600, color: C.sub)),
            const SizedBox(height: 12),
            Text('Сәлем, ${AuthService.displayName}!\nБүгін не ойлаймыз?',
                style: const TextStyle(
                    fontSize: 26, fontWeight: FontWeight.w700, height: 1.15)),
            const SizedBox(height: 18),
            WhiteCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const BrainLogo(size: 30),
                  const SizedBox(height: 10),
                  const Text('Ойыңызға серік',
                      style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                  const SizedBox(height: 4),
                  const Text('Кез келген сұрақ қойыңыз — бірге ойланамыз.',
                      style: TextStyle(color: C.sub, fontSize: 12)),
                  const SizedBox(height: 14),
                  PrimaryButton('Жаңа чат бастау', onPressed: () => _open(context)),
                ],
              ),
            ),
            const SizedBox(height: 22),
            const Text('Не бастаймыз?',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _Tile(
                    icon: Icons.psychology_outlined,
                    title: 'Күрделі ойды түсіну',
                    sub: 'Қарапайым тілмен түсіндіру',
                    onTap: () => _open(context,
                        prompt: 'Күрделі бір ұғымды қарапайым мысалдармен түсіндіріп бер.'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _Tile(
                    icon: Icons.tips_and_updates_outlined,
                    title: 'Жаңа идея табу',
                    sub: 'Бірге ойластырайық',
                    onTap: () => _open(context,
                        prompt: 'Студентке арналған 5 қызықты жоба идеясын ұсын.'),
                  ),
                ),
              ],
            ),
            if (last != null) ...[
              const SizedBox(height: 22),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Соңғы әңгіме',
                      style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                  TextButton(
                      onPressed: onOpenHistory, child: const Text('Барлығы')),
                ],
              ),
              WhiteCard(
                onTap: () => _open(context, session: last),
                child: Row(
                  children: [
                    const Icon(Icons.chat_bubble_outline, color: C.green),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(last.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w600)),
                    ),
                    const Icon(Icons.chevron_right, color: C.sub),
                  ],
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _Tile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String sub;
  final VoidCallback onTap;
  const _Tile(
      {required this.icon,
      required this.title,
      required this.sub,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    return WhiteCard(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: C.green),
          const SizedBox(height: 10),
          Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 2),
          Text(sub, style: const TextStyle(color: C.sub, fontSize: 11)),
        ],
      ),
    );
  }
}
