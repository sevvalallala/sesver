part of '../main.dart';

class Root extends StatefulWidget {
  const Root({super.key});
  @override
  State<Root> createState() => _RootState();
}

class _RootState extends State<Root> {
  int intro = -1;
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 1450), () {
      if (mounted) setState(() => intro = 0);
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<Store>();
    if (intro < 0) {
      return Scaffold(
        body: Center(
          child: TweenAnimationBuilder<double>(
            duration: Duration(
              milliseconds: MediaQuery.disableAnimationsOf(context) ? 0 : 650,
            ),
            tween: Tween(begin: 0, end: 1),
            builder: (_, v, w) => Opacity(opacity: v, child: w),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Logo(104),
                gap(),
                title('SesVer', 42, purple),
                gap(),
                const Text('Her sesin kendi zamanı var.'),
              ],
            ),
          ),
        ),
      );
    }
    if (!s.seen) {
      return Scaffold(
        body: SafeArea(
          child: page([
            Row(
              children: [
                const Logo(),
                const SizedBox(width: 8),
                Expanded(child: title('SesVer', 22, purple)),
                TextButton(onPressed: s.welcome, child: const Text('Atla')),
              ],
            ),
            gap(44),
            Scene(10 + intro),
            gap(32),
            row([
              for (int i = 0; i < 3; i++)
                Container(
                  height: 8,
                  width: i == intro ? 32 : 8,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    color: i == intro ? purple : lav,
                  ),
                ),
            ]),
            gap(22),
            title(
              [
                'Kendi hızında ilerle',
                'Her gün küçük bir adım',
                'Kendini özgürce ifade et',
              ][intro],
              32,
            ),
            gap(),
            Text(
              [
                'Kısa metinler oku, kendi sesini dinle. İstediğin zaman ara verebilir, kaldığın yerden devam edebilirsin.',
                'Hedeflerini seç. Sana önerilen kelime ve konuşma egzersizleriyle gününe birkaç dakika ayır.',
                'Benim Sesim kartlarıyla ihtiyaçlarını göster veya seslendir. Kendi cümlelerini de ekleyebilirsin.',
              ][intro],
              style: const TextStyle(fontSize: 18, height: 1.5),
            ),
            gap(36),
            action(
              intro == 2 ? 'Başlayalım' : 'İleri',
              intro == 2 ? s.welcome : () => setState(() => intro++),
              Icons.arrow_forward,
            ),
            TextButton(
              onPressed: () {
                s.welcome();
                s.login('guest', page: 2);
              },
              child: const Text('Benim Sesim'),
            ),
          ]),
        ),
      );
    }
    if (s.active == null) return const Access();
    if (s.setup) {
      return Scaffold(
        body: SafeArea(
          child: page([
            title('Seni tanıyalım', 30),
            gap(),
            ...preferences(s),
            action('Başlayalım', () {
              s.setup = false;
              s.save();
            }),
          ]),
        ),
      );
    }
    return Shell(key: ValueKey(s.active));
  }
}

class Access extends StatefulWidget {
  const Access({super.key});
  @override
  State<Access> createState() => _AccessState();
}

class _AccessState extends State<Access> {
  bool create = false;
  final name = TextEditingController();
  @override
  void dispose() {
    name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext c) {
    final s = c.watch<Store>();
    final ids = s.users.where((i) => i != 'guest');
    return Scaffold(
      body: SafeArea(
        child: page([
          gap(22),
          const Center(child: Logo(84)),
          gap(),
          Center(child: title('SesVer', 36, purple)),
          const Center(child: Text('Her sesin kendi zamanı var.')),
          gap(32),
          panel([
            row([
              for (final b in [false, true])
                ChoiceChip(
                  label: Text(b ? 'Kayıt Ol' : 'Giriş Yap'),
                  selected: b == create,
                  onSelected: (_) => setState(() => create = b),
                ),
            ]),
            gap(),
            const Text(
              'Yerel demo profilleri yalnızca bu cihazda tutulur. Şifre gerekmez. Takma ad kullanabilirsin.',
            ),
            gap(),
            if (create) ...[
              TextField(
                controller: name,
                maxLength: 28,
                decoration: const InputDecoration(labelText: 'Görünen ad'),
              ),
              action('Kayıt Ol', () {
                final n = name.text.trim();
                if (n.isEmpty ||
                    ids.any((k) => s.box.get('p$k')['name'] == n)) {
                  notice('Boş olmayan, farklı bir ad seç.');
                  return;
                }
                s.login(uid(), name: n);
              }),
            ] else if (ids.isEmpty)
              secondary(
                'İlk profilini oluştur',
                () => setState(() => create = true),
              )
            else
              for (final id in ids)
                ListTile(
                  leading: const Icon(Icons.person_outline),
                  title: Text(s.box.get('p$id')['name']),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => s.login(id),
                ),
          ]),
          secondary('Misafir Olarak Devam Et', () => s.login('guest')),
          gap(),
          action(
            'Benim Sesim',
            () => s.login('guest', page: 2),
            Icons.graphic_eq,
          ),
        ]),
      ),
    );
  }
}

