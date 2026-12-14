import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../services/ai_service.dart';
import '../services/store.dart';
import '../theme.dart';
import '../widgets.dart';
import 'assistants.dart';

class ChatScreen extends StatefulWidget {
  final ChatSession? session;
  final Assistant? assistant;
  final String? prompt;
  const ChatScreen({super.key, this.session, this.assistant, this.prompt});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  late final ChatSession s;
  final _input = TextEditingController();
  final _scroll = ScrollController();
  final _editCtrl = TextEditingController();
  bool _loading = false;
  int? _editing;

  @override
  void initState() {
    super.initState();
    s = widget.session ??
        ChatSession(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          title: 'Жаңа чат',
          topic: widget.assistant?.title,
          messages: [],
          updated: DateTime.now(),
        );
    if (widget.prompt != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _send(widget.prompt!));
    }
  }

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    _editCtrl.dispose();
    super.dispose();
  }

  void _down() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent + 80,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _send(String text) async {
    text = text.trim();
    if (text.isEmpty || _loading) return;
    _input.clear();
    setState(() {
      s.messages.add(Msg('user', text));
      if (s.messages.length == 1) {
        s.title = text.length > 40 ? '${text.substring(0, 40)}…' : text;
      }
    });
    await _ask();
  }

  Future<void> _ask() async {
    setState(() => _loading = true);
    _down();
    await ChatStore.i.upsert(s);
    try {
      final reply = await AiService.ask(
        s.messages.map((m) => {'role': m.role, 'content': m.text}).toList(),
        topic: s.topic,
      );
      s.messages.add(Msg('assistant', reply));
    } catch (e) {
      if (mounted) toast(context, AiService.errorText(e), error: true);
    }
    if (mounted) setState(() => _loading = false);
    await ChatStore.i.upsert(s);
    _down();
  }

  Future<void> _regenerate() async {
    if (s.messages.isEmpty || _loading) return;
    if (s.messages.last.role == 'assistant') s.messages.removeLast();
    await _ask();
  }

  Future<void> _resendEdited(int index) async {
    final text = _editCtrl.text.trim();
    if (text.isEmpty) return;
    setState(() {
      s.messages.removeRange(index, s.messages.length);
      s.messages.add(Msg('user', text));
      _editing = null;
    });
    await _ask();
  }

  String get _transcript => s.messages
      .map((m) => '${m.role == 'user' ? 'Сіз' : 'BrainBox'}: ${m.text}')
      .join('\n\n');

  void _menu() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.ios_share),
              title: const Text('Әңгімені бөлісу'),
              onTap: () {
                Navigator.pop(ctx);
                _shareSheet();
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline, color: C.red),
              title: const Text('Чатты жою', style: TextStyle(color: C.red)),
              onTap: () async {
                Navigator.pop(ctx);
                final ok = await confirmDialog(context,
                    title: 'Чатты жоясыз ба?',
                    text: 'Осы әңгіме мен оның барлық хабарламалары жойылады.');
                if (ok) {
                  await ChatStore.i.remove(s.id);
                  if (mounted) Navigator.pop(context);
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  void _shareSheet() {
    if (s.messages.isEmpty) {
      toast(context, 'Бөлісетін хабарлама әлі жоқ');
      return;
    }
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Әңгімені бөлісу',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
              const SizedBox(height: 14),
              PrimaryButton('Қолданбалар арқылы бөлісу', onPressed: () {
                Navigator.pop(ctx);
                Share.share(_transcript, subject: s.title);
              }),
              const SizedBox(height: 8),
              PrimaryButton('Мәтінді көшіріп алу', soft: true, onPressed: () {
                Clipboard.setData(ClipboardData(text: _transcript));
                Navigator.pop(ctx);
                toast(context, 'Көшірілді');
              }),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final empty = s.messages.isEmpty;
    final lastIsUser = s.messages.isNotEmpty && s.messages.last.role == 'user';
    final canRegen = s.messages.isNotEmpty && !_loading;
    return Scaffold(
      appBar: AppBar(
        title: Text(s.topic ?? 'BrainBox'),
        actions: [IconButton(icon: const Icon(Icons.more_horiz), onPressed: _menu)],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: empty
                  ? _Empty(
                      topic: s.topic,
                      suggestions: widget.assistant?.suggestions ?? defaultSuggestions,
                      onPick: _send,
                    )
                  : ListView.builder(
                      controller: _scroll,
                      padding: const EdgeInsets.all(16),
                      itemCount: s.messages.length + (_loading ? 1 : 0),
                      itemBuilder: (_, i) {
                        if (i == s.messages.length) return const _Typing();
                        return _bubble(i);
                      },
                    ),
            ),
            if (canRegen)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: PrimaryButton(
                  lastIsUser ? 'Жауап алу' : 'Жауапты қайта құру',
                  soft: true,
                  onPressed: _regenerate,
                ),
              ),
            Container(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: TextField(
                      controller: _input,
                      minLines: 1,
                      maxLines: 4,
                      textInputAction: TextInputAction.send,
                      onSubmitted: _send,
                      decoration: const InputDecoration(
                          hintText: 'Хабарлама жазыңыз...'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    style: IconButton.styleFrom(
                        backgroundColor: C.green, minimumSize: const Size(48, 48)),
                    onPressed: _loading ? null : () => _send(_input.text),
                    icon: const Icon(Icons.arrow_upward),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _bubble(int i) {
    final m = s.messages[i];
    final isUser = m.role == 'user';

    if (isUser && _editing == i) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: WhiteCard(
          child: Column(
            children: [
              TextField(controller: _editCtrl, minLines: 1, maxLines: 6),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: PrimaryButton('Бас тарту',
                        soft: true, onPressed: () => setState(() => _editing = null)),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: PrimaryButton('Жіберу', onPressed: () => _resendEdited(i)),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: WhiteCard(
        color: isUser ? Colors.white : const Color(0xFFEAF1EC),
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (isUser)
                  const CircleAvatar(
                      radius: 10,
                      backgroundColor: C.soft,
                      child: Icon(Icons.person, size: 12, color: C.green))
                else
                  const BrainLogo(size: 18),
                const SizedBox(width: 8),
                Text(isUser ? 'Сіз' : 'BrainBox',
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
                const Spacer(),
                if (isUser)
                  InkWell(
                    onTap: () {
                      _editCtrl.text = m.text;
                      setState(() => _editing = i);
                    },
                    child: const Icon(Icons.edit_outlined, size: 16, color: C.sub),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            SelectableText(m.text, style: const TextStyle(height: 1.45)),
            if (!isUser) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  InkWell(
                    onTap: () {
                      Clipboard.setData(ClipboardData(text: m.text));
                      toast(context, 'Көшірілді');
                    },
                    child: const Icon(Icons.copy, size: 16, color: C.sub),
                  ),
                  const SizedBox(width: 16),
                  InkWell(
                    onTap: () => Share.share(m.text),
                    child: const Icon(Icons.share_outlined, size: 16, color: C.sub),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

const defaultSuggestions = [
  'Әңгімені бастау үшін қысқа сұрақ ұсын',
  'Жаңа нәрсені тез үйренудің жолдарын айт',
  '2026 жылғы ең қызық технология трендтері қандай?',
  'Күнделікті жұмысты жеңілдететін 5 кеңес бер',
];

class _Empty extends StatelessWidget {
  final String? topic;
  final List<String> suggestions;
  final void Function(String) onPick;
  const _Empty(
      {required this.topic, required this.suggestions, required this.onPick});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const BrainLogo(size: 30),
        const SizedBox(height: 12),
        Text(topic == null ? 'Ойыңыз неден\nбасталады?' : '$topic туралы\nбірге ойланайық',
            style: const TextStyle(
                fontSize: 26, fontWeight: FontWeight.w700, height: 1.15)),
        const SizedBox(height: 6),
        const Text('Сұрақ қойыңыз, ой бөлісіңіз. Жаңа идеяларды бірге табамыз.',
            style: TextStyle(color: C.sub, fontSize: 13)),
        const SizedBox(height: 20),
        for (final t in suggestions)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: WhiteCard(
              onTap: () => onPick(t),
              child: Row(
                children: [
                  const Icon(Icons.auto_awesome, size: 16, color: C.green),
                  const SizedBox(width: 10),
                  Expanded(child: Text(t, style: const TextStyle(fontSize: 13))),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _Typing extends StatelessWidget {
  const _Typing();
  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          BrainLogo(size: 18),
          SizedBox(width: 8),
          Text('BrainBox ойлануда...', style: TextStyle(color: C.sub, fontSize: 12)),
          SizedBox(width: 8),
          SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(strokeWidth: 2, color: C.green)),
        ],
      ),
    );
  }
}
