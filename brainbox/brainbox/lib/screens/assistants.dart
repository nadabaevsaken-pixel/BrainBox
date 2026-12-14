import 'package:flutter/material.dart';

import '../theme.dart';
import '../widgets.dart';
import 'chat.dart';

class Assistant {
  final String title;
  final String subtitle;
  final IconData icon;
  final String category;
  final List<String> suggestions;
  const Assistant(this.title, this.subtitle, this.icon, this.category,
      this.suggestions);
}

List<String> _s(String t) => [
      '$t туралы қысқаша түсіндіріп бер',
      'Жаңадан бастаушыға $t бойынша кеңес бер',
      '$t саласындағы ең маңызды 5 жаңалық қандай?',
      '$t туралы жиі кездесетін қателіктерді айт',
    ];

final assistants = <Assistant>[
  Assistant('TikTok', 'Бейне идеялары мен трендтер', Icons.music_video_outlined,
      'Әлеуметтік желілер', _s('TikTok')),
  Assistant('Telegram', 'Арналар мен боттар', Icons.send_outlined,
      'Әлеуметтік желілер', _s('Telegram')),
  Assistant('Twitter / X', 'Қысқа жазбалар мен тізбектер', Icons.alternate_email,
      'Әлеуметтік желілер', _s('Twitter / X')),
  Assistant('Денсаулық', 'Күнделікті әдеттер', Icons.favorite_border,
      'Денсаулық', _s('Салауатты өмір салты')),
  Assistant('Ұйқы', 'Тынығу және режим', Icons.bedtime_outlined, 'Денсаулық',
      _s('Сапалы ұйқы')),
  Assistant('Тағам', 'Теңгерімді тамақтану', Icons.restaurant_outlined,
      'Денсаулық', _s('Теңгерімді тамақтану')),
  Assistant('Жаттығу залы', 'Жаттығу жоспарлары', Icons.fitness_center,
      'Спорт', _s('Жаттығу залындағы жаттығулар')),
  Assistant('Футбол', 'Ойын тактикасы мен жаңалықтар', Icons.sports_soccer,
      'Спорт', _s('Футбол')),
  Assistant('Бокс', 'Техника және дайындық', Icons.sports_mma, 'Спорт',
      _s('Бокс')),
  Assistant('Домбыра', 'Күй мен ән үйрену', Icons.music_note_outlined, 'Музыка',
      _s('Домбыра')),
  Assistant('Гитара', 'Аккордтар мен әндер', Icons.queue_music, 'Музыка',
      _s('Гитара')),
];

const _categories = ['Барлығы', 'Әлеуметтік желілер', 'Денсаулық', 'Спорт', 'Музыка'];

class AssistantsScreen extends StatefulWidget {
  const AssistantsScreen({super.key});
  @override
  State<AssistantsScreen> createState() => _AssistantsScreenState();
}

class _AssistantsScreenState extends State<AssistantsScreen> {
  String _cat = _categories.first;

  @override
  Widget build(BuildContext context) {
    final list = _cat == 'Барлығы'
        ? assistants
        : assistants.where((a) => a.category == _cat).toList();
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text('Көмекшілер',
            style: TextStyle(fontWeight: FontWeight.w600, color: C.sub)),
        const SizedBox(height: 12),
        const Text('Әр ойға —\nөз көмекшісі',
            style: TextStyle(
                fontSize: 26, fontWeight: FontWeight.w700, height: 1.15)),
        const SizedBox(height: 14),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final c in _categories)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(c),
                    selected: _cat == c,
                    showCheckmark: false,
                    selectedColor: C.green,
                    backgroundColor: Colors.white,
                    labelStyle: TextStyle(
                        fontSize: 12,
                        color: _cat == c ? Colors.white : C.text),
                    onSelected: (_) => setState(() => _cat = c),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        for (final a in list)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: WhiteCard(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => ChatScreen(assistant: a)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                        color: C.soft, borderRadius: BorderRadius.circular(10)),
                    child: Icon(a.icon, color: C.green, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(a.title,
                            style: const TextStyle(fontWeight: FontWeight.w700)),
                        Text(a.subtitle,
                            style: const TextStyle(color: C.sub, fontSize: 12)),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: C.sub),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
