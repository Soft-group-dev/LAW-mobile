import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

String searchable(String text) => text
    .toLowerCase()
    .replaceAll(RegExp(r"[ʻʼ’‘`']"), '')
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim();

class Law {
  const Law(this.title, this.area, this.description, this.keywords, this.id);

  final String title;
  final String area;
  final String description;
  final String keywords;
  final String id;

  Uri get url => Uri.https('lex.uz', '/uz/docs/$id');
  bool matches(String query) =>
      searchable('$title $area $description $keywords')
          .contains(searchable(query));
}

const laws = [
  Law(
    'Mehnat kodeksi',
    'Mehnat huquqi',
    'Mehnat shartnomasi, ish vaqti, ta’til va ish haqi bo‘yicha rasmiy manba.',
    'ishdan boshatish haydal shartnoma xodim ish beruvchi oylik',
    '-6257288',
  ),
  Law(
    'Oila kodeksi',
    'Oilaviy huquq',
    'Nikoh, oilaviy munosabatlar, farzandlar va alimentga oid rasmiy manba.',
    'ajrashish taloq farzand aliment bola nikoh oila',
    '-104720',
  ),
  Law(
    'Fuqarolik kodeksi',
    'Fuqarolik huquqi',
    'Bitimlar, mulk huquqi va majburiyatlarning umumiy qoidalari.',
    'qarz ijara bitim uy mulk shartnoma oldi sotdi',
    '-111189',
  ),
  Law(
    'O‘zbekiston Respublikasi Konstitutsiyasi',
    'Asosiy huquqlar',
    'Asosiy huquqlar, erkinliklar va ularni himoya qilish kafolatlari.',
    'huquq qonun erkinlik konstitutsiya',
    '-6445145',
  ),
  Law(
    'Iste’molchilarning huquqlarini himoya qilish to‘g‘risida',
    'Iste’molchi huquqi',
    'Tovarlar va xizmatlar yuzasidan iste’molchi huquqlariga oid rasmiy manba.',
    'sotuvchi dokondan qaytarish pul mahsulot xarid kafolat',
    '-4704',
  ),
];

final advocateRegistry = Uri.https('gov.uz', '/oz/advice/722/document/1272');

class Lawyer {
  const Lawyer(
    this.name,
    this.area,
    this.avatar,
    this.rating,
    this.reviews,
    this.price,
  );

  final String name;
  final String area;
  final String avatar;
  final String rating;
  final int reviews;
  final String price;
}

const lawyers = [
  Lawyer(
    'Azizbek Karimov',
    'Mehnat huquqi',
    'lawyer_azizbek',
    '4.9',
    520,
    '250 000',
  ),
  Lawyer(
    'Mehriniso Raximova',
    'Oilaviy huquq',
    'lawyer_mehriniso',
    '4.8',
    413,
    '300 000',
  ),
  Lawyer(
    'Javlonbek Sultanov',
    'Fuqarolik huquqi',
    'lawyer_javlonbek',
    '4.7',
    390,
    '200 000',
  ),
];

class Draft {
  const Draft({
    required this.title,
    required this.body,
    required this.createdAt,
  });

  final String title;
  final String body;
  final DateTime createdAt;

  String get dateLabel =>
      '${createdAt.day.toString().padLeft(2, '0')}.'
      '${createdAt.month.toString().padLeft(2, '0')}.${createdAt.year}';

  Map<String, Object> toJson() => {
    'title': title,
    'body': body,
    'createdAt': createdAt.toIso8601String(),
  };

  factory Draft.fromJson(Map<String, dynamic> json) => Draft(
    title: json['title'] as String,
    body: json['body'] as String,
    createdAt: DateTime.parse(json['createdAt'] as String),
  );
}

class LocalData extends ChangeNotifier {
  LocalData(this._file);

  final File? _file;
  Future<void> _write = Future.value();
  bool onboarded = false;
  String name = 'Mubina';
  String phone = '';
  List<Draft> drafts = const [];
  Map<String, VideoAppointment> videoAppointments = const {};

  static Future<LocalData> load() async {
    final directory = await getApplicationSupportDirectory();
    final file = File(
      '${directory.path}${Platform.pathSeparator}legal_ai.json',
    );
    final data = LocalData(file);
    if (await file.exists()) {
      final saved =
          jsonDecode(await file.readAsString()) as Map<String, dynamic>;
      data.onboarded = saved['onboarded'] == true;
      data.name = saved['name'] as String? ?? data.name;
      data.phone = saved['phone'] as String? ?? '';
      data.drafts = List.unmodifiable(
        (saved['drafts'] as List? ?? []).map(
          (item) => Draft.fromJson(item as Map<String, dynamic>),
        ),
      );
      final appointments = saved['videoAppointments'] as Map<String, dynamic>?;
      if (appointments != null) {
        data.videoAppointments = Map.unmodifiable(
          appointments.map(
            (key, value) => MapEntry(
              key,
              VideoAppointment.fromJson(value as Map<String, dynamic>),
            ),
          ),
        );
      }
    }
    return data;
  }

