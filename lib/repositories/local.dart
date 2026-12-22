part of '../main.dart';

final messenger = GlobalKey<ScaffoldMessengerState>();
void notice(String message) {
  messenger.currentState
    ?..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

String uid() => DateTime.now().microsecondsSinceEpoch.toString();

class Store extends ChangeNotifier {
  final Box box;
  Store(this.box) {
    active = box.get('active');
    seen = box.get('seen', defaultValue: false);
    if (active != null) {
      data = box.get('p$active') ?? {};
    }
  }
  late bool seen;
  String? active;
  Map data = {};
  int tab = 0;
  void showTab(int index) {
    stopVoice();
    tab = index;
    notifyListeners();
  }

  bool setup = false;
  Iterable<String> get users => box.keys
      .whereType<String>()
      .where((k) => k.startsWith('p'))
      .map((k) => k.substring(1));
  List list(String key) => data[key] ??= [];
  List get history => list('history');
  int get level => data['level'] ?? 0;
  double get rate => data['rate'] ?? 0.5;
  int get minutes => data['minutes'] ?? 5;
  String get name => data['name'] ?? 'Misafir';
  void welcome() {
    seen = true;
    write('seen', true);
    notifyListeners();
  }

  Future<void> write(String key, dynamic value) async {
    try {
      await box.put(key, value);
    } catch (_) {
      notice('Kaydedilemedi. Cihazdaki boş alanı kontrol et.');
    }
  }

  void login(String id, {String? name, int page = 0}) {
    active = id;
    tab = page;
    setup = name != null;
    data = box.get('p$id') ?? <String, dynamic>{'name': name ?? 'Misafir'};
    save();
    write('active', id);
  }

  void logout() {
    stopVoice();
    active = null;
    data = {};
    setup = false;
    box.delete('active');
    notifyListeners();
  }

  void save() {
    if (active != null) {
      write('p$active', Map.of(data));
    }
    notifyListeners();
  }

  void change(String key, dynamic value) {
    data[key] = value;
    save();
  }

  void toggle(String key, dynamic value) {
    if (!list(key).remove(value)) {
      list(key).add(value);
    }
    save();
  }

  void addCard(
    String name, {
    String? photo,
    String category = 'İfadeler',
    Map? old,
  }) {
    if (old != null) {
      list('cards').remove(old);
    }
    list('cards').insert(0, {
      'name': name,
      'photo': photo,
      'category': category,
      'id': old?['id'] ?? uid(),
    });
    save();
  }

  Future<void> erase() async {
    await box.clear();
    await box.compact();
    seen = false;
    logout();
  }
}

Store read(BuildContext c) => c.read<Store>();
