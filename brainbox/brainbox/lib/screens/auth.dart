import 'package:firebase_auth/firebase_auth.dart' show FirebaseAuth;
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/auth_service.dart';
import '../theme.dart';
import '../widgets.dart';
import 'shell.dart';

// ---------------------------------------------------------------------------
// Іске қосылу экраны
// ---------------------------------------------------------------------------
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _go();
  }

  Future<void> _go() async {
    final p = await SharedPreferences.getInstance();
    await Future.delayed(const Duration(milliseconds: 1800));
    if (!mounted) return;
    final seen = p.getBool('onboarded') ?? false;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => seen ? const AuthGate() : const OnboardingScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const Spacer(flex: 3),
            const BrainLogo(size: 48, boxed: true),
            const SizedBox(height: 16),
            const Text('BrainBox',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            const Text('Ойыңызға серік', style: TextStyle(color: C.sub)),
            const Spacer(flex: 3),
            const SizedBox(
              width: 120,
              child: LinearProgressIndicator(
                color: C.green,
                backgroundColor: C.soft,
                minHeight: 3,
              ),
            ),
            const SizedBox(height: 8),
            const Text('Жүктелуде...',
                style: TextStyle(color: C.sub, fontSize: 11)),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Кіру күйіне қарай экран таңдайды
// ---------------------------------------------------------------------------
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    if (!AuthService.ready) return const WelcomeScreen();
    return StreamBuilder(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        return snap.data != null ? const MainShell() : const WelcomeScreen();
      },
    );
  }
}

