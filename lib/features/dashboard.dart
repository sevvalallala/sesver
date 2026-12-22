part of '../main.dart';

const tabs = ['Ana Sayfa', 'Egzersizler', 'Benim Sesim', 'İlerlemem', 'Profil'];
const symbols = [
  Icons.home_outlined,
  Icons.grid_view_rounded,
  Icons.graphic_eq,
  Icons.bar_chart_rounded,
  Icons.person_outline,
];

class Shell extends StatelessWidget {
  const Shell({super.key});
  @override
  Widget build(BuildContext c) {
    final s = c.watch<Store>();
    void go(int i) => s.showTab(i);

    return Scaffold(
      body: SafeArea(
        child: IndexedStack(
          index: s.tab,
          children: const [Home(), Catalog(), Board(), Progress(), Profile()],
        ),
      ),
      bottomNavigationBar: Material(
        color: Colors.white,
        child: SafeArea(
          top: false,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              for (int i = 0; i < 5; i++)
                Expanded(
                  child: Semantics(
                    selected: i == s.tab,
                    button: true,
                    label: tabs[i],
                    onTap: () => go(i),
                    excludeSemantics: true,
                    child: InkWell(
                      onTap: () => go(i),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 7),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: i == 2 ? 52 : 46,
                              height: i == 2 ? 46 : 34,
                              decoration: BoxDecoration(
                                color: i == 2
                                    ? purple
                                    : i == s.tab
                                    ? tint(0)
                                    : null,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Icon(
                                symbols[i],
                                color: i == 2
                                    ? Colors.white
                                    : i == s.tab
                                    ? purple
                                    : muted,
                                size: i == 2 ? 30 : 24,
                              ),
                            ),
                            gap(4),
                            Text(
                              tabs[i],
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: s.tab == i
                                    ? FontWeight.w900
                                    : FontWeight.w500,
                                color: s.tab == i ? purple : muted,
                              ),
                            ),
                          ],
                        ),
                      ),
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

DateTime dateOf(Map a) => DateTime.fromMillisecondsSinceEpoch(a['date']);
String stamp(Map a) {
  final d = dateOf(a);
  String two(int n) => n.toString().padLeft(2, '0');
  return '${d.day}.${d.month}.${d.year}  ${two(d.hour)}:${two(d.minute)}';
}

String duration(int seconds) =>
    seconds < 60 ? '$seconds sn' : '${seconds ~/ 60} dk ${seconds % 60} sn';
int total(Iterable entries) =>
    entries.fold<int>(0, (a, b) => a + (b['time'] as int));
int today(Store s) => total(
  s.history.where((a) => DateUtils.isSameDay(dateOf(a), DateTime.now())),
);
void launch(BuildContext c, int i) =>
    open(c, i == 18 ? const World() : Practice(i));
Widget exercise(BuildContext c, int i, {bool compact = false}) {
  final a = activities[i];
  final s = read(c);
  return panel([
    Row(
      children: [
        badge(a.$3, i),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              title(a.$1, 18),
              gap(4),
              Text(
                compact
                    ? '${levels[s.level]}  ·  ${i < 5 || i >= 12 ? 3 : 1} dk'
                    : a.$2,
              ),
            ],
          ),
        ),
        if (compact)
          tool(
            'Başla',
            Icons.arrow_forward_rounded,
            () => launch(c, i),
            label: '${a.$1} çalışmasına başla',
          ),
      ],
    ),
    if (!compact) ...[
      gap(),
      row([
        Text('${levels[s.level]}  ·  ${i < 5 || i >= 12 ? 3 : 1} dk'),
        action('Başla', () => launch(c, i), Icons.play_arrow_rounded),
      ]),
    ],
  ]);
}

