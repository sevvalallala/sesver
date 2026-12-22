import 'dart:ui' show SemanticsAction;
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'package:talksy/main.dart';

void main() {
  late Directory dir;
  late Box box;
  setUp(() async {
    dir = await Directory.systemTemp.createTemp('talksy_test');
    Hive.init(dir.path);
    box = await Hive.openBox('memory', bytes: Uint8List(0));
  });
  Future<void> disk() async {
    box = await Hive.openBox('test');
  }

  tearDown(() async {
    await Hive.close();
    await dir.delete(recursive: true);
  });
  test('profile isolation and reopening', () async {
    await disk();
    final s = Store(box)
      ..welcome()
      ..login('guest')
      ..change('level', 2)
      ..toggle('favorites', 'Su istiyorum.');
    s.addCard('Deneme');
    s.login('other', name: 'Ada');
    expect(s.list('cards'), isEmpty);
    s.login('guest');
    await box.close();
    box = await Hive.openBox('test');
    final loaded = Store(box);
    expect(loaded.level, 2);
    expect(loaded.list('cards').single['name'], 'Deneme');
    expect(loaded.list('favorites'), ['Su istiyorum.']);
    await loaded.erase();
    expect(box.isEmpty, isTrue);
  });
  test('content and sentence scoring', () {
    expect(items.length, greaterThanOrEqualTo(40));
    expect(phrases.expand((a) => a).length, greaterThanOrEqualTo(40));
    for (int i = 0; i < sentences.length; i++) {
      for (final text in sentences[i]) {
        expect(accepts(i, text.split(' ')), isTrue);
      }
    }
    expect(accepts(0, ['içiyorum']), isFalse);
  });
  test('recommendations use goals and difficult answers', () {
    final now = DateTime(2026, 1, 5);
    final p = <String, dynamic>{
      'goals': [1],
      'level': 0,
    };
    expect(suggestions(p, now), [5, 7, 9]);
    p['history'] = [
      {
        'id': 10,
        'hints': 2,
        'errors': 0,
        'level': 0,
        'date': now.subtract(const Duration(days: 5)).millisecondsSinceEpoch,
      },
    ];
    expect(suggestions(p, now).first, 10);
    expect(suggestions(p, now).toSet().length, 3);
  });
  for (final size in [
    const Size(360, 800),
    const Size(390, 844),
    const Size(412, 915),
  ]) {
    testWidgets('navigation $size', (t) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = size;
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      final s = Store(box);
      await t.pumpWidget(
        ChangeNotifierProvider.value(value: s, child: const Talksy()),
      );
      await t.pump(const Duration(seconds: 2));
      await t.pumpAndSettle();
      expect(find.text('Talksy'), findsOneWidget);
      expect(find.text('Kendi hızında ilerle'), findsOneWidget);
      await t.tap(find.text('Atla'));
      await t.pumpAndSettle();
      await t.tap(find.text('Misafir Olarak Devam Et'));
      await t.pumpAndSettle();
      expect(find.text('Talksy'), findsOneWidget);
      expect(find.text('Bugünkü Çalışmam'), findsOneWidget);
      for (final i in [1, 2, 3, 4, 0]) {
        await t.tap(find.text(tabs[i]).last);
        await t.pumpAndSettle();
        expect(s.tab, i);
        expect(t.takeException(), isNull);
      }
      await t.tap(find.text('Başla').first);
      await t.pumpAndSettle();
      expect(find.text(readings.first), findsOneWidget);
      await t.tap(find.text('Çalışmayı bitir'));
      await t.pumpAndSettle();
      await t.ensureVisible(find.text('Tamamla'));
      await t.pumpAndSettle();
      await t.tap(find.text('Tamamla'));
      await t.pumpAndSettle();
      expect(s.history.length, 1);
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 5));
    });
  }
  testWidgets('wrong answer, retry and pause preserve practice', (t) async {
    final s = Store(box)
      ..welcome()
      ..login('guest');
    await t.pumpWidget(
      ChangeNotifierProvider.value(value: s, child: const Talksy()),
    );
    await t.pump(const Duration(seconds: 2));
    await t.pumpAndSettle();
    launch(t.element(find.byType(Home)), 7);
    await t.pumpAndSettle();
    Future<void> tap(String label) async {
      final f = find.text(label);
      await t.ensureVisible(f);
      await t.pumpAndSettle();
      await t.tap(f);
      await t.pumpAndSettle();
    }

    await tap('e');
    expect(find.text('Bir kez daha deneyebilirsin.'), findsOneWidget);
    await t.tap(find.byTooltip('Ara ver'));
    await t.pumpAndSettle();
    await tap('Devam et');
    await tap('a');
    expect(find.text('Evet, doğru!'), findsOneWidget);
    await tap('Çalışmayı bitir');
    await tap('Tamamla');
    expect(s.history.single['errors'], 1);
    expect(s.history.single['word'], 'Elma');
    await t.pumpWidget(const SizedBox());
  });
  testWidgets('scenario response changes next question and saves card', (
    t,
  ) async {
    final s = Store(box)
      ..welcome()
      ..login('guest');
    await t.pumpWidget(
      ChangeNotifierProvider.value(value: s, child: const Talksy()),
    );
    await t.pump(const Duration(seconds: 2));
    await t.pumpAndSettle();
    launch(t.element(find.byType(Home)), 12);
    await t.pumpAndSettle();
    await t.tap(find.byTooltip('Kartlarıma ekle').first);
    await t.pumpAndSettle();
    expect(s.list('cards').first['name'], 'Çay lütfen.');
    final coffee = find.text('Kahve alabilir miyim?');
    await t.ensureVisible(coffee);
    await t.pumpAndSettle();
    await t.tap(coffee);
    await t.pumpAndSettle();
    expect(find.text('Kahveniz sütlü mü olsun?'), findsOneWidget);
    await t.pumpWidget(const SizedBox());
  });
  testWidgets('practice screens load at large size', (t) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(360, 800);
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    final s = Store(box)
      ..welcome()
      ..login('guest')
      ..change('scale', 1.3);
    await t.pumpWidget(
      ChangeNotifierProvider.value(value: s, child: const Talksy()),
    );
    await t.pump(const Duration(seconds: 2));
    await t.pumpAndSettle();
    for (int i = 0; i < 19; i++) {
      launch(t.element(find.byType(Home)), i);
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
      await t.tap(find.byType(BackButton));
      await t.pumpAndSettle();
    }
    await t.pumpWidget(const SizedBox());
  });
  test('an unresolved item returns without blocking new material', () {
    Map entry(int item, int errors) => {
      'index': item,
      'errors': errors,
      'hints': 0,
    };
    final attempts = [entry(0, 1)];
    expect(nextItem(attempts, 4), 0);
    attempts.insert(0, entry(0, 1));
    expect(nextItem(attempts, 4), 1);
    attempts.insert(0, entry(1, 0));
    expect(nextItem(attempts, 4), 0);
    attempts.insert(0, entry(0, 0));
    expect(nextItem(attempts, 4), 2);
  });
  testWidgets(
    'direct communication, favorite and custom card survive tab changes',
    (t) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(390, 915);
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      final s = Store(box);
      await t.pumpWidget(
        ChangeNotifierProvider.value(value: s, child: const Talksy()),
      );
      await t.pump(const Duration(seconds: 2));
      await t.pumpAndSettle();
      Future<void> reveal(Finder what, {double step = 150}) async {
        final scroll = find
            .descendant(
              of: find.byType(ListView),
              matching: find.byType(Scrollable),
            )
            .first;
        await t.scrollUntilVisible(what, step, scrollable: scroll);
        await t.pumpAndSettle();
        expect(what, findsOneWidget);
      }

      await reveal(find.text('Benim Sesim'));
      await t.tap(find.text('Benim Sesim'));
      await t.pumpAndSettle();
      expect(s.tab, 2);
      final fav = find.byTooltip('Favorilere ekle').first;
      await reveal(fav);
      await t.pumpAndSettle();
      await t.tap(fav);
      await t.pumpAndSettle();
      expect(s.list('favorites').single, 'Su istiyorum.');
      final expand = find.text('Cümle kur ve kart ekle');
      await reveal(expand, step: -150);
      await t.pumpAndSettle();
      await t.tap(expand);
      await t.pumpAndSettle();
      await t.enterText(find.byType(TextField), 'Biraz dinlenmek istiyorum.');
      await reveal(find.text('Kart ekle'));
      await t.pumpAndSettle();
      await t.tap(find.text('Kart ekle'));
      await t.pumpAndSettle();
      expect(s.list('cards').single['name'], 'Biraz dinlenmek istiyorum.');
      s.showTab(4);
      await t.pumpAndSettle();
      s.showTab(2);
      await t.pumpAndSettle();
      await reveal(find.text('Kartlarım'));
      expect(find.text('Kartlarım'), findsOneWidget);
      await t.pumpWidget(const SizedBox());
    },
  );
  testWidgets('all scenes and object illustrations paint', (t) async {
    await t.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: Wrap(
              children: [
                for (var i = 0; i < scenes.length; i++)
                  SizedBox(width: 190, child: Scene(i)),
                for (var i = 0; i < items.length; i++) picture(i, 62),
              ],
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
    expect(find.byType(Scene), findsNWidgets(13));
  });
  testWidgets('icon-only controls expose names and actions to screen readers', (
    t,
  ) async {
    final s = Store(box)
      ..welcome()
      ..login('guest');
    await t.pumpWidget(
      ChangeNotifierProvider.value(value: s, child: const Talksy()),
    );
    await t.pump(const Duration(seconds: 2));
    await t.pumpAndSettle();
    expect(find.bySemanticsLabel('Profilim'), findsOneWidget);
    launch(t.element(find.byType(Home)), 0);
    await t.pumpAndSettle();
    for (final label in [
      'Ara ver',
      'Dinle',
      'Sesi durdur',
      'Yazıyı büyüt',
      'Yazıyı küçült',
    ]) {
      final node = t.getSemantics(find.bySemanticsLabel(label));
      expect(node.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
    }
    await t.pumpWidget(const SizedBox());
  });
}
