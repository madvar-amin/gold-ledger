import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'screens/home_screen.dart';

void main() {
  runApp(const GoldLedgerApp());
}

class GoldLedgerApp extends StatelessWidget {
  const GoldLedgerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'حساب‌داری من',
      debugShowCheckedModeBanner: false,
      locale: const Locale('fa', 'IR'),
      supportedLocales: const [Locale('fa', 'IR'), Locale('en', 'US')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFFC9A227), // طلایی
        useMaterial3: true,
        // برای ظاهر بهتر فارسی، فونت Vazirmatn را در پوشه assets/fonts قرار دهید
        // و در پایین pubspec.yaml به بخش fonts اضافه کنید (توضیح در README.md).
        appBarTheme: const AppBarTheme(centerTitle: true),
      ),
      builder: (context, child) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: const HomeScreen(),
    );
  }
}
