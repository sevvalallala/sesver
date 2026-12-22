part of '../main.dart';

final voice = FlutterTts();
int _voiceRequest = 0;
Future<void> stopVoice() async {
  _voiceRequest++;
  voice.setErrorHandler((_) {});
  try {
    await voice.stop();
  } catch (_) {}
}

Future<void> speak(String text, double rate) async {
  final request = ++_voiceRequest;
  const message =
      'Yerel Türkçe ses bulunamadı. Cihazın ses ayarlarını kontrol et. Görsel kartları kullanmaya devam edebilirsin.';
  try {
    await voice.stop();
    final selected = await localTurkishVoice(voice);
    if (request != _voiceRequest) return;
    if (selected == null) {
      notice(message);
      return;
    }
    voice.setErrorHandler((e) {
      if (request == _voiceRequest &&
          !['canceled', 'interrupted'].contains(e)) {
        notice('Seslendirilemedi. Türkçe ses ayarlarını kontrol et.');
      }
    });
    await voice.setLanguage(selected['locale']!);
    await voice.setVoice(selected);
    await voice.setSpeechRate(kIsWeb ? rate * 2 : rate);
    if (request != _voiceRequest) return;
    if (await voice.speak(text) == 0) {
      notice(message);
    }
  } catch (_) {
    notice(message);
  }
}

class Recorder extends StatefulWidget {
  final int id;
  const Recorder(this.id, {super.key});
  @override
  State<Recorder> createState() => _RecorderState();
}

class _RecorderState extends State<Recorder>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;
  void interrupt() {
    player?.stop();
    if (recording && !busy) {
      toggle();
    }
  }

  AudioRecorder? mic;
  AudioPlayer? player;
  Uint8List? bytes;
  bool busy = false, recording = false, saved = false;
  Future<void> toggle() async {
    setState(() => busy = true);
    try {
      final r = mic ??= AudioRecorder();
      if (!recording) {
        if (!await r.hasPermission()) {
          notice('Mikrofon izni verilmedi. Kayıt olmadan devam edebilirsin.');
          return;
        }
        await stopVoice();
        await player?.stop();
        final path = kIsWeb
            ? ''
            : '${(await getTemporaryDirectory()).path}/${uid()}.wav';
        if (!mounted) return;
        await r.start(
          const RecordConfig(
            encoder: AudioEncoder.wav,
            numChannels: 1,
            sampleRate: 24000,
          ),
          path: path,
        );
        recording = true;
        bytes = null;
        saved = false;
      } else {
        final path = await r.stop();
        recording = false;
        if (path == null) throw StateError('Kayıt yok');
        bytes = await consumeRecording(path);
      }
    } catch (_) {
      recording = false;
      notice(
        'Kayıt yapılamadı. Mikrofonu ve izni kontrol et veya kayıtsız devam et.',
      );
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  void dispose() {
    if (recording) {
      mic?.cancel().whenComplete(() => mic?.dispose());
    } else {
      mic?.dispose();
    }
    player?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext c) {
    super.build(c);
    return panel([
      if (recording)
        Semantics(liveRegion: true, child: Text('Ses kaydediliyor…')),
      action(
        recording
            ? 'Kaydı durdur'
            : bytes == null
            ? 'Ses kaydı al'
            : 'Yeniden kaydet',
        busy ? null : toggle,
        recording ? Icons.stop : Icons.mic_none,
      ),
      if (bytes != null && !busy)
        row([
          tool(
            'Dinle',
            Icons.play_arrow,
            () => play(player ??= AudioPlayer(), bytes!),
          ),
          tool('Durdur', Icons.stop, () => player?.stop()),
          tool('Geçici kaydı sil', Icons.delete_outline, () {
            player?.stop();
            setState(() => bytes = null);
          }),
          TextButton(
            onPressed: saved || busy
                ? null
                : () async {
                    final s = read(c);
                    final key = 'a${uid()}';
                    setState(() => busy = true);
                    try {
                      await s.box.put(key, bytes);
                      if (!mounted) {
                        await s.box.delete(key);
                        return;
                      }
                      s.list('clips').insert(0, {
                        'key': key,
                        'date': DateTime.now().millisecondsSinceEpoch,
                        'id': widget.id,
                      });
                      s.save();
                      setState(() => saved = true);
                    } catch (_) {
                      notice('Ses kaydedilemedi.');
                    } finally {
                      if (mounted) setState(() => busy = false);
                    }
                  },
            child: Text(saved ? 'Kaydedildi' : 'Sakla'),
          ),
        ]),
      if (!saved)
        const Text(
          'Kayıt isteğe bağlı. Kaydı korumak için sonraki adımdan önce Sakla düğmesine dokun.',
        ),
    ], color: tint(1));
  }
}

Future<void> play(AudioPlayer player, Uint8List? bytes) async {
  try {
    await stopVoice();
    if (bytes == null) {
      notice('Kayıt bulunamadı.');
      return;
    }
    await player.stop();
    await player.play(BytesSource(bytes, mimeType: 'audio/wav'));
  } catch (_) {
    notice('Ses çalınamadı.');
  }
}
