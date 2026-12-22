import 'dart:js_interop';
import 'dart:typed_data';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:http/http.dart' as http;
import 'package:web/web.dart' as web;

/// Web speech engines may also advertise remote services. Keep phrases local.
Future<Map<String, String>?> localTurkishVoice(FlutterTts engine) async {
  final voices = web.window.speechSynthesis.getVoices().toDart;
  for (final v in voices) {
    if (v.localService &&
        v.lang.toLowerCase().split(RegExp('[-_]')).first == 'tr') {
      return {'name': v.name, 'locale': v.lang};
    }
  }
  return null;
}

Future<Uint8List> consumeRecording(String url) async {
  final blob = Uri.parse(url);
  if (blob.scheme != 'blob') {
    throw const FormatException('Geçersiz ses kaynağı');
  }
  try {
    return await http.readBytes(blob);
  } finally {
    web.URL.revokeObjectURL(url);
  }
}
