import 'dart:math';

import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

class VideoMeeting {
  static final _roomPattern = RegExp(r'^legalai-[0-9a-f]{32}$');

  static String createRoom() {
    final random = Random.secure();
    final token = List.generate(
      16,
      (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
    return 'legalai-$token';
  }

  static Uri link(String room) {
    if (!_roomPattern.hasMatch(room)) {
      throw const FormatException('Uchrashuv havolasi yaroqsiz.');
    }
    return Uri.https('meet.jit.si', '/$room');
  }

  static Future<void> open(String room) async {
    if (!await launchUrl(link(room), mode: LaunchMode.externalApplication)) {
      throw const FormatException('Video uchrashuvni ochib bo‘lmadi.');
    }
  }

  static Future<void> copyLink(String room) =>
      Clipboard.setData(ClipboardData(text: link(room).toString()));
}
