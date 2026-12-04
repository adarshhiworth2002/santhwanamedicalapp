import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'screens/splash.dart';
import 'theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
    statusBarBrightness: Brightness.light,
  ));
  runApp(const SanthwanaApp());
}

class SanthwanaApp extends StatelessWidget {
  const SanthwanaApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Santhwana Hospital',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        home: const SplashScreen(),
        // On wide screens (web demo) show the app in a phone-width column.
        builder: (context, child) {
          final w = MediaQuery.of(context).size.width;
          if (w <= 520) return child!;
          return ColoredBox(
            color: const Color(0xFFDDE7E8),
            child: Center(
              child: ClipRect(
                child: SizedBox(
                  width: 410,
                  child: MediaQuery(
                    data: MediaQuery.of(context).copyWith(size: Size(410, MediaQuery.of(context).size.height)),
                    child: child!,
                  ),
                ),
              ),
            ),
          );
        },
      );
}