// ---------------------------------------------------------------------------
// Онбординг (3 бет)
// ---------------------------------------------------------------------------
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _page = PageController();
  int _i = 0;

  static const _pages = [
    (
      Icons.rocket_launch_outlined,
      'Болашақтың мүмкіндігін ашыңыз',
      'Жасанды интеллект сұрақтарыңызға жауап беріп, күрделі ойды қарапайым тілмен түсіндіреді.',
    ),
    (
      Icons.support_agent_outlined,
      'Өзіңізге жақын көмекшіні таңдаңыз',
      'Денсаулық, спорт, әлеуметтік желі — әр тақырыпқа арналған көмекші бар.',
    ),
    (
      Icons.lightbulb_outline,
      'Ойыңызға жаңа серпін беріңіз',
      'Идея табыңыз, жоспар құрыңыз, ойыңызды жүйелеңіз — бәрі бір жерде.',
    ),
  ];

  Future<void> _finish() async {
    final p = await SharedPreferences.getInstance();
    await p.setBool('onboarded', true);
    if (!mounted) return;
    Navigator.pushReplacement(
        context, MaterialPageRoute(builder: (_) => const AuthGate()));
  }

  @override
  Widget build(BuildContext context) {
    final last = _i == _pages.length - 1;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: _finish,
                child: const Text('Өткізу', style: TextStyle(color: C.sub)),
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _page,
                itemCount: _pages.length,
                onPageChanged: (v) => setState(() => _i = v),
                itemBuilder: (_, k) {
                  final p = _pages[k];
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Мұнда Figma-дағы робот суретін қоюға болады
                        // (assets/ папкасына салып, Image.asset қолданыңыз).
                        Container(
                          height: 300,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [C.greenDark, C.green],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Icon(p.$1, size: 96, color: Colors.white70),
                        ),
                        const SizedBox(height: 24),
                        Text(p.$2,
                            style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w700,
                                height: 1.15)),
                        const SizedBox(height: 10),
                        Text(p.$3,
                            style: const TextStyle(color: C.sub, height: 1.4)),
                      ],
                    ),
                  );
                },
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                _pages.length,
                (k) => AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.all(3),
                  width: k == _i ? 22 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: k == _i ? C.green : C.soft,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: PrimaryButton(
                last ? 'Бастау' : 'Әрі қарай',
                onPressed: () {
                  if (last) {
                    _finish();
                  } else {
                    _page.nextPage(
                      duration: const Duration(milliseconds: 250),
                      curve: Curves.easeOut,
                    );
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Қош келдіңіз
// ---------------------------------------------------------------------------
Future<void> _social(BuildContext context, Future<void> Function() f) async {
  try {
    await f();
    if (context.mounted) Navigator.of(context).popUntil((r) => r.isFirst);
  } catch (e) {
    if (context.mounted) toast(context, AuthService.message(e), error: true);
  }
}

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              const SizedBox(height: 48),
              const BrainLogo(size: 40, boxed: true),
              const SizedBox(height: 20),
              const Text('BrainBox-қа\nқош келдіңіз',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontSize: 26, fontWeight: FontWeight.w700, height: 1.15)),
              const SizedBox(height: 8),
              const Text('Сұрақтан — түсінікке, идеядан — іске.',
                  style: TextStyle(color: C.sub, fontSize: 13)),
              const SizedBox(height: 36),
              PrimaryButton('Аккаунт ашу',
                  onPressed: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const SignUpScreen()))),
              const SizedBox(height: 10),
              PrimaryButton('Кіру',
                  soft: true,
                  onPressed: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const LoginScreen()))),
              const SizedBox(height: 6),
              TextButton(
                onPressed: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const PhoneEnterScreen())),
                child: const Text('Телефон нөмірімен кіру'),
              ),
              SocialRow(
                onGoogle: () => _social(context, AuthService.signInGoogle),
                onFacebook: () => _social(context, AuthService.signInFacebook),
              ),
              if (!AuthService.ready) ...[
                const SizedBox(height: 24),
                WhiteCard(
                  child: Column(
                    children: [
                      const Text(
                        'Firebase әлі бапталмаған — тіркелу жұмыс істемейді. '
                        'Интерфейсті көру үшін қонақ ретінде кіре аласыз.',
                        style: TextStyle(color: C.sub, fontSize: 12),
                      ),
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: () => Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(builder: (_) => const MainShell()),
                          (r) => false,
                        ),
                        child: const Text('Қонақ ретінде жалғастыру'),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Тіркелу
// ---------------------------------------------------------------------------
String? _required(String? v, String what) =>
    (v == null || v.trim().isEmpty) ? '$what енгізіңіз' : null;

String? _emailRule(String? v) {
  if (v == null || v.trim().isEmpty) return 'Электрондық поштаны енгізіңіз';
  final ok = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v.trim());
  return ok ? null : 'Пошта дұрыс емес';
}

String? _passRule(String? v) {
  if (v == null || v.isEmpty) return 'Құпиясөзді енгізіңіз';
  if (v.length < 6) return 'Кемінде 6 символ';
  return null;
}

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});
  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  bool _busy = false;

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      await AuthService.signUp(_name.text, _email.text, _pass.text);
      if (mounted) Navigator.of(context).popUntil((r) => r.isFirst);
    } catch (e) {
      if (mounted) toast(context, AuthService.message(e), error: true);
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Тіркелу')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _form,
            child: Column(
              children: [
                const Align(
                  alignment: Alignment.centerLeft,
                  child: AuthHeader('Өзіңізге арналған аккаунт ашыңыз',
                      subtitle: 'BrainBox-пен ойланудың жаңа деңгейі.'),
                ),
                AppField(
                  label: 'Толық аты-жөніңіз',
                  hint: 'Аты-жөніңізді жазыңыз',
                  icon: Icons.person_outline,
                  controller: _name,
                  validator: (v) => _required(v, 'Атыңызды'),
                ),
                AppField(
                  label: 'Электрондық пошта',
                  hint: 'name@gmail.com',
                  icon: Icons.mail_outline,
                  controller: _email,
                  keyboard: TextInputType.emailAddress,
                  validator: _emailRule,
                ),
                AppField(
                  label: 'Құпиясөз',
                  hint: 'Құпиясөз ойлап табыңыз',
                  icon: Icons.lock_outline,
                  controller: _pass,
                  password: true,
                  validator: _passRule,
                ),
                PrimaryButton('Тіркелу', loading: _busy, onPressed: _submit),
                TextButton(
                  onPressed: () => Navigator.pushReplacement(context,
                      MaterialPageRoute(builder: (_) => const LoginScreen())),
                  child: const Text('Аккаунтыңыз бар ма? Кіру'),
                ),
                SocialRow(
                  onGoogle: () => _social(context, AuthService.signInGoogle),
                  onFacebook: () => _social(context, AuthService.signInFacebook),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Кіру
// ---------------------------------------------------------------------------
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  bool _busy = false;

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      await AuthService.signIn(_email.text, _pass.text);
      if (mounted) Navigator.of(context).popUntil((r) => r.isFirst);
    } catch (e) {
      if (mounted) toast(context, AuthService.message(e), error: true);
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Аккаунтқа кіру')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _form,
            child: Column(
              children: [
                const Align(
                  alignment: Alignment.centerLeft,
                  child: AuthHeader('Қайта оралғаныңызға қуаныштымыз',
                      subtitle: 'Аккаунтқа кіру үшін поштаңыз бен құпиясөзді жазыңыз.'),
                ),
                AppField(
                  label: 'Электрондық пошта',
                  hint: 'name@gmail.com',
                  icon: Icons.mail_outline,
                  controller: _email,
                  keyboard: TextInputType.emailAddress,
                  validator: _emailRule,
                ),
                AppField(
                  label: 'Құпиясөз',
                  hint: 'Құпиясөзді енгізіңіз',
                  icon: Icons.lock_outline,
                  controller: _pass,
                  password: true,
                  validator: _passRule,
                ),
                PrimaryButton('Кіру', loading: _busy, onPressed: _submit),
                TextButton(
                  onPressed: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const ForgotScreen())),
                  child: const Text('Құпиясөзді ұмыттыңыз ба?'),
                ),
                TextButton(
                  onPressed: () => Navigator.pushReplacement(context,
                      MaterialPageRoute(builder: (_) => const SignUpScreen())),
                  child: const Text('Аккаунтыңыз жоқ па? Тіркелу'),
                ),
                SocialRow(
                  onGoogle: () => _social(context, AuthService.signInGoogle),
                  onFacebook: () => _social(context, AuthService.signInFacebook),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Телефон нөмірі және SMS растау
// ---------------------------------------------------------------------------
class PhoneEnterScreen extends StatefulWidget {
  const PhoneEnterScreen({super.key});
  @override
  State<PhoneEnterScreen> createState() => _PhoneEnterScreenState();
}

class _PhoneEnterScreenState extends State<PhoneEnterScreen> {
  final _phone = TextEditingController(text: '+7');
  bool _busy = false;

  Future<void> _send() async {
    final p = _phone.text.replaceAll(' ', '');
    if (!RegExp(r'^\+\d{10,15}$').hasMatch(p)) {
      toast(context, 'Нөмірді халықаралық форматта жазыңыз: +77011234567',
          error: true);
      return;
    }
    setState(() => _busy = true);
    await AuthService.sendSms(
      p,
      onSent: () {
        if (!mounted) return;
        setState(() => _busy = false);
        Navigator.push(context,
            MaterialPageRoute(builder: (_) => PhoneVerifyScreen(phone: p)));
      },
      onError: (m) {
        if (!mounted) return;
        setState(() => _busy = false);
        toast(context, m, error: true);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Телефонды қосу')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const Align(
                alignment: Alignment.centerLeft,
                child: AuthHeader('Телефон нөміріңізді енгізіңіз',
                    subtitle: 'Растау үшін SMS арқылы код жібереміз.'),
              ),
              AppField(
                label: 'Телефон нөмірі',
                hint: '+7 701 123 45 67',
                icon: Icons.phone_outlined,
                controller: _phone,
                keyboard: TextInputType.phone,
              ),
              PrimaryButton('Растау кодын алу', loading: _busy, onPressed: _send),
              const SizedBox(height: 10),
              PrimaryButton('Кейінірек',
                  soft: true, onPressed: () => Navigator.pop(context)),
            ],
          ),
        ),
      ),
    );
  }
}

class PhoneVerifyScreen extends StatefulWidget {
  final String phone;
  const PhoneVerifyScreen({super.key, required this.phone});
  @override
  State<PhoneVerifyScreen> createState() => _PhoneVerifyScreenState();
}

class _PhoneVerifyScreenState extends State<PhoneVerifyScreen> {
  final _code = TextEditingController();
  bool _busy = false;

  Future<void> _confirm() async {
    if (_code.text.length < 6) {
      toast(context, '6 таңбалы кодты енгізіңіз', error: true);
      return;
    }
    setState(() => _busy = true);
    try {
      await AuthService.confirmSms(_code.text);
      if (mounted) Navigator.of(context).popUntil((r) => r.isFirst);
    } catch (e) {
      if (mounted) toast(context, AuthService.message(e), error: true);
    }
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _resend() async {
    await AuthService.sendSms(
      widget.phone,
      onSent: () {
        if (mounted) toast(context, 'Код қайта жіберілді');
      },
      onError: (m) {
        if (mounted) toast(context, m, error: true);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Нөмірді растау')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: AuthHeader('Телефонды растаңыз',
                    subtitle: '${widget.phone} нөміріне келген кодты енгізіңіз.'),
              ),
              TextField(
                controller: _code,
                keyboardType: TextInputType.number,
                maxLength: 6,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 28, fontWeight: FontWeight.w700, letterSpacing: 12),
                decoration: const InputDecoration(counterText: '', hintText: '------'),
              ),
              const SizedBox(height: 16),
              PrimaryButton('Жалғастыру', loading: _busy, onPressed: _confirm),
              const SizedBox(height: 10),
              PrimaryButton('Қайта жіберу', soft: true, onPressed: _resend),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Құпиясөзді қалпына келтіру
// ---------------------------------------------------------------------------
class ForgotScreen extends StatefulWidget {
  const ForgotScreen({super.key});
  @override
  State<ForgotScreen> createState() => _ForgotScreenState();
}

class _ForgotScreenState extends State<ForgotScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  bool _busy = false;

  Future<void> _send() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      await AuthService.resetPassword(_email.text);
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => EmailSentScreen(email: _email.text.trim())),
      );
      return;
    } catch (e) {
      if (mounted) toast(context, AuthService.message(e), error: true);
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Құпиясөзді қалпына келтіру')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _form,
            child: Column(
              children: [
                const Align(
                  alignment: Alignment.centerLeft,
                  child: AuthHeader('Құпиясөзді қалпына келтіру',
                      subtitle: 'Поштаңызға жаңа құпиясөз орнату сілтемесін жібереміз.'),
                ),
                AppField(
                  label: 'Электрондық пошта',
                  hint: 'name@gmail.com',
                  icon: Icons.mail_outline,
                  controller: _email,
                  keyboard: TextInputType.emailAddress,
                  validator: _emailRule,
                ),
                PrimaryButton('Сілтеме жіберу', loading: _busy, onPressed: _send),
                const SizedBox(height: 6),
                TextButton(
                  onPressed: () => Navigator.pushReplacement(context,
                      MaterialPageRoute(builder: (_) => const PhoneEnterScreen())),
                  child: const Text('Телефон арқылы кіру'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class EmailSentScreen extends StatelessWidget {
  final String email;
  const EmailSentScreen({super.key, required this.email});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Поштаңызды тексеріңіз')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const SizedBox(height: 40),
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                    color: C.soft, borderRadius: BorderRadius.circular(20)),
                child: const Icon(Icons.mark_email_read_outlined,
                    size: 36, color: C.green),
              ),
              const SizedBox(height: 20),
              const Text('Хат жіберілді',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Text(
                '$email поштасына құпиясөзді қалпына келтіру сілтемесі жіберілді. '
                'Сілтемені ашып, жаңа құпиясөз орнатыңыз.',
                textAlign: TextAlign.center,
                style: const TextStyle(color: C.sub, height: 1.4),
              ),
              const Spacer(),
              PrimaryButton('Кіруге оралу',
                  onPressed: () =>
                      Navigator.of(context).popUntil((r) => r.isFirst)),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Жаңа құпиясөз (кірген қолданушы үшін, профильден)
// ---------------------------------------------------------------------------
class NewPasswordScreen extends StatefulWidget {
  const NewPasswordScreen({super.key});
  @override
  State<NewPasswordScreen> createState() => _NewPasswordScreenState();
}

class _NewPasswordScreenState extends State<NewPasswordScreen> {
  final _form = GlobalKey<FormState>();
  final _a = TextEditingController();
  final _b = TextEditingController();
  bool _busy = false;

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      await AuthService.changePassword(_a.text);
      if (!mounted) return;
      toast(context, 'Құпиясөз сәтті өзгертілді');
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
      appBar: AppBar(title: const Text('Құпиясөзді жаңарту')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _form,
            child: Column(
              children: [
                const Align(
                  alignment: Alignment.centerLeft,
                  child: AuthHeader('Жаңа құпиясөз орнатыңыз',
                      subtitle: 'Аккаунтыңыз қауіпсіз болуы үшін күшті құпиясөз таңдаңыз.'),
                ),
                AppField(
                  label: 'Жаңа құпиясөз',
                  hint: 'Құпиясөзді енгізіңіз',
                  icon: Icons.lock_outline,
                  controller: _a,
                  password: true,
                  validator: _passRule,
                ),
                AppField(
                  label: 'Құпиясөзді қайталаңыз',
                  hint: 'Қайта енгізіңіз',
                  icon: Icons.lock_outline,
                  controller: _b,
                  password: true,
                  validator: (v) => v != _a.text ? 'Құпиясөздер сәйкес емес' : null,
                ),
                PrimaryButton('Құпиясөзді жаңарту', loading: _busy, onPressed: _save),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