class Catalog extends StatelessWidget {
  const Catalog({super.key});
  @override
  Widget build(BuildContext c) {
    final s = c.watch<Store>();
    return page([
      title('Egzersizler', 30),
      gap(),
      row([
        for (int i = 0; i < 3; i++)
          ChoiceChip(
            label: Text(levels[i]),
            selected: i == s.level,
            onSelected: (_) => s.change('level', i),
          ),
      ]),
      gap(),
      for (int g = 0; g < 4; g++) ...[
        ExpansionTile(
          initiallyExpanded: g == 0,
          key: PageStorageKey(g),
          tilePadding: EdgeInsets.zero,
          title: title(groups[g], 20),
          children: [
            for (int i = [0, 5, 12, 18][g]; i < [5, 12, 18, 19][g]; i++)
              exercise(c, i),
          ],
        ),
        gap(8),
      ],
    ]);
  }
}

class Home extends StatelessWidget {
  const Home({super.key});
  @override
  Widget build(BuildContext c) {
    final s = c.watch<Store>();
    final ids = suggestions(s.data, DateTime.now());
    final first = ids.first;
    final t = today(s);
    return page([
      Row(
        children: [
          const Logo(40),
          const SizedBox(width: 8),
          title('SesVer', 23, purple),
          const Spacer(),
          IconButton.filledTonal(
            tooltip: 'Profil',
            onPressed: () {
              s.showTab(4);
            },
            icon: Icon(
              avatars[s.data['avatar'] ?? 0],
              semanticLabel: 'Profilim',
            ),
            style: IconButton.styleFrom(minimumSize: const Size.square(48)),
          ),
        ],
      ),
      gap(24),
      title('Merhaba, ${s.name}!', 29),
      gap(6),
      Text(
        s.data['family'] == true
            ? 'Bugün sırayla okuyup birbirinizi dinleyebilirsiniz.'
            : [
                'Her sesin kendi zamanı var.',
                'Bugün de kendi hızında ilerle.',
                'Küçük bir adım için güzel bir gün.',
              ][DateTime.now().day % 3],
      ),
      gap(22),
      panel(
        [
          row([
            const Icon(Icons.wb_sunny_outlined, color: mint),
            title('Bugünkü Çalışmam', 20, Colors.white),
          ]),
          gap(20),
          Row(
            children: [
              Expanded(child: title(activities[first].$1, 25, Colors.white)),
              const SizedBox(width: 8),
              SizedBox(
                width: 92,
                child: Scene(
                  first == 0 || first == 4
                      ? 10
                      : first == 2
                      ? 0
                      : 12,
                ),
              ),
            ],
          ),
          gap(),
          Text(
            '${duration(t)}  /  ${s.minutes} dk günlük hedef',
            style: const TextStyle(color: Colors.white),
          ),
          gap(10),
          LinearProgressIndicator(
            value: (t / (s.minutes * 60)).clamp(0, 1),
            backgroundColor: Colors.white24,
            color: mint,
            minHeight: 9,
            borderRadius: BorderRadius.circular(8),
          ),
          gap(18),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: purple,
            ),
            onPressed: () => launch(c, first),
            icon: const Icon(Icons.play_arrow_rounded),
            label: const Text('Başla'),
          ),
        ],
        color: purple,
        pad: 22,
      ),
      Material(
        clipBehavior: Clip.antiAlias,
        color: tint(2),
        borderRadius: BorderRadius.circular(22),
        child: ListTile(
          minVerticalPadding: 16,
          leading: const Icon(Icons.graphic_eq, size: 34, color: purple),
          title: title('Benim Sesim', 19),
          subtitle: const Text('İletişim kartlarını aç'),
          trailing: const Icon(Icons.arrow_forward),
          onTap: () {
            s.showTab(2);
          },
        ),
      ),
      gap(24),
      title('Sana özel öneriler'),
      gap(),
      for (final i in ids.skip(1)) exercise(c, i, compact: true),
      week(s),
      title('Son çalışmalar'),
      gap(),
      ...history(s.history.take(3)),
    ]);
  }
}

