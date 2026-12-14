import 'package:flutter/material.dart';

import '../theme.dart';
import '../widgets.dart';

/// Luhn (mod 10) алгоритмі: карта нөмірінің тексеру цифрын тексереді. O(n).
bool luhnValid(String digits) {
  if (digits.isEmpty || !RegExp(r'^\d+$').hasMatch(digits)) return false;
  var sum = 0;
  var dbl = false;
  for (var i = digits.length - 1; i >= 0; i--) {
    var d = digits.codeUnitAt(i) - 48;
    if (dbl) {
      d *= 2;
      if (d > 9) d -= 9;
    }
    sum += d;
    dbl = !dbl;
  }
  return sum % 10 == 0;
}

/// Мерзім (ММ/ЖЖ) болашақта ма, соны тексереді.
bool expiryValid(int month, int yy, {DateTime? now}) {
  if (month < 1 || month > 12) return false;
  final t = now ?? DateTime.now();
  final y = 2000 + yy;
  return y * 12 + month >= t.year * 12 + t.month;
}

/// Төлем карталары — демо (мысал) деректермен. Нақты төлем жүйесі жоқ.
class BankCard {
  final String system;
  final String type;
  final String last4;
  final double balance;
  BankCard(this.system, this.type, this.last4, this.balance);
}

const _ops = [
  ('Жаттығу залы', 'Бүгін', -40.99, Icons.fitness_center),
  ('AI-Bank', 'Кеше', 460.00, Icons.account_balance),
  ('McDonald', '12 қаңтар', -34.10, Icons.fastfood_outlined),
  ('Апуаш', '10 қаңтар', 320.19, Icons.shopping_bag_outlined),
  ('Facebook жарнамасы', '8 қаңтар', -290.00, Icons.campaign_outlined),
];

class _CardView extends StatelessWidget {
  final BankCard card;
  final bool showBalance;
  const _CardView(this.card, {this.showBalance = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 160,
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [C.greenDark, C.green],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Icon(Icons.credit_card, color: Colors.white70),
              Text('•••• ${card.last4}',
                  style: const TextStyle(color: Colors.white70)),
            ],
          ),
          if (showBalance) ...[
            const SizedBox(height: 14),
            Text('${card.balance.toStringAsFixed(2)} USD',
                style: const TextStyle(
                    color: Colors.white, fontSize: 26, fontWeight: FontWeight.w700)),
          ],
          const Spacer(),
          Text(card.system,
              style: const TextStyle(
                  color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16)),
          Text(card.type, style: const TextStyle(color: Colors.white70, fontSize: 12)),
        ],
      ),
    );
  }
}

class PaymentCardsScreen extends StatefulWidget {
  const PaymentCardsScreen({super.key});
  @override
  State<PaymentCardsScreen> createState() => _PaymentCardsScreenState();
}

class _PaymentCardsScreenState extends State<PaymentCardsScreen> {
  final List<BankCard> _cards = [
    BankCard('Mastercard', 'Төлеуші', '1411', 1078.00),
  ];

