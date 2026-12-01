import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';

import 'design.dart';
import 'legal_data.dart';
import 'video_meeting.dart';

class MobileDesign extends StatefulWidget {
  const MobileDesign({
    super.key,
    required this.data,
    required this.storageError,
    required this.fallback,
  });

  final LocalData data;
  final bool storageError;
  final Widget fallback;

  @override
  State<MobileDesign> createState() => _MobileDesignState();
}

class _MobileDesignState extends State<MobileDesign> {
  static const _service = LegalService();
  late final WebViewController _controller;
  Timer? _loadDeadline;
  bool _failed = false;
  bool _atHome = true;
  bool _bridgeReady = false;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController();
    _loadDeadline = Timer(const Duration(seconds: 60), _showFallback);
    unawaited(_load());
  }

  @override
  void dispose() {
    _loadDeadline?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final html = await rootBundle.loadString('assets/mobile/index.html');
      await _controller.setBackgroundColor(mobileCanvas);
      await _controller.setJavaScriptMode(JavaScriptMode.unrestricted);
      await _controller.setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (_) {
            if (!mounted || _failed || _bridgeReady) return;
            _loadDeadline?.cancel();
            _loadDeadline = Timer(const Duration(seconds: 15), _showFallback);
          },
          onNavigationRequest: (request) => request.url == 'about:blank'
              ? NavigationDecision.navigate
              : NavigationDecision.prevent,
          onWebResourceError: (error) {
            if (error.isForMainFrame == true) _showFallback();
          },
        ),
      );
      await _controller.addJavaScriptChannel(
        'LegalNative',
        onMessageReceived: (message) => unawaited(_onMessage(message.message)),
      );
      if (mounted && !_failed) await _controller.loadHtmlString(html);
    } on Exception {
      _showFallback();
    }
  }

  void _showFallback() {
    if (mounted && !_failed) setState(() => _failed = true);
  }

  Future<void> _onMessage(String message) async {
    if (!mounted || _failed || message.length > 240000) return;
    int? id;
    try {
      final request = jsonDecode(message) as Map<String, dynamic>;
      id = request['id'] as int;
      final result = await _perform(
        request['action'] as String,
        request['payload'] as Map<String, dynamic>,
      );
      await _respond(id, value: result);
    } on FormatException catch (error) {
      if (id != null) await _respond(id, error: error.message);
    } on PlatformException catch (error) {
      if (id != null) {
        await _respond(id, error: error.message ?? 'Amal bajarilmadi.');
      }
    } catch (_) {
      if (id != null) {
        await _respond(id, error: 'Amal bajarilmadi. Qayta urinib ko‘ring.');
      }
    }
  }

  Future<void> _respond(int id, {Object? value, String? error}) async {
    if (!mounted || _failed) return;
    final result = jsonEncode({'value': value, 'error': error});
    try {
      await _controller.runJavaScript('window.legalResolve?.($id, $result)');
    } on PlatformException {
      // The WebView can be disposed while a document picker or AI request is open.
    }
  }

  Map<String, Object> _state() => {
    'name': widget.data.name,
    'phone': widget.data.phone,
    'drafts': widget.data.drafts.map((draft) => draft.toJson()).toList(),
    'online': _service.online,
    'storageError': widget.storageError,
    'videoAppointments': widget.data.videoAppointments.map(
      (key, value) => MapEntry(key, value.toJson()),
    ),
  };

  Future<Object?> _perform(String action, Map<String, dynamic> payload) async {
    switch (action) {
      case 'ready':
        _bridgeReady = true;
        _loadDeadline?.cancel();
        await WidgetsBinding.instance.endOfFrame;
        return _state();
      case 'route':
        final atHome = payload['home'] == true;
        if (_atHome != atHome) setState(() => _atHome = atHome);
        return null;
      case 'saveDraft':
        final title = _text(payload, 'title', maxLength: 100);
        final body = _text(payload, 'text', maxLength: 5000);
        await widget.data.add(
          Draft(title: title, body: body, createdAt: DateTime.now()),
        );
        return _state();
      case 'deleteDraft':
        final index = payload['index'] as int;
        final draft = widget.data.drafts.elementAtOrNull(index);
        if (draft != null) await widget.data.remove(draft);
        return _state();
      case 'updateProfile':
        final name = _text(payload, 'name', maxLength: 80);
        final phone = _text(payload, 'phone', maxLength: 32, allowEmpty: true);
        await widget.data.updateProfile(name, phone);
        return _state();
      case 'createVideoMeeting':
        final lawyer = _text(payload, 'lawyer', maxLength: 1);
        final date = _text(payload, 'date', maxLength: 10);
        final time = _text(payload, 'time', maxLength: 5);
        final start = DateTime.tryParse(date);
        final now = DateTime.now();
        if (lawyers.elementAtOrNull(int.tryParse(lawyer) ?? lawyers.length) ==
                null ||
            start == null ||
            start.toIso8601String().split('T').first != date ||
            start.isBefore(DateTime(now.year, now.month, now.day)) ||
            !['10:00', '11:30', '14:00', '16:00'].contains(time)) {
          throw const FormatException(
            'Uchrashuv sanasi va vaqtini tekshiring.',
          );
        }
        final appointment = VideoAppointment(
          date: date,
          time: time,
          room: VideoMeeting.createRoom(),
        );
        await widget.data.saveVideoAppointment(lawyer, appointment);
        return appointment.toJson();
      case 'openVideoMeeting':
        await VideoMeeting.open(_text(payload, 'room', maxLength: 40));
        return null;
      case 'copyVideoMeeting':
        await VideoMeeting.copyLink(_text(payload, 'room', maxLength: 40));
        return null;
      case 'import':
        final text = await documentChannel.invokeMethod<String>('import');
        if (text == null) return null;
        if (text.trim().isEmpty) {
          throw const FormatException('Faylda o‘qiladigan matn topilmadi.');
        }
        if (text.length > 30000) {
          throw const FormatException(
            'Matn juda uzun. Tekshiriladigan bandlarni alohida kiriting.',
          );
        }
        return text;
      case 'export':
        final title = _text(payload, 'title', maxLength: 120);
        final text = _text(payload, 'text', maxLength: 30000);
        final name = title.replaceAll(RegExp(r'[\\/:*?"<>|]'), '-');
        return documentChannel.invokeMethod<bool>('export', {
          'name': '$name.txt',
          'text': text,
        });
      case 'chat':
        final input = _text(payload, 'text', maxLength: 2000);
        final answer = await _service.reply([ChatEntry(input, user: true)]);
        return {
          'text': answer.text,
          'sources': answer.sources.map(_law).toList(),
        };
      case 'laws':
        final input = _text(payload, 'text', maxLength: 2000);
        return laws.where((law) => law.matches(input)).map(_law).toList();
      case 'contract':
      case 'contractChat':
        final input = _text(payload, 'text', maxLength: 30000);
        if (input.length < 25) {
          throw const FormatException(
            'Tekshirish uchun kamida 25 belgi kiriting.',
          );
        }
        if (action == 'contract') return _service.contract(input);
        final analysis = payload['analysis'] as String;
        final messages = payload['messages'] as List<dynamic>;
        final history = [
          for (final message in messages)
            ChatEntry(
              message['text'] as String,
              user: message['role'] == 'user',
            ),
        ];
        return _service.contract(input, analysis: analysis, history: history);
      case 'translate':
        final input = _text(payload, 'text', maxLength: 8000);
        final target = payload['target'] == 'Rus tili' ? 'Russian' : 'English';
        return _service.translate(input, target);
      case 'openLink':
        final input = _text(payload, 'url', maxLength: 1000);
        final uri = Uri.parse(input);
        if (uri.scheme != 'https' || !['lex.uz', 'gov.uz'].contains(uri.host)) {
          throw const FormatException('Havolani ochib bo‘lmadi.');
        }
        if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
          throw const FormatException('Havolani ochib bo‘lmadi.');
        }
        return null;
      default:
        throw const FormatException('Amal topilmadi.');
    }
  }

  String _text(
    Map<String, dynamic> payload,
    String key, {
    required int maxLength,
    bool allowEmpty = false,
  }) {
    final text = (payload[key] as String).trim();
    if ((!allowEmpty && text.isEmpty) || text.length > maxLength) {
      throw const FormatException('Kiritilgan matn uzunligini tekshiring.');
    }
    return text;
  }

  Map<String, String> _law(Law law) => {
    'title': law.title,
    'category': law.area,
    'desc': law.description,
    'url': law.url.toString(),
  };

  @override
  Widget build(BuildContext context) {
    if (_failed) return widget.fallback;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: lightSystemBars.copyWith(systemNavigationBarColor: mobileCanvas),
      child: PopScope(
        canPop: _atHome,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop && !_atHome) {
            unawaited(_controller.runJavaScript('window.legalBack?.()'));
          }
        },
        child: Scaffold(
          backgroundColor: mobileCanvas,
          body: SafeArea(child: WebViewWidget(controller: _controller)),
        ),
      ),
    );
  }
}
