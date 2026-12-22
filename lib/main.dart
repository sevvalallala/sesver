import 'dart:async';
import 'dart:typed_data';
import 'dart:math' as math;
import 'services/media_native.dart'
    if (dart.library.js_interop) 'services/media_web.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:record/record.dart';
import 'package:image_picker/image_picker.dart';

import 'package:path_provider/path_provider.dart';
part 'models/content.dart';
part 'models/library.dart';
part 'services/recommendation.dart';
part 'services/audio.dart';
part 'repositories/local.dart';
part 'widgets/theme.dart';
part 'widgets/art.dart';
part 'features/access.dart';
part 'features/dashboard.dart';
part 'features/board.dart';
part 'features/practice.dart';

const appName = 'Talksy';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Hive.initFlutter();
    // Keep the original box key so existing profiles and recordings stay accessible.
    final box = await Hive.openBox('sesver');
    runApp(
      ChangeNotifierProvider(create: (_) => Store(box), child: const Talksy()),
    );
  } catch (_) {
    runApp(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(
          body: Center(
            child: TextButton(
              onPressed: main,
              child: const Text('Yerel depolama açılamadı. Yeniden dene'),
            ),
          ),
        ),
      ),
    );
  }
}

class Talksy extends StatelessWidget {
  const Talksy({super.key});
  @override
  Widget build(BuildContext context) {
    final d = context.watch<Store>().data;
    final reduced = d['motion'] == true;
    return MaterialApp(
      title: appName,
      debugShowCheckedModeBanner: false,
      scaffoldMessengerKey: messenger,
      locale: const Locale('tr'),
      supportedLocales: const [Locale('tr')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: design(d['contrast'] == true),
      themeAnimationDuration: reduced ? Duration.zero : kThemeAnimationDuration,
      builder: (c, child) {
        final m = MediaQuery.of(c);
        final width = kIsWeb ? math.min(560.0, m.size.width) : m.size.width;
        return ColoredBox(
          color: const Color(0xffedeaf6),
          child: Center(
            child: SizedBox(
              width: width,
              child: MediaQuery(
                data: m.copyWith(
                  size: Size(width, m.size.height),
                  disableAnimations: reduced || m.disableAnimations,
                  textScaler: TextScaler.linear(
                    m.textScaler.scale(16) / 16 * (d['scale'] ?? 1.0),
                  ),
                ),
                child: child!,
              ),
            ),
          ),
        );
      },
      home: const Root(),
    );
  }
}