List<Widget> history(Iterable entries) => entries.isEmpty
    ? [
        panel([
          const Icon(Icons.spa_outlined, size: 42, color: purple),
          gap(),
          const Text(
            'İlk çalışmanı tamamladığında burada göreceksin.',
            textAlign: TextAlign.center,
          ),
        ], color: tint(0)),
      ]
    : [
        for (final a in entries)
          panel([
            title(activities[a['id']].$1, 18),
            Text('${stamp(a)} · ${duration(a['time'])}'),
            if (a['word'] != null) Text('Kelime · ${a['word']}'),
            if (a['comfort'] != null) Text('Rahatlık · ${a['comfort']}/5'),
            if (a['hints'] > 0) Text('İpucu · ${a['hints']}'),
          ]),
      ];
Widget week(Store s) {
  final now = DateTime.now();
  final days = List.generate(
    7,
    (i) => DateTime(now.year, now.month, now.day - 6 + i),
  );
  final counts = days
      .map(
        (d) => s.history.where((a) => DateUtils.isSameDay(dateOf(a), d)).length,
      )
      .toList();
  return panel([
    title('Son 7 gün', 20),
    const Text('Tamamlanan çalışmalar'),
    gap(),
    Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (int i = 0; i < 7; i++)
          Expanded(
            child: Semantics(
              label: '${days[i].day}.${days[i].month}, ${counts[i]} çalışma',
              excludeSemantics: true,
              child: Column(
                children: [
                  Text('${counts[i]}'),
                  gap(5),
                  Container(
                    width: 20,
                    height:
                        6 +
                        72 * counts[i] / math.max(1, counts.reduce(math.max)),
                    decoration: BoxDecoration(
                      color: i == 6 ? purple : lav,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  gap(5),
                  Text(
                    ['Pt', 'Sa', 'Ça', 'Pe', 'Cu', 'Ct', 'Pz'][days[i].weekday -
                        1],
                  ),
                ],
              ),
            ),
          ),
      ],
    ),
  ]);
}

class Progress extends StatefulWidget {
  const Progress({super.key});
  @override
  State<Progress> createState() => _ProgressState();
}

class _ProgressState extends State<Progress> {
  AudioPlayer? player;
  @override
  void dispose() {
    player?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext c) {
    final s = c.watch<Store>();
    final h = s.history;
    final words = h.map((a) => a['word']).whereType<String>().toSet();
    final clips = s.list('clips');
    if (s.tab != 3 && player != null) {
      player?.dispose();
      player = null;
    }
    return page([
      title('İlerlemem', 30),
      gap(),
      panel([
        title('${h.length} çalışma', 26),
        Text('Toplam süre · ${duration(total(h))}'),
        if (h.any((a) => a['comfort'] != null)) ...[
          gap(10),
          title('Son rahatlık seçimlerin', 17),
          gap(6),
          row([
            for (final a in h.where((a) => a['comfort'] != null).take(5))
              Chip(
                label: Text('${a['comfort']}/5'),
                avatar: const Icon(Icons.favorite_border),
              ),
          ]),
        ],
        Text(
          '${words.length} farklı kelime  ·  ${h.fold<int>(0, (n, a) => n + (a['hints'] as int))} ipucu',
        ),
        if (words.isNotEmpty) Text(words.join(', ')),
      ], color: tint(1)),
      week(s),
      title('Ses kayıtlarım'),
      gap(),
      if (clips.isEmpty)
        panel([
          const Text('Sakladığın ses kayıtlarını burada dinleyebilirsin.'),
        ]),
      for (final a in clips)
        panel([
          title(activities[a['id']].$1, 18),
          Text(stamp(a)),
          row([
            tool(
              'Dinle',
              Icons.play_arrow,
              () => play(player ??= AudioPlayer(), s.box.get(a['key'])),
              label: '${activities[a['id']].$1}, ${stamp(a)} kaydını dinle',
            ),
            tool('Durdur', Icons.stop, () => player?.stop()),
            tool('Kaydı sil', Icons.delete_outline, () async {
              if (await confirm(c, 'Ses kaydı silinsin mi?')) {
                await player?.stop();
                clips.remove(a);
                s.save();
                await s.box.delete(a['key']);
              }
            }),
          ]),
        ]),
      title('Çalışma geçmişi'),
      gap(),
      ...history(h),
    ]);
  }
}