const avatarNames = ['Kişi', 'Yaprak', 'Yelken', 'Ay', 'Pati', 'Çiçek'];
const avatars = [
  Icons.person_outline,
  Icons.spa_outlined,
  Icons.sailing,
  Icons.nightlight,
  Icons.pets,
  Icons.local_florist,
];
Widget rateControl(Store s) => Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    Text(
      'Ses hızı  ·  ${(s.rate * 2).toStringAsFixed(1).replaceFirst('.', ',')}×',
    ),
    Slider(
      value: s.rate,
      min: .25,
      max: .75,
      divisions: 10,
      onChanged: (v) => s.change('rate', v),
    ),
  ],
);
List<Widget> preferences(Store s) {
  final d = s.data;
  Widget choice(String label, String key, List values, List<String> names) =>
      panel([
        title(label, 18),
        gap(8),
        row([
          for (int i = 0; i < values.length; i++)
            ChoiceChip(
              selected: (d[key] ?? values.first) == values[i],
              label: Text(names[i]),
              onSelected: (_) => s.change(key, values[i]),
            ),
        ]),
      ]);
  Widget toggle(String name, String key) => SwitchListTile(
    contentPadding: EdgeInsets.zero,
    title: Text(name),
    value: d[key] == true,
    onChanged: (v) => s.change(key, v),
  );
  return [
    panel([
      title('Profil simgesi', 18),
      row([
        for (int i = 0; i < avatars.length; i++)
          IconButton(
            isSelected: (d['avatar'] ?? 0) == i,
            tooltip: avatarNames[i],
            style: IconButton.styleFrom(
              backgroundColor: (d['avatar'] ?? 0) == i ? lav : null,
              minimumSize: const Size.square(48),
            ),
            onPressed: () => s.change('avatar', i),
            icon: Icon(avatars[i], semanticLabel: avatarNames[i]),
          ),
      ]),
    ]),
    panel([
      title('Hangi konularda desteğe ihtiyaç duyuyorsunuz?', 20),
      gap(),
      for (int i = 0; i < goals.length; i++)
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(goals[i]),
          value: s.list('goals').contains(i),
          onChanged: (_) => s.toggle('goals', i),
        ),
    ]),
    choice(
      'Nasıl kullanacaksın?',
      'family',
      [false, true],
      ['Tek başıma', 'Ailemle birlikte'],
    ),
    choice(
      'Günlük çalışma süresi',
      'minutes',
      [5, 10, 15, 20],
      ['5 dk', '10 dk', '15 dk', '20 dk'],
    ),
    choice('Zorluk', 'level', [0, 1, 2], levels),
    choice(
      'Yazı boyutu',
      'scale',
      [1.0, 1.15, 1.3],
      ['Normal', 'Büyük', 'Çok büyük'],
    ),
    panel([
      toggle('Sesli yönergeler', 'audio'),
      rateControl(s),
      toggle('Yüksek karşıtlık', 'contrast'),
      toggle('Hareketi azalt', 'motion'),
      toggle('Günlük hedefe ulaşınca uygulamada bildir', 'notify'),
    ]),
  ];
}

class Profile extends StatelessWidget {
  const Profile({super.key});
  @override
  Widget build(BuildContext c) {
    final s = c.watch<Store>();
    return page([
      title('Profil', 30),
      gap(),
      panel([
        TextFormField(
          initialValue: s.name,
          maxLength: 28,
          decoration: const InputDecoration(labelText: 'Görünen ad'),
          autovalidateMode: AutovalidateMode.onUserInteraction,
          validator: (v) => v!.trim().isEmpty
              ? 'Ad boş olamaz'
              : s.users.any(
                  (id) =>
                      id != s.active && s.box.get('p$id')['name'] == v.trim(),
                )
              ? 'Bu ad kullanımda.'
              : null,
          onChanged: (v) {
            if (v.trim().isNotEmpty &&
                !s.users.any(
                  (id) =>
                      id != s.active && s.box.get('p$id')['name'] == v.trim(),
                )) {
              s.change('name', v.trim());
            }
          },
        ),
        secondary('Profil değiştir', s.logout),
        if (s.list('clips').isNotEmpty)
          TextButton(
            onPressed: () => s.showTab(3),
            child: const Text('Ses kayıtlarımı yönet'),
          ),
      ]),
      ...preferences(s),
      panel([
        title('SesVer hakkında', 19),
        gap(),
        const Text(
          'Sürüm 1.0.0\nKonuşma pratiği ve günlük iletişim desteği sunar. Tanı veya tedavi amacı taşımaz.',
        ),
        gap(),
        title('Gizlilik', 19),
        gap(),
        const Text(
          'Yerel demo profilleri şifresizdir. Bu cihazı kullananlar tüm profillere ulaşabilir. Uygulama kayıt ve fotoğrafları paylaşmaz. Seslendirme için cihazda yerel Türkçe ses gerekir.',
        ),
        gap(),
        secondary('Tüm yerel verileri sil', () async {
          if (await confirm(
            c,
            'Tüm profiller, fotoğraflar, kayıtlar ve geçmiş silinsin mi?',
          )) {
            await s.erase();
          }
        }),
      ]),
    ]);
  }
}
