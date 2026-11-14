import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const BarberlyCustomerApp());
}

class BarberlyCustomerApp extends StatelessWidget {
  const BarberlyCustomerApp({super.key});

  @override
  Widget build(BuildContext context) {
    const brandBlack = Color(0xFF111111);
    const brandGold = Color(0xFFD6AE52);

    return MaterialApp(
      title: 'BARBERLY',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: brandGold,
          brightness: Brightness.light,
          surface: const Color(0xFFFAF9F6),
        ),
        scaffoldBackgroundColor: const Color(0xFFFAF9F6),
        appBarTheme: const AppBarTheme(
          backgroundColor: brandBlack,
          foregroundColor: Colors.white,
          centerTitle: true,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: brandBlack,
            foregroundColor: brandGold,
            minimumSize: const Size.fromHeight(52),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
      ),
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: const Directionality(
        textDirection: TextDirection.rtl,
        child: CustomerHomePage(),
      ),
    );
  }
}

class CustomerHomePage extends StatelessWidget {
  const CustomerHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'BARBERLY',
          style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 2),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Icon(Icons.content_cut, size: 64, color: Color(0xFFD6AE52)),
                  const SizedBox(height: 20),
                  Text(
                    'دورك القادم… دون انتظار طويل',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF111111),
                        ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'تابع دورك لدى محل الحلاقة الذي دعاك، واعرف عدد الأشخاص قبلك والوقت التقريبي لانتظارك.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          height: 1.7,
                          color: Colors.black54,
                        ),
                  ),
                  const SizedBox(height: 28),
                  ElevatedButton.icon(
                    onPressed: null,
                    icon: const Icon(Icons.qr_code_scanner),
                    label: const Text('مسح رمز دعوة المحل'),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'نسخة تأسيسية — سيتم تفعيل التسجيل والدعوات والطابور بعد إعداد خدمات الخادم.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, color: Colors.black45, height: 1.6),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
