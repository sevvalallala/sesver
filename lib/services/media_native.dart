import 'dart:io';
import 'dart:typed_data';
import 'package:flutter_tts/flutter_tts.dart';

Future<Map<String, String>?> localTurkishVoice(FlutterTts engine) async {
  final voices = await engine.getVoices as List;
  for (final v in voices) {
    final locale = v['locale'] as String;
    if (locale.toLowerCase().split(RegExp('[-_]')).first == 'tr' &&
        v['network_required'].toString() == '0') {
      return {'name': v['name'] as String, 'locale': locale};
    }
  }
  return null;
}

Future<Uint8List> consumeRecording(String path) async {
  final f = File(path);
  try {
    return await f.readAsBytes();
  } finally {
    await f.delete();
  }
}
