import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const BarberlyBarberApp());
}

class BarberlyBarberApp extends StatelessWidget {
  const BarberlyBarberApp({super.key});

  @override
  Widget build(BuildContext context) {
    const brandBlack = Color(0xFF111111);
    const brandGold = Color(0xFFD6AE52);

    return MaterialApp(
      title: 'BARBERLY — إدارة المحل',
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
        cardTheme: CardThemeData(
          elevation: 0,
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: const BorderSide(color: Color(0xFFECE8DE)),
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
        child: BarberHomePage(),
      ),
    );
  }
}

class BarberHomePage extends StatelessWidget {
  const BarberHomePage({super.key});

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
              constraints: const BoxConstraints(maxWidth: 520),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Icon(Icons.content_cut, size: 60, color: Color(0xFFD6AE52)),
                  const SizedBox(height: 16),
                  Text(
                    'إدارة محل الحلاقة',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF111111),
                        ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'نظّم الطابور، تابع فريق العمل، واستقبل زبائنك عبر الدعوات الخاصة.',
                    textAlign: TextAlign.center,
                    style: TextStyle(height: 1.7, color: Colors.black54),
                  ),
                  const SizedBox(height: 24),
                  const _SetupStep(
                    number: '١',
                    title: 'إنشاء ملف المحل',
                    description: 'بيانات المحل وساعات العمل.',
                  ),
                  const _SetupStep(
                    number: '٢',
                    title: 'إضافة الحلاقين',
                    description: 'حدد عدد العاملين وأدخل أسماءهم.',
                  ),
                  const _SetupStep(
                    number: '٣',
                    title: 'دعوة الزبائن',
                    description: 'أنشئ رموز دعوة خاصة وآمنة.',
                  ),
                  const _SetupStep(
                    number: '٤',
                    title: 'إدارة الطابور',
                    description: 'استقبل الحجوزات ونظّم الأدوار.',
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'نسخة تأسيسية — العمليات الفعلية ستُربط بالخادم بعد إعداد Firebase وقواعد الأمان.',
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

class _SetupStep extends StatelessWidget {
  const _SetupStep({
    required this.number,
    required this.title,
    required this.description,
  });

  final String number;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: const Color(0xFF111111),
          foregroundColor: const Color(0xFFD6AE52),
          child: Text(number, style: const TextStyle(fontWeight: FontWeight.bold)),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(description),
      ),
    );
  }
}