  Future<void> finishOnboarding() => _change(() => onboarded = true);
  Future<void> updateProfile(String name, String phone) => _change(() {
    this.name = name;
    this.phone = phone;
  });
  Future<void> add(Draft draft) =>
      _change(() => drafts = List.unmodifiable([draft, ...drafts]));
  Future<void> remove(Draft draft) => _change(
    () => drafts = List.unmodifiable(drafts.where((item) => item != draft)),
  );
  Future<void> saveVideoAppointment(
    String lawyer,
    VideoAppointment appointment,
  ) => _change(
    () => videoAppointments = Map.unmodifiable({
      ...videoAppointments,
      lawyer: appointment,
    }),
  );

  Future<void> _change(VoidCallback change) {
    final previous = _write;
    final next = () async {
      try {
        await previous;
      } on Exception {
        // A failed write has already restored the previous state.
      }
      final oldOnboarded = onboarded;
      final oldName = name;
      final oldPhone = phone;
      final oldDrafts = drafts;
      final oldAppointments = videoAppointments;
      change();
      try {
        final file = _file;
        if (file != null) {
          await file.parent.create(recursive: true);
          final pending = File('${file.path}.tmp');
          await pending.writeAsString(
            jsonEncode({
              'onboarded': onboarded,
              'name': name,
              'phone': phone,
              'drafts': drafts.map((item) => item.toJson()).toList(),
              'videoAppointments': videoAppointments.map(
                (key, value) => MapEntry(key, value.toJson()),
              ),
            }),
            flush: true,
          );
          await pending.rename(file.path);
        }
      } catch (_) {
        onboarded = oldOnboarded;
        name = oldName;
        phone = oldPhone;
        drafts = oldDrafts;
        videoAppointments = oldAppointments;
        rethrow;
      }
      notifyListeners();
    }();
    _write = next;
    return next;
  }
}

class VideoAppointment {
  const VideoAppointment({
    required this.date,
    required this.time,
    required this.room,
  });

  final String date;
  final String time;
  final String room;

  Map<String, String> toJson() => {'date': date, 'time': time, 'room': room};

  factory VideoAppointment.fromJson(Map<String, dynamic> json) =>
      VideoAppointment(
        date: json['date'] as String,
        time: json['time'] as String,
        room: json['room'] as String,
      );
}

const documentChannel = MethodChannel('legal_ai/documents');

class ChatEntry {
  const ChatEntry(this.text, {this.user = false, this.sources = const []});
  final String text;
  final bool user;
  final List<Law> sources;
}

class LegalService {
  const LegalService();

  static const endpoint = String.fromEnvironment('LEGAL_API_URL');
  bool get online => endpoint.isNotEmpty;

  Future<ChatEntry> reply(List<ChatEntry> history) async {
    final topic = _topic(history.last.text);
    if (online) {
      try {
        final text = await _request('chat', {
          'messages': history.reversed
              .take(12)
              .toList()
              .reversed
              .map(
                (entry) => {
                  'role': entry.user ? 'user' : 'assistant',
                  'content': entry.text,
                },
              )
              .toList(),
          if (topic != null) 'source': '${topic.title} — ${topic.url}',
        });
        return ChatEntry(text, sources: topic == null ? [] : [topic]);
      } on Exception {
        final local = _offlineReply(history.last.text, topic);
        return ChatEntry(
          'AI xizmati bilan aloqa uzildi.\n\n${local.text}',
          sources: local.sources,
        );
      }
    }
    return _offlineReply(history.last.text, topic);
  }

  static const translationTerms = <String, (String, String)>{
    'shartnoma': ('contract', 'договор'),
    'ariza': ('application', 'заявление'),
    'shikoyat': ('complaint', 'жалоба'),
    'ish beruvchi': ('employer', 'работодатель'),
    'mehnat shartnomasi': ('employment contract', 'трудовой договор'),
    'majburiyat': ('obligation', 'обязательство'),
    'ishonchnoma': ('power of attorney', 'доверенность'),
    'ijara': ('lease', 'аренда'),
    'da’vo arizasi': ('statement of claim', 'исковое заявление'),
    'tomonlar': ('parties', 'стороны'),
  };

  Future<String> translate(String text, String target) async {
    if (online) return _request('translate', {'text': text, 'target': target});
    final input = searchable(text);
    final russian = target == 'Russian';
    if (input ==
        'tomonlar shartnoma shartlarini bajarish majburiyatini oladi.') {
      return russian
          ? 'Стороны обязуются выполнять условия договора.'
          : 'The parties undertake to fulfill the terms of the agreement.';
    }
    final term = translationTerms.entries
        .where((entry) => searchable(entry.key) == input)
        .firstOrNull
        ?.value;
    if (term == null) {
      return 'Atama lug‘atda topilmadi. Namuna jumla yoki huquqiy atama kiriting.';
    }
    return russian ? term.$2 : term.$1;
  }

