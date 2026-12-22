part of '../main.dart';

class Board extends StatefulWidget {
  const Board({super.key});
  @override
  State<Board> createState() => _BoardState();
}

class _BoardState extends State<Board> {
  int group = 0;
  String last = '';
  final field = TextEditingController();
  @override
  void dispose() {
    field.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext c) {
    final s = c.watch<Store>();
    final fav = s.list('favorites');
    void say(String value) {
      if (value.trim().isEmpty) {
        notice('Önce bir cümle yaz veya kart seç.');
        return;
      }
      setState(() => last = value);
      speak(value, s.rate);
    }

    final cards = <Map>[
      for (int i = 0; i < 6; i++)
        for (final a in phrases[i])
          {'name': a.$1, 'icon': a.$2, 'id': a.$1, 'group': i},
      ...s.list('cards').cast<Map>(),
    ];
    final shown = cards.where(
      (m) => group == 6 ? fav.contains(m['id']) : (m['group'] ?? 7) == group,
    );
    return page([
      title('Benim Sesim', 30),
      gap(),
      panel([
        Semantics(
          liveRegion: true,
          child: title(last.isEmpty ? 'Bir kart seç, sesini duyur.' : last, 21),
        ),
        gap(8),
        row([
          action('Tekrar', last.isEmpty ? null : () => say(last), Icons.replay),
          secondary('Durdur', stopVoice),
        ]),
      ], color: tint(2)),
      ExpansionTile(
        tilePadding: EdgeInsets.zero,
        leading: const Icon(Icons.edit_outlined),
        title: const Text('Cümle kur ve kart ekle'),
        children: [
          TextField(
            controller: field,
            maxLines: 3,
            minLines: 1,
            maxLength: 240,
            decoration: const InputDecoration(labelText: 'Cümlem'),
          ),
          row([
            for (final a in const [
              ('Ben', Icons.person),
              ('su', Icons.water_drop),
              ('çay', Icons.coffee),
              ('elma', Icons.apple),
              ('yemek', Icons.restaurant),
              ('yardım', Icons.handshake),
              ('istiyorum.', Icons.thumb_up),
              ('istemiyorum.', Icons.thumb_down),
            ])
              ActionChip(
                avatar: Icon(a.$2),
                label: Text(a.$1),
                onPressed: () {
                  if (field.text.length + a.$1.length < 240) {
                    field.text = '${field.text} ${a.$1}'.trim();
                  }
                },
              ),
          ]),
          gap(),
          row([
            action('Seslendir', () => say(field.text.trim())),
            secondary('Kart ekle', () {
              final v = field.text.trim();
              if (v.isEmpty) {
                notice('Bir cümle yaz.');
                return;
              }
              s.addCard(v);
              setState(() => group = 7);
              field.clear();
            }),
            tool('Temizle', Icons.clear, field.clear),
          ]),
          gap(),
          rateControl(s),
        ],
      ),
      gap(),
      Row(
        children: [
          Expanded(
            child: DropdownButtonFormField<int>(
              key: ValueKey(group),
              value: group,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Kart grubu'),
              items: [
                for (int i = 0; i < 8; i++)
                  DropdownMenuItem(
                    value: i,
                    child: Text(
                      boardGroups[i],
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
              onChanged: (v) => setState(() => group = v!),
            ),
          ),
          tool(
            'Favoriler',
            Icons.favorite_outline,
            () => setState(() => group = 6),
          ),
        ],
      ),
      gap(),
      if (shown.isEmpty)
        panel([
          Text(
            group == 6
                ? 'Sık kullandığın kartları kalbe dokunarak buraya ekle.'
                : 'Cümle kurarak veya Kendi Dünyam bölümünden kart ekle.',
          ),
        ]),
      LayoutBuilder(
        builder: (c, b) => Wrap(
          spacing: 12,
          children: [
            for (final m in shown)
              SizedBox(
                width: MediaQuery.textScalerOf(c).scale(16) > 20
                    ? b.maxWidth
                    : (b.maxWidth - 12) / 2,
                child: Semantics(
                  button: true,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(22),
                    onTap: () => say(m['name']),
                    child: panel(
                      [
                        Column(
                          children: [
                            if (m['photo'] != null)
                              photo(s, m)
                            else if (m['icon'] == Icons.apple)
                              picture(0, 54)
                            else
                              Icon(
                                m['icon'] ?? Icons.chat_bubble_outline,
                                size: 54,
                                color: purple,
                              ),
                            gap(),
                            Text(
                              m['name'],
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        row([
                          tool(
                            fav.contains(m['id'])
                                ? 'Favorilerden çıkar'
                                : 'Favorilere ekle',
                            fav.contains(m['id'])
                                ? Icons.favorite
                                : Icons.favorite_outline,
                            () => s.toggle('favorites', m['id']),
                            label:
                                "${m['name']} ${fav.contains(m['id']) ? 'Favorilerden çıkar' : 'Favorilere ekle'}",
                          ),
                          if (m['group'] == null)
                            tool(
                              'Kartı sil',
                              Icons.delete_outline,
                              () => removeCard(c, m),
                              label: "${m['name']} kartını sil",
                            ),
                        ]),
                      ],
                      color: tint(m['group'] ?? 3),
                      pad: 12,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    ]);
  }
}

Widget photo(Store s, Map m) => s.box.get(m['photo']) is! Uint8List
    ? const Text('Fotoğraf bulunamadı.')
    : ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Image.memory(
          s.box.get(m['photo']),
          height: 150,
          fit: BoxFit.cover,
          errorBuilder: (_, e, t) => const Text('Fotoğraf açılamadı.'),
        ),
      );
Future<void> removeCard(BuildContext c, Map m) async {
  final s = read(c);
  if (await confirm(c, 'Kart silinsin mi?')) {
    s.list('cards').remove(m);
    s.list('favorites').remove(m['id']);
    s.save();
    if (m['photo'] != null) await s.box.delete(m['photo']);
  }
}

class World extends StatelessWidget {
  const World({super.key});
  @override
  Widget build(BuildContext c) {
    final s = c.watch<Store>();
    final cards = s.list('cards').where((a) => a['photo'] != null);
    return Scaffold(
      appBar: AppBar(title: const Text('Kendi Dünyam')),
      body: page([
        action(
          'Fotoğraf ekle',
          () => open(c, const EditCard()),
          Icons.add_a_photo_outlined,
        ),
        gap(),
        if (cards.isEmpty)
          panel([
            const Scene(10),
            gap(),
            const Text(
              'Tanıdığın bir kişiyi veya eşyayı fotoğrafıyla ekle. Kartın Benim Sesim içinde de görünür.',
            ),
          ])
        else ...[
          secondary(
            'Tanıma çalışmasına başla',
            () => open(c, const Practice(18)),
          ),
          gap(),
        ],
        for (final m in cards)
          panel([
            photo(s, m),
            gap(),
            title(m['name']),
            Text(m['category']),
            row([
              secondary('Düzenle', () => open(c, EditCard(old: m))),
              tool('Kartı sil', Icons.delete_outline, () => removeCard(c, m)),
            ]),
          ]),
      ]),
    );
  }
}

class EditCard extends StatefulWidget {
  final Map? old;
  const EditCard({super.key, this.old});
  @override
  State<EditCard> createState() => _EditCardState();
}

class _EditCardState extends State<EditCard> {
  late String name = widget.old?['name'] ?? '',
      category = widget.old?['category'] ?? 'Kişiler';
  Uint8List? image;
  bool busy = false;
  @override
  Widget build(BuildContext c) {
    final s = read(c);
    final old = widget.old;
    return Scaffold(
      appBar: AppBar(title: const Text('Fotoğraf kartı')),
      body: page([
        if (image != null)
          Image.memory(
            image!,
            height: 200,
            errorBuilder: (_, e, t) =>
                const Text('Fotoğraf açılamadı. Başka bir görsel seç.'),
          )
        else if (old != null)
          photo(s, old),
        secondary('Fotoğraf seç', () async {
          try {
            final x = await ImagePicker().pickImage(
              source: ImageSource.gallery,
              maxWidth: 1024,
              maxHeight: 1024,
              imageQuality: 82,
            );
            if (x == null) return;
            final bytes = await x.readAsBytes();
            if (mounted) setState(() => image = bytes);
          } catch (_) {
            notice('Fotoğraf açılamadı. Erişim iznini kontrol et.');
          }
        }),
        gap(),
        TextFormField(
          initialValue: name,
          maxLength: 80,
          decoration: const InputDecoration(labelText: 'Ad veya açıklama'),
          onChanged: (v) => name = v,
        ),
        row([
          for (final g in ['Kişiler', 'Eşyalar', 'Yerler', 'Diğer'])
            ChoiceChip(
              label: Text(g),
              selected: g == category,
              onSelected: (_) => setState(() => category = g),
            ),
        ]),
        gap(),
        action(
          'Kaydet',
          busy
              ? null
              : () async {
                  if (name.trim().isEmpty || image == null && old == null) {
                    notice('Bir fotoğraf seç ve adını yaz.');
                    return;
                  }
                  setState(() => busy = true);
                  try {
                    final key = old?['photo'] ?? 'f${uid()}';
                    if (image != null) await s.box.put(key, image);
                    s.addCard(
                      name.trim(),
                      photo: key,
                      category: category,
                      old: old,
                    );
                    if (c.mounted) Navigator.pop(c);
                  } catch (_) {
                    if (mounted) setState(() => busy = false);
                    notice('Kart kaydedilemedi.');
                  }
                },
        ),
      ]),
    );
  }
}
