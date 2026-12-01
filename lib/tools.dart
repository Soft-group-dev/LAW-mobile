import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'design.dart';
import 'legal_data.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key, required LocalData this.data}) : contract = null;
  const ChatScreen.contract({super.key, required this.contract}) : data = null;
  final LocalData? data;
  final ({String document, String analysis})? contract;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _message = TextEditingController();
  final _list = ScrollController();
  final _history = <ChatEntry>[];
  final _service = const LegalService();
  bool _busy = false;

  @override
  void dispose() {
    _message.dispose();
    _list.dispose();
    super.dispose();
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_list.hasClients) {
        _list.animateTo(
          _list.position.maxScrollExtent,
          duration: const Duration(milliseconds: 230),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _send(String text) async {
    final question = text.trim();
    if (_busy || question.isEmpty) return;
    _message.clear();
    setState(() {
      _history.add(ChatEntry(question, user: true));
      _busy = true;
    });
    _scrollToEnd();
    try {
      final contract = widget.contract;
      final history = List<ChatEntry>.unmodifiable(_history);
      final answer = contract == null
          ? await _service.reply(history)
          : ChatEntry(
              await _service.contract(
                contract.document,
                analysis: contract.analysis,
                history: history,
              ),
            );
      if (!mounted) return;
      setState(() => _history.add(answer));
      _scrollToEnd();
    } on FormatException catch (error) {
      if (!mounted) return;
      setState(_history.removeLast);
      _message.text = question;
      showMessage(context, error.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final contract = widget.contract;
    final suggestions = <(String, VoidCallback)>[
      (
        'Meni ishdan bo‘shatishdi...',
        () => _send('Meni ishdan bo‘shatishdi. Nimalarni tekshirishim kerak?'),
      ),
      (
        'Shartnomani tekshirish',
        () => openScreen(context, const ContractScreen()),
      ),
      if (widget.data case final data?)
        ('Ariza yozish', () => openScreen(context, DraftEditor(data: data))),
      ('Qonunni tushuntiring', () => openScreen(context, const LawsScreen())),
    ];
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 2,
        title: Row(
          children: [
            CircleAvatar(
              radius: 20,
              backgroundImage: AssetImage(art('assistant_avatar')),
            ),
            const SizedBox(width: 9),
            Flexible(
              child: Text(
                contract == null ? 'AI Yordamchi' : 'Shartnoma bo‘yicha suhbat',
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        actions: [
          if (contract == null)
            PopupMenuButton<String>(
              tooltip: 'Suhbat menyusi',
              onSelected: (value) {
                if (value == 'clear') {
                  setState(_history.clear);
                } else {
                  showMessage(
                    context,
                    _service.online ? 'AI xizmati sozlangan.' : 'Mahalliy yo‘riqnoma rejimi. Javoblar mavzu bo‘yicha tayyor manbalarga tayangan.',
                  );
                }
              },
              itemBuilder: (_) => [
                const PopupMenuItem(
                  value: 'mode',
                  child: Text('Javoblar rejimi'),
                ),
                PopupMenuItem(
                  value: 'clear',
                  enabled: !_busy && _history.isNotEmpty,
                  child: const Text('Suhbatni tozalash'),
                ),
              ],
            ),
        ],
      ),
      body: CanvasBackground(
        child: SafeArea(
          top: false,
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  controller: _list,
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: const EdgeInsets.fromLTRB(15, 12, 15, 12),
                  children: [
                    if (contract != null)
                      SilverCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Gemini · Shartnoma tahlili',
                              style: TextStyle(fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 8),
                            SelectableText(contract.analysis),
                          ],
                        ),
                      )
                    else
                      Align(
                        alignment: Alignment.centerRight,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 286),
                          child: const SilverCard(
                            radius: 17,
                            child: Text(
                              'Salom! Men — LEGAL AI. Sizga qanday huquqiy masalada yordam bera olaman?',
                              style: TextStyle(
                                color: ink,
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                height: 1.3,
                              ),
                            ),
                          ),
                        ),
                      ),
                    if (contract == null && !_service.online)
                      const Padding(
                        padding: EdgeInsets.only(top: 7, right: 6),
                        child: Text(
                          'Mahalliy yo‘riqnoma rejimi',
                          textAlign: TextAlign.right,
                          style: TextStyle(
                            color: Color(0xFFBDD2FB),
                            fontSize: 11,
                          ),
                        ),
                      ),
                    if (contract == null && _history.isEmpty) ...[
                      const SizedBox(height: 8),
                      Align(
                        alignment: Alignment.center,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 420),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(22),
                            child: Image.asset(
                              art('assistant'),
                              width: double.infinity,
                              fit: BoxFit.fitWidth,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      for (final (label, action) in suggestions)
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: SilverCard(
                              onTap: action,
                              radius: 25,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 9,
                              ),
                              child: Text(
                                label,
                                style: const TextStyle(
                                  color: ink,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                    for (final entry in _history)
                      Padding(
                        padding: EdgeInsets.only(
                          top: 11,
                          left: entry.user ? 38 : 0,
                          right: entry.user ? 0 : 26,
                        ),
                        child: Align(
                          alignment: entry.user
                              ? Alignment.centerRight
                              : Alignment.centerLeft,
                          child: entry.user
                              ? DecoratedBox(
                                  decoration: BoxDecoration(
                                    color: blue,
                                    borderRadius: BorderRadius.circular(17),
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.all(13),
                                    child: SelectableText(
                                      entry.text,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        height: 1.35,
                                      ),
                                    ),
                                  ),
                                )
                              : SilverCard(
                                  radius: 17,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      SelectableText(
                                        entry.text,
                                        style: const TextStyle(
                                          color: ink,
                                          height: 1.4,
                                        ),
                                      ),
                                      for (final source in entry.sources)
                                        TextButton.icon(
                                          onPressed: () =>
                                              openLink(context, source.url),
                                          icon: const Icon(
                                            Icons.arrow_outward_rounded,
                                            size: 15,
                                          ),
                                          label: Text(source.title),
                                        ),
                                    ],
                                  ),
                                ),
                        ),
                      ),
                    if (_busy)
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Padding(
                          padding: EdgeInsets.all(16),
                          child: SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: gold,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(13, 0, 13, 10),
                child: SilverCard(
                  radius: 18,
                  padding: const EdgeInsets.all(5),
                  child: Row(
                    children: [
                      if (contract == null)
                        IconButton(
                          onPressed: () =>
                              openScreen(context, const ContractScreen()),
                          tooltip: 'Shartnoma matnini tekshirish',
                          icon: const Icon(
                            Icons.attach_file_rounded,
                            color: ink,
                          ),
                        ),
                      Expanded(
                        child: TextField(
                          controller: _message,
                          minLines: 1,
                          maxLines: 4,
                          maxLength: contract == null ? 4000 : 2000,
                          readOnly: contract != null && _busy,
                          textInputAction: TextInputAction.send,
                          onSubmitted: _send,
                          decoration: InputDecoration(
                            hintText: contract == null
                                ? 'Xabar yozing...'
                                : 'Shartnoma bo‘yicha savol yozing…',
                            counterText: '',
                            isDense: true,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            fillColor: const Color(0xFFF4F7FF),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(26),
                              borderSide: BorderSide.none,
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(26),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                      ),
                      IconButton.filled(
                        onPressed: _busy ? null : () => _send(_message.text),
                        tooltip: 'Xabarni yuborish',
                        icon: const Icon(Icons.send_rounded, size: 19),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class LawsScreen extends StatefulWidget {
  const LawsScreen({super.key, this.autofocus = false});
  final bool autofocus;

  @override
  State<LawsScreen> createState() => _LawsScreenState();
}

class _LawsScreenState extends State<LawsScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final results = laws.where((law) => law.matches(_query));
    return DarkPage(
      title: 'Qonunlar',
      child: ListView(
        padding: const EdgeInsets.all(17),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        children: [
          SearchBox(
            hint: 'Qonun yoki huquq sohasini qidiring...',
            autofocus: widget.autofocus,
            onChanged: (query) => setState(() => _query = query),
          ),
          const SizedBox(height: 16),
          for (final law in results)
            Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: SilverCard(
                onTap: () => openLink(context, law.url),
                child: Row(
                  children: [
                    const Icon(Icons.menu_book_rounded, color: blue),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            law.title,
                            style: const TextStyle(
                              color: ink,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            law.description,
                            style: const TextStyle(color: muted, height: 1.3),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Icon(
                      Icons.arrow_outward_rounded,
                      color: blue,
                      size: 18,
                    ),
                  ],
                ),
              ),
            ),
          if (results.isEmpty)
            const EmptyMessage(
              'Mahalliy ro‘yxatda mos qonun topilmadi.',
              icon: Icons.search_off_rounded,
              onDark: true,
            ),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: gold,
              side: const BorderSide(color: gold),
            ),
            onPressed: () => openLink(context, Uri.https('lex.uz', '/uz/')),
            icon: const Icon(Icons.open_in_new_rounded, size: 17),
            label: const Text('LexUZ’da qidirish'),
          ),
        ],
      ),
    );
  }
}

class DocumentsScreen extends StatelessWidget {
  const DocumentsScreen({super.key, required this.data});
  final LocalData data;

  @override
  Widget build(BuildContext context) {
    final extra = ((MediaQuery.sizeOf(context).height - 730) / 8).clamp(
      0.0,
      20.0,
    );
    void contracts() => openScreen(context, const ContractScreen());
    void saved() => openScreen(context, SavedDrafts(data: data));
    return ListView(
      padding: const EdgeInsets.fromLTRB(17, 15, 17, 17),
      children: [
        const PageTitle('Hujjatlar'),
        const SizedBox(height: 16),
        GridView.count(
          crossAxisCount: 2,
          mainAxisExtent: 126 + extra,
          mainAxisSpacing: 9,
          crossAxisSpacing: 9,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            ServiceTile(
              icon: Icons.description_rounded,
              title: 'Ariza\ntayyorlash',
              onTap: () => openScreen(context, DraftEditor(data: data)),
            ),
            ServiceTile(
              icon: Icons.draw_rounded,
              title: 'Shikoyat\nyozish',
              onTap: () =>
                  openScreen(context, DraftEditor(data: data, complaint: true)),
            ),
            ServiceTile(
              icon: Icons.verified_user_rounded,
              title: 'Shartnoma\ntahlili',
              onTap: contracts,
            ),
            ServiceTile(
              icon: Icons.folder_rounded,
              title: 'Hujjatlarim',
              onTap: saved,
            ),
          ],
        ),
        const SizedBox(height: 12),
        _ContractBanner(onTap: contracts),
        const SizedBox(height: 15),
        Row(
          children: [
            const Expanded(
              child: Text(
                'So‘nggi hujjatlar',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 18,
                ),
              ),
            ),
            TextButton.icon(
              onPressed: saved,
              style: TextButton.styleFrom(foregroundColor: Colors.white),
              iconAlignment: IconAlignment.end,
              icon: const Icon(Icons.arrow_forward_rounded, size: 16),
              label: const Text('Barchasi'),
            ),
          ],
        ),
        if (data.drafts.isEmpty)
          const SilverCard(
            child: EmptyMessage(
              'Saqlangan hujjatlar shu yerda ko‘rinadi.',
              icon: Icons.description_outlined,
            ),
          )
        else
          for (final draft in data.drafts.take(3))
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: DraftCard(draft: draft),
            ),
      ],
    );
  }
}

class _ContractBanner extends StatelessWidget {
  const _ContractBanner({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: deepBlue,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(19),
        side: const BorderSide(color: Color(0xFF355E9C)),
      ),
      child: InkWell(
        onTap: onTap,
        child: Row(
          children: [
            const Expanded(
              child: Padding(
                padding: EdgeInsets.all(14),
                child: Text(
                  'Shartnomadagi xavfli bandlarni tekshiring!',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    height: 1.2,
                  ),
                ),
              ),
            ),
            Image.asset(
              art('contract_banner'),
              width: 132,
              height: 102,
              fit: BoxFit.cover,
              alignment: Alignment.centerRight,
            ),
          ],
        ),
      ),
    );
  }
}

class DraftEditor extends StatefulWidget {
  const DraftEditor({super.key, required this.data, this.complaint = false});
  final LocalData data;
  final bool complaint;

  @override
  State<DraftEditor> createState() => _DraftEditorState();
}

class _DraftEditorState extends State<DraftEditor> {
  final _form = GlobalKey<FormState>();
  final _target = TextEditingController();
  final _sender = TextEditingController();
  final _details = TextEditingController();
  final _request = TextEditingController();

  @override
  void dispose() {
    for (final controller in [_target, _sender, _details, _request]) {
      controller.dispose();
    }
    super.dispose();
  }

  Widget _field(
    String label,
    TextEditingController controller, {
    int lines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        minLines: lines,
        maxLines: lines == 1 ? 1 : lines + 3,
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(
          labelText: label,
          alignLabelWithHint: lines > 1,
        ),
        validator: (value) =>
            (value?.trim().isEmpty ?? true) ? 'Maydonni to‘ldiring' : null,
      ),
    );
  }

  void _preview() {
    if (!_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final date = DateTime.now();
    final title = widget.complaint ? 'Shikoyat' : 'Ariza';
    final body =
        '''
Kimga: ${_target.text.trim()}
Kimdan: ${_sender.text.trim()}

${title.toUpperCase()}

${_details.text.trim()}

So‘rov: ${_request.text.trim()}

Sana: ${date.day.toString().padLeft(2, '0')}.${date.month.toString().padLeft(2, '0')}.${date.year}
Imzo: ____________________
''';
    openScreen(
      context,
      DraftPreview(
        draft: Draft(title: title, body: body, createdAt: date),
        data: widget.data,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LightPage(
      title: widget.complaint ? 'Shikoyat yozish' : 'Ariza tayyorlash',
      child: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(19),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          children: [
            _field('Qabul qiluvchi', _target),
            _field('Murojaat qiluvchining ismi', _sender),
            _field('Vaziyat tafsilotlari', _details, lines: 4),
            _field('So‘rovingiz', _request, lines: 2),
            FilledButton.icon(
              onPressed: _preview,
              icon: const Icon(Icons.description_outlined),
              label: const Text('Loyihani tayyorlash'),
            ),
          ],
        ),
      ),
    );
  }
}

class DraftPreview extends StatefulWidget {
  const DraftPreview({super.key, required this.draft, this.data});
  final Draft draft;
  final LocalData? data;

  @override
  State<DraftPreview> createState() => _DraftPreviewState();
}

class _DraftPreviewState extends State<DraftPreview> {
  late final _body = TextEditingController(text: widget.draft.body);
  bool _saving = false;
  bool _saved = false;

  @override
  void dispose() {
    _body.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final data = widget.data;
    final body = _body.text.trim();
    if (data == null || _saving || _saved || body.isEmpty) return;
    setState(() => _saving = true);
    try {
      await data.add(
        Draft(
          title: widget.draft.title,
          body: body,
          createdAt: widget.draft.createdAt,
        ),
      );
      if (mounted) {
        setState(() => _saved = true);
        showMessage(context, 'Loyiha Hujjatlarim bo‘limiga saqlandi.');
      }
    } on Exception {
      if (mounted) showMessage(context, 'Hujjatni saqlab bo‘lmadi.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _export() async {
    try {
      final saved = await documentChannel.invokeMethod<bool>('export', {
        'name':
            '${widget.draft.title.toLowerCase()}-${widget.draft.dateLabel}.txt',
        'text': _body.text,
      });
      if (saved == true && mounted) {
        showMessage(context, 'Hujjat eksport qilindi.');
      }
    } on Exception {
      if (mounted) {
        showMessage(
          context,
          'Eksport qilib bo‘lmadi. Matnni nusxalashingiz mumkin.',
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return LightPage(
      title: '${widget.draft.title} loyihasi',
      child: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          TextField(
            controller: _body,
            readOnly: widget.data == null || _saved,
            minLines: 12,
            maxLines: null,
            decoration: const InputDecoration(
              labelText: 'Hujjat matni',
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 14),
          if (widget.data != null)
            FilledButton.icon(
              onPressed: _saving || _saved ? null : _save,
              icon: Icon(_saved ? Icons.check : Icons.save_outlined),
              label: Text(_saved ? 'Saqlandi' : 'Hujjatlarimga saqlash'),
            ),
          const SizedBox(height: 7),
          OutlinedButton.icon(
            onPressed: _export,
            icon: const Icon(Icons.download_rounded),
            label: const Text('TXT faylga eksport qilish'),
          ),
          TextButton.icon(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: _body.text));
              if (context.mounted) showMessage(context, 'Matn nusxalandi.');
            },
            icon: const Icon(Icons.copy_rounded),
            label: const Text('Matnni nusxalash'),
          ),
        ],
      ),
    );
  }
}

class SavedDrafts extends StatelessWidget {
  const SavedDrafts({super.key, required this.data});
  final LocalData data;

  @override
  Widget build(BuildContext context) {
    return LightPage(
      title: 'Hujjatlarim',
      child: ListenableBuilder(
        listenable: data,
        builder: (context, _) => data.drafts.isEmpty
            ? const Center(
                child: EmptyMessage('Hozircha saqlangan hujjat yo‘q.'),
              )
            : ListView.separated(
                padding: const EdgeInsets.all(17),
                itemCount: data.drafts.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (context, index) =>
                    DraftCard(draft: data.drafts[index]),
              ),
      ),
    );
  }
}

class DraftCard extends StatelessWidget {
  const DraftCard({super.key, required this.draft});
  final Draft draft;

  @override
  Widget build(BuildContext context) {
    return SilverCard(
      onTap: () => openScreen(context, DraftPreview(draft: draft)),
      radius: 15,
      child: Row(
        children: [
          const Icon(Icons.description_rounded, color: blue, size: 32),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${draft.title}.txt',
                  style: const TextStyle(
                    color: ink,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  '${draft.dateLabel}  •  ${utf8.encode(draft.body).length} B',
                  style: const TextStyle(color: muted, fontSize: 12),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: blue),
        ],
      ),
    );
  }
}

class ContractScreen extends StatefulWidget {
  const ContractScreen({super.key});

  @override
  State<ContractScreen> createState() => _ContractScreenState();
}

class _ContractScreenState extends State<ContractScreen> {
  final _text = TextEditingController();
  final _service = const LegalService();
  bool _loading = false;
  bool _analyzing = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _import() async {
    setState(() => _loading = true);
    try {
      final text = await documentChannel.invokeMethod<String>('import');
      if (text == null || !mounted) return;
      if (text.trim().isEmpty) {
        showMessage(context, 'Faylda o‘qiladigan matn topilmadi.');
        return;
      }
      if (text.length > 30000) {
        showMessage(
          context,
          'Matn juda uzun. Tekshiriladigan bandlarni alohida kiriting.',
        );
        return;
      }
      _text.text = text;
    } on PlatformException catch (error) {
      if (mounted) {
        showMessage(context, error.message ?? 'Faylni ochib bo‘lmadi.');
      }
    } on Exception {
      if (mounted) showMessage(context, 'Faylni ochib bo‘lmadi.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _check() async {
    if (_loading || _analyzing) return;
    final text = _text.text.trim();
    if (text.length < 25 || text.length > 30000) {
      showMessage(
        context,
        'Tekshirish uchun 25–30 000 belgidan iborat matn kiriting.',
      );
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() => _analyzing = true);
    try {
      final analysis = await _service.contract(text);
      if (!mounted) return;
      await openScreen(
        context,
        ChatScreen.contract(contract: (document: text, analysis: analysis)),
      );
    } on FormatException catch (error) {
      if (mounted) showMessage(context, error.message);
    } finally {
      if (mounted) setState(() => _analyzing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return LightPage(
      title: 'Shartnoma tahlili',
      child: ListView(
        padding: const EdgeInsets.all(18),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        children: [
          const Text(
            'Shartnoma matnini kiriting yoki fayl tanlang. Gemini tahlili suhbat sahifasida ochiladi.',
            style: TextStyle(color: muted, height: 1.4),
          ),
          const SizedBox(height: 13),
          OutlinedButton.icon(
            onPressed: _loading || _analyzing ? null : _import,
            icon: const Icon(Icons.upload_file_rounded),
            label: Text(_loading ? 'Fayl o‘qilmoqda...' : 'Fayl ochish'),
          ),
          const SizedBox(height: 13),
          TextField(
            controller: _text,
            maxLength: 30000,
            readOnly: _analyzing,
            minLines: 9,
            maxLines: 16,
            decoration: const InputDecoration(
              labelText: 'Shartnoma matni',
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 8),
          FilledButton.icon(
            onPressed: _loading || _analyzing ? null : _check,
            icon: const Icon(Icons.shield_outlined),
            label: Text(
              _analyzing
                  ? 'Gemini tahlil qilmoqda…'
                  : 'Gemini bilan tahlil qilish',
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Shartnoma va savollaringiz tahlil uchun Gemini’ga yuboriladi.',
            style: TextStyle(color: muted),
          ),
        ],
      ),
    );
  }
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, required this.data});
  final LocalData data;

  @override
  Widget build(BuildContext context) {
    final actions = <(IconData, String, VoidCallback)>[
      (
        Icons.folder_rounded,
        'Saqlangan hujjatlar',
        () => openScreen(context, SavedDrafts(data: data)),
      ),
      (
        Icons.people_alt_rounded,
        'Advokatlar reyestri',
        () => openLink(context, advocateRegistry),
      ),
      (
        Icons.settings_rounded,
        'Sozlamalar',
        () => openScreen(context, ProfileEditor(data: data)),
      ),
    ];
    return ColoredBox(
      color: light,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(17, 15, 17, 17),
        children: [
          const Text(
            'Shaxsiy kabinet',
            style: TextStyle(
              color: ink,
              fontSize: 27,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 17),
          Row(
            children: [
              CircleAvatar(
                radius: 42,
                backgroundImage: AssetImage(art('profile')),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      data.name,
                      style: const TextStyle(
                        color: ink,
                        fontSize: 23,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    if (data.phone.isNotEmpty)
                      Text(
                        data.phone,
                        style: const TextStyle(
                          color: muted,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        gradient: goldGradient,
                        borderRadius: BorderRadius.circular(13),
                      ),
                      child: const Text(
                        'Mahalliy profil',
                        style: TextStyle(
                          color: navy,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 17),
          SilverCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (final (icon, label, action) in actions)
                  ListTile(
                    leading: Icon(icon, color: blue),
                    title: Text(
                      label,
                      style: const TextStyle(
                        color: ink,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    trailing: const Icon(
                      Icons.chevron_right_rounded,
                      color: ink,
                    ),
                    onTap: action,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ProfileEditor extends StatefulWidget {
  const ProfileEditor({super.key, required this.data});
  final LocalData data;

  @override
  State<ProfileEditor> createState() => _ProfileEditorState();
}

class _ProfileEditorState extends State<ProfileEditor> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.data.name);
  late final _phone = TextEditingController(text: widget.data.phone);
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving || !_form.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await widget.data.updateProfile(_name.text.trim(), _phone.text.trim());
      if (mounted) Navigator.pop(context);
    } on Exception {
      if (mounted) showMessage(context, 'Profilni saqlab bo‘lmadi.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return LightPage(
      title: 'Sozlamalar',
      child: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            TextFormField(
              controller: _name,
              maxLength: 45,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Ism'),
              validator: (value) => (value?.trim().isEmpty ?? true)
                  ? 'Ismingizni kiriting'
                  : null,
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _phone,
              maxLength: 24,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Telefon raqami (ixtiyoriy)',
              ),
            ),
            const SizedBox(height: 8),
            FilledButton.icon(
              onPressed: _saving ? null : _save,
              icon: const Icon(Icons.check_rounded),
              label: const Text('Saqlash'),
            ),
          ],
        ),
      ),
    );
  }
}

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DarkPage(
      title: 'Boshqa xizmatlar',
      child: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          SilverCard(
            onTap: () => openScreen(context, const EducationScreen()),
            child: const ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.school_rounded, color: blue),
              title: Text(
                'Huquqiy ta’lim',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
              trailing: Icon(Icons.chevron_right_rounded, color: blue),
            ),
          ),
          const SizedBox(height: 10),
          SilverCard(
            onTap: () => openScreen(context, const TranslatorScreen()),
            child: const ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.translate_rounded, color: blue),
              title: Text(
                'Huquqiy tarjimon',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
              trailing: Icon(Icons.chevron_right_rounded, color: blue),
            ),
          ),
        ],
      ),
    );
  }
}

class EducationScreen extends StatelessWidget {
  const EducationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const topics = [
      (
        'Mehnat shartnomasini o‘qish',
        'Lavozim, ish joyi, ish haqi va ish jadvaliga oid bandlarni alohida ko‘rib chiqing.',
        0,
      ),
      (
        'Oilaviy masalalarda manba topish',
        'Nikoh, ota-ona majburiyatlari va alimentga oid bo‘limlarni Oila kodeksi mundarijasidan qidiring.',
        1,
      ),
      (
        'Bitimni imzolashdan oldin',
        'Tomonlar, to‘lov miqdori, bajarish muddati va nizolarni ko‘rib chiqish tartibini aniqlang.',
        2,
      ),
      (
        'Iste’molchi murojaatiga tayyorlanish',
        'Xarid hujjati, kafolat ma’lumotlari va sotuvchi bilan yozishmalarni bir joyga to‘plang.',
        4,
      ),
    ];
    return LightPage(
      title: 'Huquqiy ta’lim',
      child: ListView(
        padding: const EdgeInsets.all(17),
        children: [
          for (final (title, description, lawIndex) in topics)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: SilverCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: ink,
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(description, style: const TextStyle(color: muted)),
                    TextButton.icon(
                      onPressed: () => openLink(context, laws[lawIndex].url),
                      icon: const Icon(Icons.arrow_outward_rounded, size: 16),
                      label: Text(laws[lawIndex].title),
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

class TranslatorScreen extends StatefulWidget {
  const TranslatorScreen({super.key});

  @override
  State<TranslatorScreen> createState() => _TranslatorScreenState();
}

class _TranslatorScreenState extends State<TranslatorScreen> {
  final _text = TextEditingController();
  final _service = const LegalService();
  String _target = 'Ingliz tili';
  String? _result;
  bool _busy = false;
  static const _terms = LegalService.translationTerms;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _translate() async {
    final text = _text.text.trim();
    if (text.isEmpty || _busy) return;
    if (!_service.online) {
      final entry = _terms.entries
          .where((entry) => searchable(entry.key) == searchable(text))
          .firstOrNull;
      final term = entry?.value;
      setState(
        () => _result = term == null
            ? 'Atama lug‘atda topilmadi. Quyidagi atamalardan birini kiriting.'
            : _target == 'Ingliz tili'
            ? term.$1
            : term.$2,
      );
      return;
    }
    setState(() {
      _busy = true;
      _result = null;
    });
    try {
      final answer = await _service.translate(
        text,
        _target == 'Ingliz tili' ? 'English' : 'Russian',
      );
      if (mounted) setState(() => _result = answer);
    } on Exception {
      if (mounted) {
        showMessage(
          context,
          'Tarjima xizmati javob bermadi. Qayta urinib ko‘ring.',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return LightPage(
      title: 'Huquqiy tarjimon',
      child: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          if (!_service.online) ...[
            const Text(
              'Mahalliy lug‘at o‘zbekcha huquqiy atamalarni ingliz yoki rus tiliga tarjima qiladi.',
              style: TextStyle(color: muted),
            ),
            const SizedBox(height: 12),
          ],
          DropdownButtonFormField<String>(
            initialValue: _target,
            decoration: const InputDecoration(labelText: 'Tarjima tili'),
            items: [
              for (final language in ['Ingliz tili', 'Rus tili'])
                DropdownMenuItem(value: language, child: Text(language)),
            ],
            onChanged: _busy
                ? null
                : (language) => setState(() {
                    _target = language!;
                    _result = null;
                  }),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _text,
            maxLength: _service.online ? 8000 : 100,
            minLines: _service.online ? 4 : 1,
            maxLines: 8,
            decoration: InputDecoration(
              labelText: _service.online ? 'O‘zbekcha matn' : 'O‘zbekcha atama',
            ),
          ),
          FilledButton.icon(
            onPressed: _busy ? null : _translate,
            icon: const Icon(Icons.translate_rounded),
            label: Text(_busy ? 'Tarjima qilinmoqda...' : 'Tarjima qilish'),
          ),
          if (_result != null) ...[
            const SizedBox(height: 12),
            SilverCard(child: SelectableText(_result!)),
          ],
          if (!_service.online) ...[
            const SizedBox(height: 17),
            Wrap(
              spacing: 6,
              children: [
                for (final term in _terms.keys)
                  ActionChip(
                    label: Text(term),
                    onPressed: () {
                      _text.text = term;
                      _translate();
                    },
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
