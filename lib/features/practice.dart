part of '../main.dart';

class Practice extends StatefulWidget {
  final int id;
  const Practice(this.id, {super.key});
  @override
  State<Practice> createState() => _PracticeState();
}

class _PracticeState extends State<Practice> with WidgetsBindingObserver {
  int get id => widget.id;
  late Store s;
  late int index, level;
  final timer = Stopwatch();
  final built = <String>[], chat = <String>[];
  List<String> pool = [];
  List<int> options = [];
  var recorder = GlobalKey<_RecorderState>();
  int errors = 0, hints = 0, step = 0, branch = 0, hint = 0;
  int? comfort;
  bool paused = false, done = false, review = false, hard = false;
  double font = 24;
  String feedback = '';
  bool get dialogue => id >= 12 && id < 18;
  bool get speech => id < 5 || dialogue;
  List get photos => s.list('cards').where((m) => m['photo'] != null).toList();
  int get count => switch (id) {
    0 || 4 => 4,
    1 => topics.length,
    2 || 3 => 10,
    8 => 2,
    9 => pairs.length,
    18 => photos.length,
    _ => items.length,
  };
  int get number =>
      index % count +
      switch (id) {
        0 || 4 => level * 4,
        8 => level * 2,
        _ => 0,
      };
  String get word => id == 18 ? photos[number]['name'] : items[number].$1;
  String get line => dialogues[id - 12][[0, 3 + branch, 7][step]];
  String get prompt => switch (id) {
    0 || 4 => readings[number],
    1 => topics[number],
    2 => 'Resimde neler görüyorsun?',
    3 => stories[number],
    5 => 'Bu nedir?',
    6 => word,
    7 => 'Eksik harfi seç.',
    8 => 'Kelimelere sırayla dokun.',
    9 => '${pairs[number].$1} ile hangisi birlikte kullanılır?',
    10 => '$word hangi grupta?',
    11 => number == 0 ? 'Kırmızı elmayı seç.' : 'Şu nesneyi seç: $word.',
    18 => 'Bu kim veya ne?',
    _ => line,
  };
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    s = read(context);
    level = s.level;
    final attempts = s.history
        .where((a) => a['id'] == id && a['level'] == level)
        .toList();
    index = nextItem(attempts, count);
    prepare();
  }

  void prepare() {
    if (!speech) timer.reset();
    timer.start();
    built.clear();
    feedback = '';
    done = false;
    hint = 0;
    errors = 0;
    hints = 0;
    hard = false;
    if (id == 8) {
      pool = sentences[number].first.split(' ')..shuffle();
      if (accepts(number, pool)) {
        pool = pool.reversed.toList();
      }
    }
    final size = id == 9
        ? pairs.length
        : id == 10
        ? categories.length
        : items.length;
    final target = id == 10 ? items[number].$2 : number;
    final choices = List.generate(size, (i) => i)
      ..remove(target)
      ..shuffle();
    if (id == 6 && level > 0) {
      // Similar alternatives make listening more selective at higher levels.
      int similarity(int n) =>
          (items[n].$2 == items[target].$2 ? level : 0) +
          (items[n].$1[0] == items[target].$1[0] ? 1 : 0);
      choices.sort((a, b) => similarity(b).compareTo(similarity(a)));
    }
    options = [target, ...choices.take(id == 6 ? 3 : level + 1)]..shuffle();
    announce();
  }

  void announce() {
    if (s.data['audio'] == true || id == 6) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !paused && !review) speak(prompt, s.rate);
      });
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if ((state == AppLifecycleState.paused ||
            state == AppLifecycleState.hidden) &&
        !paused &&
        !review) {
      pause();
    }
  }

  void pause() {
    recorder.currentState?.interrupt();
    stopVoice();
    timer.stop();
    setState(() => paused = true);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    stopVoice();
    timer.stop();
    super.dispose();
  }

  void check(bool ok) {
    setState(() {
      done = ok;
      if (!ok) errors++;
      feedback = ok ? 'Evet, doğru!' : 'Bir kez daha deneyebilirsin.';
    });
  }

  void reset() {
    setState(() {
      feedback = '';
      hint = 0;
      done = false;
      built.clear();
    });
  }

  void finish() {
    timer.stop();
    stopVoice();
    final before = today(s);
    s.history.insert(0, {
      'id': id,
      'date': DateTime.now().millisecondsSinceEpoch,
      'time': timer.elapsed.inSeconds,
      'level': level,
      'index': index,
      'errors': errors,
      'hints': hints,
      'comfort': comfort,
      'hard': hard,
      if ([5, 6, 7, 10, 11].contains(id)) 'word': word,
      if (id == 9) 'word': pairs[number].$1,
    });
    s.save();
    Navigator.pop(context);
    notice(
      s.data['notify'] == true &&
              before < s.minutes * 60 &&
              today(s) >= s.minutes * 60
          ? 'Günlük hedefine ulaştın!'
          : 'Çalışman kaydedildi.',
    );
  }

  void end() {
    timer.stop();
    stopVoice();
    setState(() => review = true);
  }

  @override
  Widget build(BuildContext c) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          activities[id].$1,
          maxLines: 2,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        actions: [if (!paused && !review) tool('Ara ver', Icons.pause, pause)],
      ),
      body: SafeArea(
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (paused)
              Center(
                child: action('Devam et', () {
                  timer.start();
                  setState(() => paused = false);
                }, Icons.play_arrow),
              ),
            Offstage(
              offstage: paused,
              child: review
                  ? page([
                      panel([
                        const Icon(Icons.spa_outlined, size: 54, color: purple),
                        gap(),
                        title('Kendine zaman ayırdın.'),
                        Text(duration(timer.elapsed.inSeconds)),
                      ], color: tint(2)),
                      if (speech) ...[
                        title('Kendini ne kadar rahat hissettin?'),
                        gap(),
                        for (int i = 1; i <= 5; i++)
                          RadioListTile<int>(
                            value: i,
                            groupValue: comfort,
                            title: Text(
                              [
                                'Hiç rahat değildim',
                                'Biraz rahattım',
                                'Orta düzeyde',
                                'Rahattım',
                                'Çok rahattım',
                              ][i - 1],
                            ),
                            onChanged: (v) => setState(() => comfort = v),
                          ),
                      ],
                      CheckboxListTile(
                        value: hard,
                        title: const Text(
                          'Zorlandım, tekrar çalışmak isterim.',
                        ),
                        onChanged: (v) => setState(() => hard = v!),
                      ),
                      gap(),
                      action('Tamamla', finish, Icons.check),
                    ])
                  : page([
                      row([
                        Chip(label: Text(levels[level])),
                        if (!dialogue) Text('${index % count + 1} / $count'),
                        tool(
                          'Dinle',
                          Icons.volume_up_outlined,
                          () => speak(prompt, s.rate),
                        ),
                        tool('Sesi durdur', Icons.stop, stopVoice),
                      ]),
                      gap(),
                      if (dialogue)
                        ...conversation()
                      else if (id < 5) ...[
                        if (id == 2) ...[Scene(number), gap()],
                        if (id == 3) ...[
                          title('Hikâyeyi kendi sözlerinle tamamla.', 18),
                          gap(),
                        ],
                        panel([
                          Text(
                            prompt,
                            style: TextStyle(fontSize: font, height: 1.55),
                          ),
                          row([
                            tool(
                              'Yazıyı küçült',
                              Icons.text_decrease,
                              font <= 18
                                  ? null
                                  : () => setState(() => font -= 2),
                            ),
                            tool(
                              'Yazıyı büyüt',
                              Icons.text_increase,
                              font >= 40
                                  ? null
                                  : () => setState(() => font += 2),
                            ),
                          ]),
                        ], color: tint(id)),
                        if (id == 4 && !paused) const Rhythm(),
                      ] else
                        ...language(),
                      if (speech) Recorder(id, key: recorder),
                      if (!dialogue) ...[
                        if (speech || done) ...[
                          action('Çalışmayı bitir', end, Icons.done),
                          gap(10),
                        ],
                        if (!speech)
                          TextButton(
                            onPressed: reset,
                            child: const Text('Tekrar dene'),
                          ),
                        if (!done)
                          secondary(
                            id == 1
                                ? 'Konuyu değiştir'
                                : speech
                                ? 'Sonraki'
                                : 'Atla',
                            () {
                              stopVoice();
                              setState(() {
                                index++;
                                recorder = GlobalKey<_RecorderState>();
                                prepare();
                              });
                            },
                          ),
                      ] else
                        action(
                          'Konuşmamı Bitirdim',
                          () => respond('Kendi yanıtımı söyledim.', 0),
                          Icons.done,
                        ),
                    ]),
            ),
          ],
        ),
      ),
    );
  }

  void respond(String answer, int choice) {
    if (step == 2) {
      end();
      return;
    }
    stopVoice();
    setState(() {
      chat.addAll([line, answer]);
      if (step == 0) branch = choice;
      step++;
      recorder = GlobalKey<_RecorderState>();
    });
    announce();
  }

  List<Widget> conversation() {
    final d = dialogues[id - 12];
    return [
      for (int i = 0; i < chat.length; i++) bubble(chat[i], i.isOdd),
      bubble(line, false),
      const Text(
        'Bir yanıt seç veya kendi cümleni söyle. Kayıtlar değerlendirilmez. Kendi yanıtınla ilk örnek üzerinden ilerlersin.',
      ),
      gap(),
      for (int i = 0; i < 2; i++)
        Builder(
          builder: (c) {
            final answer = d[[1, 5, 8][step] + i];
            return panel([
              secondary(answer, () => respond(answer, i)),
              row([
                tool(
                  'Yanıtı dinle',
                  Icons.volume_up,
                  () => speak(answer, s.rate),
                ),
                tool('Kartlarıma ekle', Icons.playlist_add, () {
                  s.addCard(answer);
                  notice('Benim Sesim kartlarına eklendi.');
                }),
              ]),
            ]);
          },
        ),
    ];
  }

  Widget bubble(String text, bool own) => Padding(
    padding: EdgeInsets.only(left: own ? 34 : 0, right: own ? 0 : 34),
    child: panel([
      Text(
        own ? 'Sen' : 'Karşındaki kişi',
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      Text(text, style: const TextStyle(fontSize: 19)),
    ], color: tint(own ? 2 : 1)),
  );
  List<Widget> language() {
    final item = items[number % items.length];
    final clues = id == 18
        ? [photos[number]['category'] as String, word]
        : [
            item.$3,
            '${word[0]} harfiyle başlar.',
            '${word.substring(0, 2)}…',
            word,
          ];
    final missing = (word.length - 1 - level).clamp(0, word.length - 1);
    final pos = word[missing] == ' ' ? 0 : missing;
    final letters = [
      word[pos],
      ...['a', 'e', 'u', 'o', 'i'].where((l) => l != word[pos]).take(1 + level),
    ];
    final offset = index % letters.length;
    return [
      panel([
        title(id == 6 ? 'Duyduğun kelimeyi seç.' : prompt),
        gap(),
        if ([5, 7, 10].contains(id)) picture(number),
        if (id == 18) photo(s, photos[number]),
        if (id == 5 || id == 18) ...[
          for (final clue in clues.take(hint))
            Text(clue, style: const TextStyle(fontSize: 21)),
          if (!done) ...[
            row([
              if (hint < clues.length)
                secondary(
                  'İpucu',
                  () => setState(() {
                    hint++;
                    hints++;
                  }),
                ),
              secondary('Yanıtı dinle', () {
                hints++;
                speak(word, s.rate);
              }),
            ]),
            gap(),
            action(
              'Bildim',
              () => setState(() {
                done = true;
                feedback = word;
              }),
            ),
          ],
        ] else if (id == 6 || id == 11) ...[
          row([
            for (final i in options)
              OutlinedButton(
                onPressed: done ? null : () => check(i == number),
                child: picture(i, 64),
              ),
          ]),
          if (id == 6)
            TextButton(
              onPressed: () => setState(() {
                feedback = word;
                hints++;
              }),
              child: const Text('Kelimeyi göster'),
            ),
        ] else if (id == 7) ...[
          Center(child: title(word.replaceRange(pos, pos + 1, '_'), 28)),
          gap(),
          row([
            for (int i = 0; i < letters.length; i++)
              secondary(
                letters[(i + offset) % letters.length],
                done ? null : () => check((i + offset) % letters.length == 0),
              ),
          ]),
        ] else if (id == 8) ...[
          title(built.join(' '), 21),
          gap(),
          row([
            for (final w in pool)
              secondary(
                w,
                built.contains(w) || done
                    ? null
                    : () {
                        setState(() => built.add(w));
                        if (built.length == pool.length) {
                          check(accepts(number, built));
                        }
                      },
              ),
          ]),
          gap(),
          secondary(
            'Geri al',
            built.isEmpty || done
                ? null
                : () => setState(() {
                    built.removeLast();
                    feedback = '';
                  }),
          ),
        ] else ...[
          gap(),
          for (final i in options) ...[
            secondary(
              id == 9 ? pairs[i].$2 : categories[i],
              done ? null : () => check(i == (id == 9 ? number : item.$2)),
            ),
            gap(8),
          ],
        ],
        if (feedback.isNotEmpty) ...[
          gap(),
          Semantics(liveRegion: true, child: title(feedback, 19, purple)),
        ],
      ], color: tint(id)),
    ];
  }
}

class Rhythm extends StatefulWidget {
  const Rhythm({super.key});
  @override
  State<Rhythm> createState() => _RhythmState();
}

class _RhythmState extends State<Rhythm> {
  Timer? beat;
  int dot = 0;
  double speed = 60;
  void start() {
    beat?.cancel();
    beat = Timer.periodic(
      Duration(milliseconds: (60000 / speed).round()),
      (_) => setState(() => dot = (dot + 1) % 4),
    );
  }

  @override
  void dispose() {
    beat?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext c) => panel([
    title('İsteğe bağlı ritim', 18),
    Text('Dakikada ${speed.round()} vuruş'),
    Slider(
      value: speed,
      min: 30,
      max: 120,
      divisions: 18,
      onChanged: (v) => setState(() {
        speed = v;
        if (beat != null) start();
      }),
    ),
    row([
      for (int i = 0; i < 4; i++)
        Icon(dot == i ? Icons.circle : Icons.circle_outlined, color: purple),
    ]),
    gap(),
    secondary(
      beat == null ? 'Ritmi başlat / sürdür' : 'Duraklat',
      () => setState(() {
        if (beat == null) {
          start();
        } else {
          beat?.cancel();
          beat = null;
        }
      }),
    ),
  ]);
}