  Future<void> _add() async {
    final c = await Navigator.push<BankCard>(
        context, MaterialPageRoute(builder: (_) => const AddCardScreen()));
    if (c != null) setState(() => _cards.add(c));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Төлемдер')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text('Менің карталарым',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
          const SizedBox(height: 14),
          for (final c in _cards)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: InkWell(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => CardDetailsScreen(card: c)),
                ),
                child: _CardView(c, showBalance: true),
              ),
            ),
          WhiteCard(
            onTap: _add,
            child: const Row(
              children: [
                Icon(Icons.add_card, color: C.green),
                SizedBox(width: 12),
                Expanded(
                    child: Text('Карта қосу',
                        style: TextStyle(fontWeight: FontWeight.w600))),
                Icon(Icons.chevron_right, color: C.sub),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const Text('Операциялар тарихы',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
          const SizedBox(height: 10),
          for (final o in _ops)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: WhiteCard(
                child: Row(
                  children: [
                    Icon(o.$4, color: C.green, size: 20),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(o.$1, style: const TextStyle(fontWeight: FontWeight.w600)),
                          Text(o.$2, style: const TextStyle(color: C.sub, fontSize: 11)),
                        ],
                      ),
                    ),
                    Text(
                      '${o.$3 > 0 ? '+' : '-'}\$${o.$3.abs().toStringAsFixed(2)}',
                      style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: o.$3 > 0 ? C.green : C.text),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class CardDetailsScreen extends StatefulWidget {
  final BankCard card;
  const CardDetailsScreen({super.key, required this.card});
  @override
  State<CardDetailsScreen> createState() => _CardDetailsScreenState();
}

class _CardDetailsScreenState extends State<CardDetailsScreen> {
  bool _online = true;
  bool _atm = false;
  bool _abroad = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Карта баптаулары')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _CardView(widget.card),
          const SizedBox(height: 16),
          const Text('Картаны пайдалану',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
          const SizedBox(height: 10),
          WhiteCard(
            child: Column(
              children: [
                SwitchListTile(
                  value: _online,
                  activeColor: C.green,
                  title: const Text('Онлайн төлемдер'),
                  onChanged: (v) => setState(() => _online = v),
                ),
                SwitchListTile(
                  value: _atm,
                  activeColor: C.green,
                  title: const Text('Банкоматтан ақша алу'),
                  onChanged: (v) => setState(() => _atm = v),
                ),
                SwitchListTile(
                  value: _abroad,
                  activeColor: C.green,
                  title: const Text('Шетелдегі төлемдер'),
                  onChanged: (v) => setState(() => _abroad = v),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class AddCardScreen extends StatefulWidget {
  const AddCardScreen({super.key});
  @override
  State<AddCardScreen> createState() => _AddCardScreenState();
}

class _AddCardScreenState extends State<AddCardScreen> {
  final _form = GlobalKey<FormState>();
  final _number = TextEditingController();
  final _holder = TextEditingController();
  final _month = TextEditingController();
  final _year = TextEditingController();
  final _cvv = TextEditingController();

  void _save() {
    if (!_form.currentState!.validate()) return;
    final m = int.tryParse(_month.text) ?? 0;
    final y = int.tryParse(_year.text) ?? -1;
    if (y < 0 || !expiryValid(m, y)) {
      toast(context, 'Картаның мерзімі өткен немесе жарамсыз', error: true);
      return;
    }
    final digits = _number.text.replaceAll(' ', '');
    Navigator.pop(
      context,
      BankCard(digits.startsWith('4') ? 'Visa' : 'Mastercard', 'Жаңа карта',
          digits.substring(digits.length - 4), 0),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Карта қосу')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _form,
          child: Column(
            children: [
              const Align(
                alignment: Alignment.centerLeft,
                child: AuthHeader('Карта деректерін енгізіңіз'),
              ),
              AppField(
                label: 'Карта нөмірі',
                hint: '0000 0000 0000 0000',
                icon: Icons.credit_card,
                controller: _number,
                keyboard: TextInputType.number,
                validator: (v) {
                  final d = (v ?? '').replaceAll(' ', '');
                  if (d.length != 16) return '16 сан енгізіңіз';
                  return luhnValid(d) ? null : 'Карта нөмірі жарамсыз';
                },
              ),
              AppField(
                label: 'Карта иесі',
                hint: 'Аты-жөні',
                icon: Icons.person_outline,
                controller: _holder,
                validator: (v) => (v ?? '').trim().isEmpty ? 'Иесін енгізіңіз' : null,
              ),
              Row(
                children: [
                  Expanded(
                    child: AppField(
                      label: 'Айы',
                      hint: 'ММ',
                      icon: Icons.calendar_today_outlined,
                      controller: _month,
                      keyboard: TextInputType.number,
                      validator: (v) {
                        final n = int.tryParse(v ?? '');
                        return (n != null && n >= 1 && n <= 12) ? null : '01–12';
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: AppField(
                      label: 'Жылы',
                      hint: 'ЖЖ',
                      icon: Icons.calendar_today_outlined,
                      controller: _year,
                      keyboard: TextInputType.number,
                      validator: (v) => (v ?? '').length == 2 ? null : '2 сан',
                    ),
                  ),
                ],
              ),
              AppField(
                label: 'Қауіпсіздік коды (CVV)',
                hint: '123',
                icon: Icons.shield_outlined,
                controller: _cvv,
                password: true,
                keyboard: TextInputType.number,
                validator: (v) => (v ?? '').length == 3 ? null : '3 сан',
              ),
              PrimaryButton('Картаны сақтау', onPressed: _save),
            ],
          ),
        ),
      ),
    );
  }
}