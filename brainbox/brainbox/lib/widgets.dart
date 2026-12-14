import 'package:flutter/material.dart';
import 'theme.dart';

/// BrainBox логотипі (төрт шеңбер).
class BrainLogo extends StatelessWidget {
  final double size;
  final bool boxed;
  const BrainLogo({super.key, this.size = 40, this.boxed = false});

  @override
  Widget build(BuildContext context) {
    final logo = SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _LogoPainter()),
    );
    if (!boxed) return logo;
    return Container(
      width: size * 1.9,
      height: size * 1.9,
      decoration: BoxDecoration(
        color: C.soft,
        borderRadius: BorderRadius.circular(size * 0.6),
      ),
      alignment: Alignment.center,
      child: logo,
    );
  }
}

class _LogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size s) {
    final paint = Paint()..color = C.green;
    final center = Offset(s.width / 2, s.height / 2);
    final r = s.width * 0.27;
    final d = s.width * 0.22;
    for (final o in [
      Offset(-d, -d),
      Offset(d, -d),
      Offset(-d, d),
      Offset(d, d),
    ]) {
      canvas.drawCircle(center + o, r, paint);
    }
    canvas.drawCircle(center, r * 0.55, Paint()..color = C.soft);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  final bool soft;
  final bool danger;
  const PrimaryButton(
    this.label, {
    super.key,
    this.onPressed,
    this.loading = false,
    this.soft = false,
    this.danger = false,
  });

  @override
  Widget build(BuildContext context) {
    final bg = danger ? C.red : (soft ? C.soft : C.green);
    final fg = soft ? C.green : Colors.white;
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton(
        onPressed: loading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: bg,
          foregroundColor: fg,
          disabledBackgroundColor: C.soft,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
        child: loading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
      ),
    );
  }
}

class AppField extends StatefulWidget {
  final String label;
  final String hint;
  final IconData icon;
  final TextEditingController controller;
  final bool password;
  final String? Function(String?)? validator;
  final TextInputType? keyboard;
  const AppField({
    super.key,
    required this.label,
    required this.hint,
    required this.icon,
    required this.controller,
    this.password = false,
    this.validator,
    this.keyboard,
  });

  @override
  State<AppField> createState() => _AppFieldState();
}

class _AppFieldState extends State<AppField> {
  late bool hide = widget.password;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(widget.label,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          TextFormField(
            controller: widget.controller,
            obscureText: hide,
            keyboardType: widget.keyboard,
            validator: widget.validator,
            decoration: InputDecoration(
              hintText: widget.hint,
              prefixIcon: Icon(widget.icon, size: 20, color: C.sub),
              suffixIcon: widget.password
                  ? IconButton(
                      icon: Icon(
                        hide
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        size: 20,
                        color: C.sub,
                      ),
                      onPressed: () => setState(() => hide = !hide),
                    )
                  : null,
            ),
          ),
        ],
      ),
    );
  }
}

class SocialRow extends StatelessWidget {
  final VoidCallback onGoogle;
  final VoidCallback onFacebook;
  const SocialRow({super.key, required this.onGoogle, required this.onFacebook});

  @override
  Widget build(BuildContext context) {
    Widget btn(String t, IconData i, VoidCallback f) => Expanded(
          child: OutlinedButton.icon(
            onPressed: f,
            icon: Icon(i, size: 18),
            label: Text(t),
            style: OutlinedButton.styleFrom(
              foregroundColor: C.text,
              backgroundColor: Colors.white,
              minimumSize: const Size(0, 44),
              side: const BorderSide(color: C.line),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
          ),
        );
    return Column(
      children: [
        const SizedBox(height: 8),
        const Text('Немесе мына арқылы жалғастырыңыз',
            style: TextStyle(color: C.sub, fontSize: 12)),
        const SizedBox(height: 10),
        Row(children: [
          btn('Google', Icons.g_mobiledata, onGoogle),
          const SizedBox(width: 10),
          btn('Facebook', Icons.facebook, onFacebook),
        ]),
      ],
    );
  }
}

class WhiteCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final VoidCallback? onTap;
  final Color color;
  const WhiteCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(12),
    this.onTap,
    this.color = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: C.line),
          ),
          child: child,
        ),
      ),
    );
  }
}

void toast(BuildContext context, String message, {bool error = false}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Text(message),
      backgroundColor: error ? C.red : C.greenDark,
      behavior: SnackBarBehavior.floating,
    ));
}

Future<bool> confirmDialog(
  BuildContext context, {
  required String title,
  required String text,
  String yes = 'Жою',
}) async {
  final r = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text(title, style: const TextStyle(fontSize: 17)),
      content: Text(text, style: const TextStyle(color: C.sub, fontSize: 13)),
      actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      actions: [
        PrimaryButton(yes, danger: true, onPressed: () => Navigator.pop(ctx, true)),
        const SizedBox(height: 8),
        PrimaryButton('Бас тарту', soft: true, onPressed: () => Navigator.pop(ctx, false)),
      ],
    ),
  );
  return r ?? false;
}

/// Беттің жоғарғы тақырыбы: логотип + үлкен мәтін + сипаттама.
class AuthHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  const AuthHeader(this.title, {super.key, this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const BrainLogo(size: 28),
        const SizedBox(height: 12),
        Text(title,
            style: const TextStyle(
                fontSize: 24, fontWeight: FontWeight.w700, height: 1.15)),
        if (subtitle != null) ...[
          const SizedBox(height: 8),
          Text(subtitle!, style: const TextStyle(color: C.sub, fontSize: 13)),
        ],
        const SizedBox(height: 22),
      ],
    );
  }
}