  Future<String> contract(
    String document, {
    String? analysis,
    List<ChatEntry> history = const [],
  }) async {
    if (!online) {
      throw const FormatException('Gemini uchun server manzilini sozlang.');
    }
    try {
      return await _request(analysis == null ? 'contract' : 'contract/chat', {
        'document': document,
        if (analysis != null) ...{
          'analysis': String.fromCharCodes(analysis.runes.take(16000)),
          'messages': [
            for (final entry in history.reversed.take(7).toList().reversed)
              {
                'role': entry.user ? 'user' : 'assistant',
                'text': String.fromCharCodes(
                  entry.text.runes.take(entry.user ? 2000 : 8000),
                ),
              },
          ],
        },
      });
    } on FormatException {
      rethrow;
    } on Exception {
      throw const FormatException(
        'Gemini javob bermadi. Qayta urinib ko‘ring.',
      );
    }
  }

  Future<String> _request(String route, Map<String, Object> payload) async {
    final base = Uri.parse(endpoint.endsWith('/') ? endpoint : '$endpoint/');
    if (!base.hasAuthority || !['http', 'https'].contains(base.scheme)) {
      throw const FormatException('API manzili noto‘g‘ri');
    }
    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 15);
    try {
      return await (() async {
        final request = await client.postUrl(base.resolve(route));
        request.headers.contentType = ContentType.json;
        final body = utf8.encode(jsonEncode(payload));
        request.contentLength = body.length;
        request.add(body);
        final response = await request.close();
        if (route.startsWith('contract') && response.statusCode == 503) {
          throw const FormatException(
            'Serverda Gemini API kaliti sozlanmagan.',
          );
        }
        if (response.statusCode != 200) {
          throw const HttpException('AI xizmati mavjud emas');
        }
        final json = jsonDecode(
          await utf8.decoder.bind(response).join(),
        ) as Map<String, dynamic>;
        final text = json['text'];
        if (text is! String || text.trim().isEmpty) {
          throw const FormatException('Javob bo‘sh');
        }
        return text.trim();
      })().timeout(const Duration(seconds: 90));
    } finally {
      client.close(force: true);
    }
  }

  Law? _topic(String question) {
    final input = searchable(question);
    const keywords = [
      [
        'ishdan',
        'boshat',
        'xodim',
        'ish haq',
        'mehnat',
        'tatil',
        'oylik',
        'ish beruvchi',
      ],
      ['aliment', 'ajrash', 'nikoh', 'oilaviy', 'farzand'],
      ['ijara', 'qarz', 'mulk', 'shartnoma', 'bitim'],
      ['konstitutsiya', 'erkinlik', 'asosiy huquq'],
      ['istemolchi', 'sotuvchi', 'mahsulot', 'xarid', 'qaytar'],
    ];
    for (var i = 0; i < keywords.length; i++) {
      if (keywords[i].any(input.contains)) return laws[i];
    }
    return null;
  }

  ChatEntry _offlineReply(String question, Law? topic) {
    final input = searchable(question);
    if (input.startsWith('salom') && topic == null && input.length < 28) {
      return const ChatEntry(
        'Salom! Mehnat, oila, shartnoma yoki iste’molchi huquqi bo‘yicha savolingizni yozing.',
      );
    }
    if (input.contains('ariza') || input.contains('shikoyat')) {
      return const ChatEntry(
        'Hujjat tayyorlash bo‘limida ariza yoki shikoyatni tanlang. Odatda matnda kimga murojaat qilayotganingiz, voqea tafsilotlari va aniq so‘rovingiz ko‘rsatiladi.',
      );
    }
    if (input.contains('ishdan') || input.contains('boshat')) {
      return ChatEntry(
        'Ishdan bo‘shatish bo‘yicha buyruq, mehnat shartnomasi va yozishmalarni bir joyga to‘plang. Buyruqda ko‘rsatilgan sababni Mehnat kodeksining amaldagi matni bilan solishtiring. Qaysi asos yoki modda ko‘rsatilgan?',
        sources: [laws[0]],
      );
    }
    if (topic != null) {
      return ChatEntry(
        '${topic.description} Qonun matniga quyidagi havola orqali o‘tishingiz mumkin. Aniq vaziyatni tahlil qilish uchun mavzu va hujjatdagi tegishli bandni aniqlashtiring.',
        sources: [topic],
      );
    }
    return const ChatEntry(
      'Mos mavzuni aniqlash uchun savolni aniqroq yozing. Gap mehnat, oila, shartnoma yoki iste’molchi huquqi haqida ketyaptimi?',
    );
  }
}
