import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/auth_service.dart';
import '../services/store.dart';
import '../theme.dart';
import '../widgets.dart';
import 'auth.dart';
import 'cards.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  void _go(BuildContext c, Widget w) =>
      Navigator.push(c, MaterialPageRoute(builder: (_) => w));

  @override
  Widget build(BuildContext context) {
    final name = AuthService.displayName;
    Widget tile(IconData i, String t, VoidCallback f, {Color? color}) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: WhiteCard(
            onTap: f,
            child: Row(
              children: [
                Icon(i, size: 20, color: color ?? C.green),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(t,
                      style: TextStyle(
                          fontWeight: FontWeight.w600, color: color ?? C.text)),
                ),
                const Icon(Icons.chevron_right, color: C.sub),
              ],
            ),
          ),
        );

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Center(
            child: Text('Профиль', style: TextStyle(fontWeight: FontWeight.w600))),
        const SizedBox(height: 18),
        Center(
          child: CircleAvatar(
            radius: 40,
            backgroundColor: C.greenDark,
            child: Text(
              name.isEmpty ? '?' : name[0].toUpperCase(),
              style: const TextStyle(
                  fontSize: 32, color: Colors.white, fontWeight: FontWeight.w700),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Center(
            child: Text(name,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700))),
        Center(
            child: Text(AuthService.email,
                style: const TextStyle(color: C.sub, fontSize: 12))),
        const SizedBox(height: 20),
        tile(Icons.person_outline, 'Профиль ақпараты', () => _go(context, const EditProfileScreen())),
        tile(Icons.workspace_premium_outlined, 'Жазылым', () => _go(context, const SubscriptionScreen())),
        tile(Icons.credit_card, 'Төлем карталары', () => _go(context, const PaymentCardsScreen())),
        tile(Icons.settings_outlined, 'Баптаулар', () => _go(context, const SettingsScreen())),
        tile(Icons.support_agent, 'Қолдау қызметі', () => _go(context, const SupportScreen())),
        tile(Icons.card_giftcard, 'Достарды шақыру', () => _go(context, const InviteScreen())),
        tile(Icons.lock_outline, 'Құпиясөзді өзгерту', () => _go(context, const NewPasswordScreen())),
        const SizedBox(height: 8),
        PrimaryButton('Аккаунттан шығу', soft: true, onPressed: () async {
          await AuthService.signOut();
          if (!context.mounted) return;
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (_) => const AuthGate()),
            (r) => false,
          );
        }),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});
  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late final _name = TextEditingController(text: AuthService.displayName);
  late final _email = TextEditingController(text: AuthService.email);
  bool _busy = false;

  Future<void> _save() async {
    if (_name.text.trim().isEmpty) {
      toast(context, 'Атыңызды енгізіңіз', error: true);
      return;
    }
    setState(() => _busy = true);
    try {
      await AuthService.updateName(_name.text);
      if (!mounted) return;
      toast(context, 'Сақталды');
      Navigator.pop(context);
      return;
    } catch (e) {
      if (mounted) toast(context, AuthService.message(e), error: true);
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Жеке мәліметтер')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const Align(
                alignment: Alignment.centerLeft,
                child: AuthHeader('Сіз туралы мәліметтер'),
              ),
              AppField(
                  label: 'Толық аты-жөніңіз',
                  hint: 'Аты-жөніңіз',
                  icon: Icons.person_outline,
                  controller: _name),
              IgnorePointer(
                child: Opacity(
                  opacity: 0.6,
                  child: AppField(
                      label: 'Электрондық пошта / телефон',
                      hint: '',
                      icon: Icons.mail_outline,
                      controller: _email),
                ),
              ),
              PrimaryButton('Өзгерістерді сақтау', loading: _busy, onPressed: _save),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _push = true;
  bool _tips = true;

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((p) {
      if (!mounted) return;
      setState(() {
        _push = p.getBool('push') ?? true;
        _tips = p.getBool('tips') ?? true;
      });
    });
  }

  Future<void> _set(String k, bool v) async {
    final p = await SharedPreferences.getInstance();
    await p.setBool(k, v);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Баптаулар')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text('Өзіңізге ыңғайлы етіп бейімдеңіз',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
          const SizedBox(height: 16),
          WhiteCard(
            child: Column(
              children: [
                SwitchListTile(
                  value: _push,
                  activeColor: C.green,
                  title: const Text('Хабарландырулар'),
                  onChanged: (v) {
                    setState(() => _push = v);
                    _set('push', v);
                  },
                ),
                SwitchListTile(
                  value: _tips,
                  activeColor: C.green,
                  title: const Text('Күнделікті кеңестер'),
                  onChanged: (v) {
                    setState(() => _tips = v);
                    _set('tips', v);
                  },
                ),
                const ListTile(
                  title: Text('Тіл'),
                  trailing: Text('Қазақша', style: TextStyle(color: C.sub)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          PrimaryButton('Чат тарихын тазалау', soft: true, onPressed: () async {
            final ok = await confirmDialog(context,
                title: 'Тарихты тазалайсыз ба?',
                text: 'Барлық әңгімелер жойылады.');
            if (ok) {
              await ChatStore.i.clear();
              if (context.mounted) toast(context, 'Тарих тазаланды');
            }
          }),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
class SubscriptionScreen extends StatelessWidget {
  const SubscriptionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const features = [
      '10 000 хабарлама',
      'Жауап ұзақтығына шектеу жоқ',
      'Мүмкіндіктерге басым қолжетімділік',
      'Жаңа сервистерге ерте қолжетімділік',
      'Дәйекті қолдау',
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('Жазылым')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text('Ойларыңызға\nкөбірек мүмкіндік',
              style: TextStyle(
                  fontSize: 26, fontWeight: FontWeight.w700, height: 1.15)),
          const SizedBox(height: 16),
          WhiteCard(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Айлық жазылым',
                    style: TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 6),
                const Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('\$12',
                        style: TextStyle(fontSize: 34, fontWeight: FontWeight.w800)),
                    SizedBox(width: 4),
                    Padding(
                      padding: EdgeInsets.only(bottom: 6),
                      child: Text('/ ай', style: TextStyle(color: C.sub)),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                for (final f in features)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        const Icon(Icons.check_circle, size: 18, color: C.green),
                        const SizedBox(width: 8),
                        Expanded(child: Text(f, style: const TextStyle(fontSize: 13))),
                      ],
                    ),
                  ),
                const SizedBox(height: 8),
                PrimaryButton('Жазылуға өту', onPressed: () {
                  Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const PaymentCardsScreen()));
                }),
              ],
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Бұл — оқу жобасы: нақты төлем жүйесі қосылмаған.',
            textAlign: TextAlign.center,
            style: TextStyle(color: C.sub, fontSize: 11),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
class InviteScreen extends StatelessWidget {
  const InviteScreen({super.key});
  static const code = 'BrainAIPartner';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Достарды шақыру')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Container(
              height: 150,
              width: double.infinity,
              decoration: BoxDecoration(
                  color: C.soft, borderRadius: BorderRadius.circular(16)),
              child: const Icon(Icons.card_giftcard, size: 64, color: C.green),
            ),
            const SizedBox(height: 18),
            const Text('Жақсы идеяны\nдостарыңызбен бөлісіңіз',
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 22, fontWeight: FontWeight.w700, height: 1.15)),
            const SizedBox(height: 16),
            WhiteCard(
              child: Row(
                children: [
                  const Expanded(
                    child: Text(code,
                        style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                  ),
                  IconButton(
                    icon: const Icon(Icons.copy, size: 18),
                    onPressed: () {
                      Clipboard.setData(const ClipboardData(text: code));
                      toast(context, 'Шақыру коды көшірілді');
                    },
                  ),
                ],
              ),
            ),
            const Spacer(),
            PrimaryButton('Шақыруды бөлісу', onPressed: () {
              Share.share('BrainBox қосымшасына қосылыңыз! Менің шақыру кодым: $code');
            }),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
/// Қолдау қызметі: қарапайым локалды чат (нақты оператор жоқ).
class SupportScreen extends StatefulWidget {
  const SupportScreen({super.key});
  @override
  State<SupportScreen> createState() => _SupportScreenState();
}

class _SupportScreenState extends State<SupportScreen> {
  final _c = TextEditingController();
  final List<(bool, String)> _msgs = [
    (false, 'Сәлем! Қандай көмек керек? Сұрағыңызды жазыңыз.'),
  ];

  void _send() {
    final t = _c.text.trim();
    if (t.isEmpty) return;
    _c.clear();
    setState(() {
      _msgs.add((true, t));
      _msgs.add((false, 'Рахмет! Өтінішіңіз қабылданды. Қолдау қызметі 24 сағат ішінде жауап береді.'));
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Көмек')),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  for (final m in _msgs)
                    Align(
                      alignment: m.$1 ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(12),
                        constraints: const BoxConstraints(maxWidth: 300),
                        decoration: BoxDecoration(
                          color: m.$1 ? C.green : const Color(0xFFEAF1EC),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(m.$2,
                            style: TextStyle(color: m.$1 ? Colors.white : C.text)),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _c,
                      onSubmitted: (_) => _send(),
                      decoration: const InputDecoration(hintText: 'Хабарлама жазыңыз...'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    style: IconButton.styleFrom(
                        backgroundColor: C.green, minimumSize: const Size(48, 48)),
                    onPressed: _send,
                    icon: const Icon(Icons.send, size: 18),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
