part of '../main.dart';

const purple = Color(0xff513b88),
    ink = Color(0xff242331),
    muted = Color(0xff565466),
    lav = Color(0xffc4b5fd),
    blue = Color(0xffbfdbfe),
    mint = Color(0xffa7f3d0),
    pink = Color(0xfffbcfe8),
    bg = Color(0xfffafafc);
const pastels = [lav, blue, mint, pink];
Color tint(int i) => Color.lerp(pastels[i % 4], Colors.white, .56)!;
ThemeData design(bool high) {
  final scheme =
      ColorScheme.fromSeed(
        seedColor: purple,
        contrastLevel: high ? 1 : 0,
      ).copyWith(
        primary: high ? const Color(0xff291152) : purple,
        surface: Colors.white,
        onSurface: high ? Colors.black : ink,
        onSurfaceVariant: high ? Colors.black : muted,
      );
  final base = ThemeData(
    visualDensity: VisualDensity.standard,
    materialTapTargetSize: MaterialTapTargetSize.padded,
    useMaterial3: true,
    colorScheme: scheme,
  );
  final style = ButtonStyle(
    minimumSize: const WidgetStatePropertyAll(Size(48, 50)),
    shape: WidgetStatePropertyAll(
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    textStyle: const WidgetStatePropertyAll(
      TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
    ),
  );
  return base.copyWith(
    scaffoldBackgroundColor: high ? Colors.white : bg,
    textTheme: base.textTheme.apply(
      bodyColor: scheme.onSurface,
      displayColor: scheme.onSurface,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: bg,
      scrolledUnderElevation: 0,
    ),
    filledButtonTheme: FilledButtonThemeData(style: style),
    outlinedButtonTheme: OutlinedButtonThemeData(style: style),
    textButtonTheme: TextButtonThemeData(style: style),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
    ),
  );
}

Widget title(String s, [double size = 22, Color? color]) => Semantics(
  header: true,
  child: Text(
    s,
    style: TextStyle(
      fontSize: size,
      fontWeight: FontWeight.w800,
      height: 1.24,
      color: color,
      letterSpacing: -.45,
    ),
  ),
);
Widget gap([double h = 14]) => SizedBox(height: h);
Widget row(Iterable<Widget> children) => Wrap(
  spacing: 8,
  runSpacing: 8,
  crossAxisAlignment: WrapCrossAlignment.center,
  children: children.toList(),
);
Widget panel(
  List<Widget> children, {
  Color color = Colors.white,
  double pad = 18,
}) => Container(
  width: double.infinity,
  margin: const EdgeInsets.only(bottom: 14),
  padding: EdgeInsets.all(pad),
  decoration: BoxDecoration(
    color: color,
    borderRadius: BorderRadius.circular(22),
    border: Border.all(color: purple.withValues(alpha: .09)),
  ),
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: children,
  ),
);
Widget page(List<Widget> children) => ListView(
  padding: const EdgeInsets.fromLTRB(20, 22, 20, 30),
  children: children,
);
Widget action(String text, VoidCallback? on, [IconData? icon]) => FilledButton(
  onPressed: on,
  child: Wrap(
    alignment: WrapAlignment.center,
    crossAxisAlignment: WrapCrossAlignment.center,
    spacing: 8,
    children: [
      if (icon != null) Icon(icon),
      Text(text, textAlign: TextAlign.center),
    ],
  ),
);
Widget secondary(String text, VoidCallback? on) => OutlinedButton(
  onPressed: on,
  child: Text(text, textAlign: TextAlign.center),
);
Widget tool(String s, IconData i, VoidCallback? on, {String? label}) => Tooltip(
  message: s,
  excludeFromSemantics: true,
  child: IconButton(
    onPressed: on,
    icon: Icon(i, semanticLabel: label ?? s),
    constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
  ),
);
Widget badge(IconData i, [int n = 0]) => Container(
  width: 52,
  height: 52,
  decoration: BoxDecoration(
    borderRadius: BorderRadius.circular(17),
    color: tint(n),
  ),
  child: Icon(i, color: purple, size: 28),
);
Future<bool> confirm(BuildContext c, String question) async =>
    await showDialog<bool>(
      context: c,
      builder: (c) => AlertDialog(
        title: Text(question),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Vazgeç'),
          ),
          action('Sil', () => Navigator.pop(c, true)),
        ],
      ),
    ) ??
    false;
void open(BuildContext c, Widget w) {
  final route = MediaQuery.disableAnimationsOf(c)
      ? PageRouteBuilder<void>(
          pageBuilder: (_, a, b) => w,
          transitionDuration: Duration.zero,
          reverseTransitionDuration: Duration.zero,
        )
      : MaterialPageRoute<void>(builder: (_) => w);
  Navigator.push<void>(c, route);
}
