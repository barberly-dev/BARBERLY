import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';

const _ink = Color(0xFF171717);
const _gold = Color(0xFFD7B36A);
const _cream = Color(0xFFF7F5F0);
const _muted = Color(0xFF77736B);
const _line = Color(0xFFE8E3D9);

/// Reservation states that still occupy a place in the shop queue.
const activeReservationStatuses = <String>['waiting', 'called', 'serving'];

/// Normalizes Algerian local and international phone number input to E.164.
String normalizeAlgerianPhone(String input) {
  var value = input.trim().replaceAll(RegExp(r'[\s().-]'), '');
  if (value.startsWith('00')) value = '+${value.substring(2)}';
  if (value.startsWith('+')) return value;
  if (value.startsWith('213')) return '+$value';
  if (value.startsWith('0')) value = value.substring(1);
  return '+213$value';
}

class BarberlyFirebase {
  static String? error;
  static Future<bool> initialize({required String appId}) async {
    const apiKey = String.fromEnvironment('FIREBASE_API_KEY');
    const senderId = String.fromEnvironment('FIREBASE_MESSAGING_SENDER_ID');
    const projectId = String.fromEnvironment('FIREBASE_PROJECT_ID',
        defaultValue: 'barberly-1f089');
    if (apiKey.isEmpty || senderId.isEmpty || appId.isEmpty) {
      error = 'Firebase settings are not configured for this Android app.';
      return false;
    }
    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp(
            options: FirebaseOptions(
          apiKey: apiKey,
          appId: appId,
          messagingSenderId: senderId,
          projectId: projectId,
        ));
      }
      error = null;
      return true;
    } catch (e) {
      error = e.toString();
      return false;
    }
  }
}

ThemeData _theme() {
  final scheme = ColorScheme.fromSeed(
      seedColor: _gold,
      brightness: Brightness.light,
      primary: _ink,
      secondary: _gold,
      surface: Colors.white);
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: _cream,
    appBarTheme: const AppBarTheme(
      backgroundColor: _cream,
      foregroundColor: _ink,
      elevation: 0,
      centerTitle: false,
      titleTextStyle:
          TextStyle(color: _ink, fontSize: 19, fontWeight: FontWeight.w800),
    ),
    textTheme: const TextTheme(
      headlineSmall:
          TextStyle(color: _ink, fontWeight: FontWeight.w800, height: 1.25),
      titleLarge: TextStyle(color: _ink, fontWeight: FontWeight.w800),
      titleMedium: TextStyle(color: _ink, fontWeight: FontWeight.w700),
      bodyMedium: TextStyle(color: _muted, height: 1.45),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      hintStyle: const TextStyle(color: Color(0xFFAAA59B)),
      border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: _line)),
      enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: _line)),
      focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: _gold, width: 1.6)),
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: _line)),
    ),
    filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
      backgroundColor: _ink,
      foregroundColor: _gold,
      disabledBackgroundColor: const Color(0xFFE3E0D9),
      disabledForegroundColor: _muted,
      minimumSize: const Size.fromHeight(52),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      textStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
    )),
    outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
      foregroundColor: _ink,
      side: const BorderSide(color: _line),
      minimumSize: const Size.fromHeight(48),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
    )),
    snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
  );
}

class BarberlyCustomerApp extends StatelessWidget {
  const BarberlyCustomerApp(
      {super.key, required this.firebaseReady, required this.scanInvitation});
  final bool firebaseReady;
  final Future<String?> Function(BuildContext) scanInvitation;
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'BARBERLY',
        debugShowCheckedModeBanner: false,
        theme: _theme(),
        locale: const Locale('ar'),
        supportedLocales: const [Locale('ar')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: firebaseReady
              ? _AuthGate(
                  role: 'customer',
                  childBuilder: (user) => _CustomerDashboard(
                      user: user, scanInvitation: scanInvitation))
              : const _FirebaseSetupPage(appType: 'customer'),
        ),
      );
}

class BarberlyBarberApp extends StatelessWidget {
  const BarberlyBarberApp({super.key, required this.firebaseReady});
  final bool firebaseReady;
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'BARBERLY للحلاق',
        debugShowCheckedModeBanner: false,
        theme: _theme(),
        locale: const Locale('ar'),
        supportedLocales: const [Locale('ar')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: firebaseReady
              ? _AuthGate(
                  role: 'barber',
                  childBuilder: (user) => _BarberDashboard(user: user))
              : const _FirebaseSetupPage(appType: 'barber'),
        ),
      );
}

class _FirebaseSetupPage extends StatelessWidget {
  const _FirebaseSetupPage({required this.appType});
  final String appType;
  @override
  Widget build(BuildContext context) {
    final name = appType == 'customer' ? 'تطبيق الزبون' : 'تطبيق الحلاق';
    return Scaffold(
      body: SafeArea(
          child: Center(
              child: SingleChildScrollView(
        padding: const EdgeInsets.all(25),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Column(children: [
            const _BrandMark(),
            const SizedBox(height: 28),
            Text('إعداد الاتصال الآمن',
                style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 10),
            Text(
                '$name يحتاج إلى إعداد Firebase الخاص به قبل تسجيل الحسابات ومزامنة الأدوار.',
                textAlign: TextAlign.center),
            const SizedBox(height: 22),
            const _InfoCard(
                icon: Icons.cloud_done_outlined,
                title: 'مشروع Firebase',
                body: 'barberly-1f089'),
            const SizedBox(height: 12),
            const _InfoCard(
                icon: Icons.admin_panel_settings_outlined,
                title: 'الخطوة المطلوبة',
                body:
                    'أضف إعدادات تطبيق Android من Firebase Console إلى متغيرات المستودع ثم أعد البناء.'),
            if (BarberlyFirebase.error != null) ...[
              const SizedBox(height: 12),
              Text(BarberlyFirebase.error!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.red, fontSize: 12)),
            ],
            const SizedBox(height: 24),
            const Text(
                'لا نعرض بيانات تجريبية أو أزراراً وهمية. ستصبح الحسابات والطوابير متاحة بعد اكتمال الربط.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: _muted, height: 1.6)),
          ]),
        ),
      ))),
    );
  }
}

class _BrandMark extends StatelessWidget {
  const _BrandMark();
  @override
  Widget build(BuildContext context) => Column(children: [
        Container(
          width: 76,
          height: 76,
          decoration: BoxDecoration(
              color: _ink,
              borderRadius: BorderRadius.circular(24),
              boxShadow: const [
                BoxShadow(
                    color: Color(0x1F000000),
                    blurRadius: 24,
                    offset: Offset(0, 10))
              ]),
          child: const Icon(Icons.content_cut_rounded, size: 34, color: _gold),
        ),
        const SizedBox(height: 14),
        const Text('BARBERLY',
            style: TextStyle(
                color: _ink,
                fontSize: 25,
                fontWeight: FontWeight.w900,
                letterSpacing: 3)),
        const SizedBox(height: 3),
        const Text('SMART QUEUE. PERFECT CUT.',
            style: TextStyle(color: _muted, fontSize: 9, letterSpacing: 1.4)),
      ]);
}

class _InfoCard extends StatelessWidget {
  const _InfoCard(
      {required this.icon, required this.title, required this.body});
  final IconData icon;
  final String title;
  final String body;
  @override
  Widget build(BuildContext context) => Card(
          child: Padding(
        padding: const EdgeInsets.all(17),
        child: Row(children: [
          Icon(icon, color: _gold, size: 27),
          const SizedBox(width: 14),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(title,
                    style: const TextStyle(
                        color: _ink, fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                Text(body, style: const TextStyle(fontSize: 13)),
              ])),
        ]),
      ));
}

class _AuthGate extends StatelessWidget {
  const _AuthGate({required this.role, required this.childBuilder});
  final String role;
  final Widget Function(User) childBuilder;
  @override
  Widget build(BuildContext context) => StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting)
            return const _LoadingPage();
          final user = snapshot.data;
          return user == null
              ? _PhoneAuthPage(role: role)
              : _ProfileGate(user: user, role: role, child: childBuilder(user));
        },
      );
}

class _ProfileGate extends StatelessWidget {
  const _ProfileGate(
      {required this.user, required this.role, required this.child});
  final User user;
  final String role;
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('profiles')
            .doc(user.uid)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError)
            return _InfoPage(
                title: 'تعذر تحميل الحساب',
                message: _friendlyError(snapshot.error!));
          if (!snapshot.hasData) return const _LoadingPage();
          if (!snapshot.data!.exists)
            return _ProfileCompletionPage(user: user, role: role);
          final profileRole = snapshot.data!.data()?['role'];
          if (profileRole != role) return _RoleMismatchPage();
          return child;
        },
      );
}

class _ProfileCompletionPage extends StatefulWidget {
  const _ProfileCompletionPage({required this.user, required this.role});
  final User user;
  final String role;

  @override
  State<_ProfileCompletionPage> createState() => _ProfileCompletionPageState();
}

class _ProfileCompletionPageState extends State<_ProfileCompletionPage> {
  final _name = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    if (name.length < 2) {
      setState(() => _error = 'أدخل اسمك الكامل لإكمال إنشاء الحساب.');
      return;
    }
    final phone = widget.user.phoneNumber;
    if (phone == null || phone.isEmpty) {
      setState(() => _error =
          'تعذر قراءة رقم الهاتف الموثق. سجّل الخروج وحاول التحقق مجدداً.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await FirebaseFirestore.instance
          .collection('profiles')
          .doc(widget.user.uid)
          .set({
        'uid': widget.user.uid,
        'displayName': name,
        'phoneNumber': phone,
        'role': widget.role,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      if (mounted)
        setState(() {
          _busy = false;
          _error = _friendlyError(e);
        });
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
            child: Center(
                child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 430),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const _BrandMark(),
                  const SizedBox(height: 30),
                  Text('أكمل إنشاء حسابك',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineSmall),
                  const SizedBox(height: 8),
                  const Text(
                      'تم التحقق من رقم هاتفك. أدخل اسمك مرة واحدة للمتابعة.',
                      textAlign: TextAlign.center),
                  const SizedBox(height: 24),
                  TextField(
                      controller: _name,
                      textInputAction: TextInputAction.done,
                      decoration: const InputDecoration(
                          labelText: 'الاسم الكامل',
                          prefixIcon: Icon(Icons.person_outline))),
                  const SizedBox(height: 16),
                  FilledButton(
                      onPressed: _busy ? null : _save,
                      child: _busy
                          ? const _ButtonLoader()
                          : const Text('حفظ ومتابعة')),
                  if (_error != null)
                    Padding(
                        padding: const EdgeInsets.only(top: 14),
                        child: Text(_error!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Colors.red))),
                  const SizedBox(height: 18),
                  TextButton(
                      onPressed:
                          _busy ? null : () => FirebaseAuth.instance.signOut(),
                      child: const Text('تسجيل الخروج')),
                ],
              )),
        ))),
      );
}

class _RoleMismatchPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
            child: Center(
                child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const _BrandMark(),
            const SizedBox(height: 24),
            const Text('نوع الحساب غير متوافق مع هذا التطبيق',
                textAlign: TextAlign.center,
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
            const SizedBox(height: 10),
            const Text('استخدم تطبيق الحلاق أو تطبيق الزبون المطابق لحسابك.',
                textAlign: TextAlign.center),
            const SizedBox(height: 20),
            FilledButton(
                onPressed: () => FirebaseAuth.instance.signOut(),
                child: const Text('تسجيل الخروج')),
          ]),
        ))),
      );
}

class _InfoPage extends StatelessWidget {
  const _InfoPage({required this.title, required this.message});
  final String title;
  final String message;
  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
            child: Center(
                child: Padding(
          padding: const EdgeInsets.all(24),
          child:
              _InfoCard(icon: Icons.error_outline, title: title, body: message),
        ))),
      );
}

class _PhoneAuthPage extends StatefulWidget {
  const _PhoneAuthPage({required this.role});
  final String role;
  @override
  State<_PhoneAuthPage> createState() => _PhoneAuthPageState();
}

class _PhoneAuthPageState extends State<_PhoneAuthPage> {
  final _phone = TextEditingController();
  final _name = TextEditingController();
  final _code = TextEditingController();
  String? _verificationId;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _phone.dispose();
    _name.dispose();
    _code.dispose();
    super.dispose();
  }

  String _normalizedPhone() => normalizeAlgerianPhone(_phone.text);

  Future<void> _sendCode() async {
    if (_phone.text.trim().replaceAll(RegExp(r'[^0-9]'), '').length < 8) {
      setState(() => _error = 'أدخل رقم هاتف صحيحاً.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await FirebaseAuth.instance.verifyPhoneNumber(
        phoneNumber: _normalizedPhone(),
        timeout: const Duration(seconds: 60),
        verificationCompleted: (credential) => _completeSignIn(credential),
        verificationFailed: (exception) {
          if (mounted)
            setState(() {
              _busy = false;
              _error = _authError(exception);
            });
        },
        codeSent: (verificationId, resendToken) {
          if (mounted)
            setState(() {
              _verificationId = verificationId;
              _busy = false;
            });
        },
        codeAutoRetrievalTimeout: (verificationId) =>
            _verificationId = verificationId,
      );
    } catch (e) {
      if (mounted)
        setState(() {
          _busy = false;
          _error = _friendlyError(e);
        });
    }
  }

  Future<void> _verifyCode() async {
    final id = _verificationId;
    if (id == null || _code.text.trim().length < 4) {
      setState(() => _error = 'أدخل رمز التحقق الذي وصلك برسالة SMS.');
      return;
    }
    await _completeSignIn(PhoneAuthProvider.credential(
        verificationId: id, smsCode: _code.text.trim()));
  }

  Future<void> _completeSignIn(PhoneAuthCredential credential) async {
    if (!mounted) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final result =
          await FirebaseAuth.instance.signInWithCredential(credential);
      final user = result.user!;
      final ref =
          FirebaseFirestore.instance.collection('profiles').doc(user.uid);
      final profile = await ref.get();
      if (profile.exists) {
        if (profile.data()?['role'] != widget.role) {
          await FirebaseAuth.instance.signOut();
          throw Exception(
              'هذا الرقم مرتبط بنوع حساب مختلف. استخدم التطبيق الصحيح.');
        }
        if (_name.text.trim().length >= 2) {
          await ref.update({
            'displayName': _name.text.trim(),
            'updatedAt': FieldValue.serverTimestamp()
          });
        }
      } else if (_name.text.trim().length >= 2) {
        await _createProfile(user);
      }
      // New users who did not enter a name are routed by _ProfileGate to profile completion.
      if (mounted) setState(() => _busy = false);
    } catch (e) {
      if (mounted)
        setState(() {
          _busy = false;
          _error = _friendlyError(e);
        });
    }
  }

  Future<void> _createProfile(User user) async {
    await FirebaseFirestore.instance.collection('profiles').doc(user.uid).set({
      'uid': user.uid,
      'displayName': _name.text.trim(),
      'phoneNumber': user.phoneNumber ?? _normalizedPhone(),
      'role': widget.role,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
    if (mounted) setState(() => _busy = false);
  }

  String _authError(FirebaseAuthException exception) {
    switch (exception.code) {
      case 'invalid-phone-number':
        return 'رقم الهاتف غير صحيح.';
      case 'too-many-requests':
        return 'تم طلب رموز كثيرة. حاول لاحقاً.';
      case 'quota-exceeded':
        return 'تم بلوغ حد رسائل التحقق في Firebase.';
      case 'network-request-failed':
        return 'تحقق من اتصال الإنترنت.';
      default:
        return exception.message ?? 'تعذر إرسال رمز التحقق.';
    }
  }

  @override
  Widget build(BuildContext context) {
    final customer = widget.role == 'customer';
    return Scaffold(
        body: SafeArea(
            child: Center(
                child: SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 430),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const _BrandMark(),
              const SizedBox(height: 36),
              Text(customer ? 'أهلاً بك في BARBERLY' : 'مساحة إدارة الحلاق',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 8),
              const Text('سجّل الدخول برقم هاتفك لتأمين حسابك ومتابعة بياناتك.',
                  textAlign: TextAlign.center),
              const SizedBox(height: 26),
              TextField(
                  controller: _name,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                      labelText: 'الاسم الكامل (للحساب الجديد، اختياري للدخول)',
                      prefixIcon: Icon(Icons.person_outline))),
              const SizedBox(height: 13),
              TextField(
                  controller: _phone,
                  keyboardType: TextInputType.phone,
                  textDirection: TextDirection.ltr,
                  decoration: const InputDecoration(
                      labelText: 'رقم الهاتف',
                      hintText: '05XXXXXXXX',
                      prefixIcon: Icon(Icons.phone_outlined))),
              if (_verificationId != null) ...[
                const SizedBox(height: 13),
                TextField(
                    controller: _code,
                    keyboardType: TextInputType.number,
                    textDirection: TextDirection.ltr,
                    decoration: const InputDecoration(
                        labelText: 'رمز التحقق SMS',
                        prefixIcon: Icon(Icons.sms_outlined))),
              ],
              const SizedBox(height: 18),
              FilledButton(
                onPressed: _busy
                    ? null
                    : (_verificationId == null ? _sendCode : _verifyCode),
                child: _busy
                    ? const _ButtonLoader()
                    : Text(_verificationId == null
                        ? 'إرسال رمز التحقق'
                        : 'تأكيد الرمز والدخول'),
              ),
              if (_verificationId != null)
                TextButton(
                    onPressed: _busy ? null : _sendCode,
                    child: const Text('إعادة إرسال الرمز')),
              if (_error != null) ...[
                const SizedBox(height: 14),
                Text(_error!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.red)),
              ],
              const SizedBox(height: 24),
              const Text(
                  'باستخدامك BARBERLY، أنت توافق على استخدام رقم الهاتف للتحقق من الحساب.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 11, color: _muted, height: 1.6)),
            ],
          )),
    ))));
  }
}

class _CustomerDashboard extends StatelessWidget {
  const _CustomerDashboard({required this.user, required this.scanInvitation});
  final User user;
  final Future<String?> Function(BuildContext) scanInvitation;
  @override
  Widget build(BuildContext context) =>
      StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('profiles')
            .doc(user.uid)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError)
            return _InfoPage(
                title: 'تعذر تحميل حسابك',
                message: _friendlyError(snapshot.error!));
          if (!snapshot.hasData) return const _LoadingPage();
          final profile = snapshot.data!.data() ?? {};
          final shopId = profile['shopId'] as String?;
          if (shopId == null || shopId.isEmpty) {
            return _CustomerJoinPage(
                user: user,
                onScan: () async {
                  final token = await scanInvitation(context);
                  if (token == null || token.isEmpty) return;
                  try {
                    await _call('joinShop', {'token': token});
                  } catch (e) {
                    if (context.mounted)
                      _showMessage(context, _friendlyError(e));
                  }
                });
          }
          return _CustomerShopPage(
              user: user,
              shopId: shopId,
              shopName: profile['shopName'] as String? ?? 'محل الحلاقة');
        },
      );
}

class _CustomerJoinPage extends StatelessWidget {
  const _CustomerJoinPage({required this.user, required this.onScan});
  final User user;
  final VoidCallback onScan;
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('BARBERLY'), actions: [
          IconButton(
              tooltip: 'تسجيل الخروج',
              onPressed: () => FirebaseAuth.instance.signOut(),
              icon: const Icon(Icons.logout_rounded))
        ]),
        body: SafeArea(
            child: Padding(
          padding: const EdgeInsets.all(22),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            const SizedBox(height: 28),
            const _BrandMark(),
            const SizedBox(height: 30),
            Text('ابدأ رحلتك دون طوابير',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 10),
            const Text(
                'لا يعرض BARBERLY المحلات للعامة. انضم فقط عبر رمز دعوة خاص تحصل عليه من حلاقك.',
                textAlign: TextAlign.center),
            const Spacer(),
            Card(
                child: Padding(
              padding: const EdgeInsets.all(22),
              child: Column(children: [
                const Icon(Icons.qr_code_2_rounded, size: 58, color: _gold),
                const SizedBox(height: 12),
                const Text('لديك دعوة من الحلاق؟',
                    style: TextStyle(
                        color: _ink,
                        fontWeight: FontWeight.w800,
                        fontSize: 17)),
                const SizedBox(height: 8),
                const Text(
                    'امسح رمز الدعوة الذي يصدره محل الحلاقة لربط حسابك به.',
                    textAlign: TextAlign.center),
                const SizedBox(height: 18),
                FilledButton.icon(
                    onPressed: onScan,
                    icon: const Icon(Icons.qr_code_scanner_rounded),
                    label: const Text('مسح رمز دعوة المحل')),
              ]),
            )),
            const Spacer(),
            Text(
                'مسجّل باسم ' +
                    (user.displayName ?? user.phoneNumber ?? 'زبون BARBERLY'),
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 11, color: _muted)),
          ]),
        )),
      );
}

class _CustomerShopPage extends StatefulWidget {
  const _CustomerShopPage(
      {required this.user, required this.shopId, required this.shopName});
  final User user;
  final String shopId;
  final String shopName;
  @override
  State<_CustomerShopPage> createState() => _CustomerShopPageState();
}

class _CustomerShopPageState extends State<_CustomerShopPage> {
  bool _busy = false;
  Future<void> _reserve() async {
    setState(() => _busy = true);
    try {
      final result =
          await _call('createReservation', {'shopId': widget.shopId});
      if (mounted)
        _showMessage(
            context,
            'تم حجز دورك رقم ' +
                result['queueNumber'].toString() +
                '. الانتظار المتوقع ' +
                result['estimatedWaitMinutes'].toString() +
                ' دقيقة.');
    } catch (e) {
      if (mounted) _showMessage(context, _friendlyError(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _cancel(String id) async {
    setState(() => _busy = true);
    try {
      await _call('transitionReservation', {
        'shopId': widget.shopId,
        'reservationId': id,
        'status': 'cancelled'
      });
    } catch (e) {
      if (mounted) _showMessage(context, _friendlyError(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final shopRef =
        FirebaseFirestore.instance.collection('shops').doc(widget.shopId);
    final activeRef = FirebaseFirestore.instance
        .collection('activeReservations')
        .doc(widget.user.uid);
    return Scaffold(
      appBar: AppBar(title: const Text('دوري'), actions: [
        IconButton(
            onPressed: () => FirebaseAuth.instance.signOut(),
            icon: const Icon(Icons.logout_rounded))
      ]),
      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: shopRef.snapshots(),
        builder: (context, shopSnapshot) {
          if (shopSnapshot.hasError)
            return Center(
                child: _InfoCard(
                    icon: Icons.cloud_off_outlined,
                    title: 'تعذر الاتصال بالمحل',
                    body: _friendlyError(shopSnapshot.error!)));
          if (!shopSnapshot.hasData) return const _LoadingPage();
          final shop = shopSnapshot.data?.data() ?? {};
          if (shop.isEmpty)
            return const Center(
                child: _InfoCard(
                    icon: Icons.store_outlined,
                    title: 'المحل غير متاح',
                    body: 'تعذر العثور على بيانات هذا المحل.'));
          final name = shop['name'] as String? ?? widget.shopName;
          final open = shop['status'] == 'open';
          return ListView(padding: const EdgeInsets.all(20), children: [
            _WelcomeCard(
                title: name,
                subtitle: open
                    ? 'المحل يستقبل الحجوزات'
                    : 'المحل لا يستقبل الحجوزات حالياً',
                status: open ? 'مفتوح' : 'مغلق',
                isOpen: open),
            const SizedBox(height: 16),
            StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
              stream: activeRef.snapshots(),
              builder: (context, activeSnapshot) {
                if (activeSnapshot.hasError)
                  return _InfoCard(
                      icon: Icons.cloud_off_outlined,
                      title: 'تعذر تحميل دورك',
                      body: _friendlyError(activeSnapshot.error!));
                if (!activeSnapshot.hasData)
                  return const Padding(
                      padding: EdgeInsets.all(20),
                      child: Center(child: CircularProgressIndicator()));
                final active = activeSnapshot.data?.data();
                if (active == null) {
                  return Card(
                      child: Padding(
                    padding: const EdgeInsets.all(22),
                    child: Column(children: [
                      const Icon(Icons.confirmation_number_outlined,
                          color: _gold, size: 52),
                      const SizedBox(height: 12),
                      const Text('لا يوجد لديك دور نشط',
                          style: TextStyle(
                              color: _ink,
                              fontWeight: FontWeight.w800,
                              fontSize: 18)),
                      const SizedBox(height: 8),
                      const Text(
                          'احجز دورك الآن، وسيظهر رقمك وحالة طلبك هنا مباشرة.',
                          textAlign: TextAlign.center),
                      const SizedBox(height: 18),
                      FilledButton(
                          onPressed: (_busy || !open) ? null : _reserve,
                          child: _busy
                              ? const _ButtonLoader()
                              : const Text('احجز دوري الآن')),
                    ]),
                  ));
                }
                final reservationId = active['reservationId'] as String?;
                if (reservationId == null) return const SizedBox.shrink();
                return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                  stream: shopRef
                      .collection('reservations')
                      .doc(reservationId)
                      .snapshots(),
                  builder: (context, reservationSnapshot) {
                    if (reservationSnapshot.hasError)
                      return _InfoCard(
                          icon: Icons.cloud_off_outlined,
                          title: 'تعذر تحديث دورك',
                          body: _friendlyError(reservationSnapshot.error!));
                    if (!reservationSnapshot.hasData)
                      return const Padding(
                          padding: EdgeInsets.all(20),
                          child: Center(child: CircularProgressIndicator()));
                    final reservation = reservationSnapshot.data?.data();
                    if (reservation == null)
                      return const _InfoCard(
                          icon: Icons.hourglass_empty,
                          title: 'الحجز غير متاح',
                          body: 'لا يمكن العثور على تفاصيل الدور الحالي.');
                    final status =
                        reservation['status'] as String? ?? 'waiting';
                    return Card(
                        child: Padding(
                      padding: const EdgeInsets.all(22),
                      child: Column(children: [
                        const Text('رقم دورك',
                            style: TextStyle(
                                color: _muted, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 5),
                        Text(reservation['queueNumber'].toString(),
                            style: const TextStyle(
                                color: _ink,
                                fontSize: 54,
                                fontWeight: FontWeight.w900)),
                        const SizedBox(height: 8),
                        _StatusPill(status: status),
                        const SizedBox(height: 18),
                        Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              _Metric(
                                  value: reservation['estimatedWaitMinutes']
                                      .toString(),
                                  label: 'دقيقة انتظار تقريباً'),
                              _Metric(
                                  value: _statusLabel(status),
                                  label: 'حالة الدور'),
                            ]),
                        const SizedBox(height: 18),
                        const Text(
                            'تتحدث حالة الدور تلقائياً عند تقدم الطابور.',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 12)),
                        if (status == 'waiting' || status == 'called') ...[
                          const SizedBox(height: 15),
                          OutlinedButton(
                              onPressed:
                                  _busy ? null : () => _cancel(reservationId),
                              child: const Text('إلغاء الحجز')),
                        ],
                      ]),
                    ));
                  },
                );
              },
            ),
          ]);
        },
      ),
    );
  }
}

class _BarberDashboard extends StatelessWidget {
  const _BarberDashboard({required this.user});
  final User user;
  @override
  Widget build(BuildContext context) =>
      StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('profiles')
            .doc(user.uid)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError)
            return _InfoPage(
                title: 'تعذر تحميل حساب الحلاق',
                message: _friendlyError(snapshot.error!));
          if (!snapshot.hasData) return const _LoadingPage();
          final profile = snapshot.data!.data() ?? {};
          final shopId = profile['shopId'] as String?;
          return (shopId == null || shopId.isEmpty)
              ? _CreateShopPage(user: user)
              : _BarberShopHome(user: user, shopId: shopId);
        },
      );
}

class _CreateShopPage extends StatefulWidget {
  const _CreateShopPage({required this.user});
  final User user;
  @override
  State<_CreateShopPage> createState() => _CreateShopPageState();
}

class _CreateShopPageState extends State<_CreateShopPage> {
  final _name = TextEditingController();
  final _city = TextEditingController(text: 'وهران');
  final _phone = TextEditingController();
  bool _busy = false;
  String? _error;
  @override
  void dispose() {
    _name.dispose();
    _city.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    if (_name.text.trim().length < 2) {
      setState(() => _error = 'أدخل اسم المحل.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await _call('createShop', {
        'name': _name.text.trim(),
        'city': _city.text.trim(),
        'phone': _phone.text.trim()
      });
    } catch (e) {
      if (mounted)
        setState(() {
          _error = _friendlyError(e);
          _busy = false;
        });
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('إعداد المحل'), actions: [
          IconButton(
              onPressed: () => FirebaseAuth.instance.signOut(),
              icon: const Icon(Icons.logout_rounded))
        ]),
        body: ListView(padding: const EdgeInsets.all(22), children: [
          const _BrandMark(),
          const SizedBox(height: 28),
          Text('أنشئ مساحة عملك',
              style: Theme.of(context).textTheme.headlineSmall,
              textAlign: TextAlign.center),
          const SizedBox(height: 8),
          const Text(
              'أدخل معلومات المحل الأساسية. ستتمكن بعد ذلك من إصدار دعوات زبائنك وإدارة الطابور.',
              textAlign: TextAlign.center),
          const SizedBox(height: 24),
          TextField(
              controller: _name,
              decoration: const InputDecoration(
                  labelText: 'اسم محل الحلاقة',
                  prefixIcon: Icon(Icons.storefront_outlined))),
          const SizedBox(height: 12),
          TextField(
              controller: _city,
              decoration: const InputDecoration(
                  labelText: 'المدينة',
                  prefixIcon: Icon(Icons.location_city_outlined))),
          const SizedBox(height: 12),
          TextField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                  labelText: 'هاتف المحل (اختياري)',
                  prefixIcon: Icon(Icons.phone_outlined))),
          if (_error != null)
            Padding(
                padding: const EdgeInsets.only(top: 12),
                child:
                    Text(_error!, style: const TextStyle(color: Colors.red))),
          const SizedBox(height: 20),
          FilledButton(
              onPressed: _busy ? null : _create,
              child: _busy
                  ? const _ButtonLoader()
                  : const Text('إنشاء المحل والمتابعة')),
        ]),
      );
}

class _BarberShopHome extends StatefulWidget {
  const _BarberShopHome({required this.user, required this.shopId});
  final User user;
  final String shopId;
  @override
  State<_BarberShopHome> createState() => _BarberShopHomeState();
}

class _BarberShopHomeState extends State<_BarberShopHome> {
  int _tab = 0;
  @override
  Widget build(BuildContext context) {
    final ref =
        FirebaseFirestore.instance.collection('shops').doc(widget.shopId);
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: ref.snapshots(),
      builder: (context, snapshot) {
        final shop = snapshot.data?.data() ?? {};
        final shopName = shop['name'] as String? ?? 'محلي';
        return Scaffold(
          appBar: AppBar(
            title:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('BARBERLY',
                  style: TextStyle(fontSize: 16, letterSpacing: 1.4)),
              Text(shopName,
                  style: const TextStyle(
                      fontSize: 11,
                      color: _muted,
                      fontWeight: FontWeight.w500)),
            ]),
            actions: [
              IconButton(
                  tooltip: 'تسجيل الخروج',
                  onPressed: () => FirebaseAuth.instance.signOut(),
                  icon: const Icon(Icons.logout_rounded))
            ],
          ),
          body: IndexedStack(index: _tab, children: [
            _QueueTab(shopId: widget.shopId, shop: shop),
            _InvitationsTab(shopId: widget.shopId, shopName: shopName),
            _ShopSettingsTab(shopId: widget.shopId, shop: shop),
          ]),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _tab,
            onDestinationSelected: (value) => setState(() => _tab = value),
            destinations: const [
              NavigationDestination(
                  icon: Icon(Icons.format_list_numbered_rounded),
                  label: 'الطابور'),
              NavigationDestination(
                  icon: Icon(Icons.qr_code_2_rounded), label: 'دعوات QR'),
              NavigationDestination(
                  icon: Icon(Icons.tune_rounded), label: 'المحل'),
            ],
          ),
        );
      },
    );
  }
}

class _QueueTab extends StatelessWidget {
  const _QueueTab({required this.shopId, required this.shop});
  final String shopId;
  final Map<String, dynamic> shop;
  Future<void> _change(BuildContext context, String id, String status) async {
    try {
      await _call('transitionReservation',
          {'shopId': shopId, 'reservationId': id, 'status': status});
    } catch (e) {
      if (context.mounted) _showMessage(context, _friendlyError(e));
    }
  }

  Future<void> _walkIn(BuildContext context) async {
    final name = TextEditingController();
    final phone = TextEditingController();
    final confirmed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
              title: const Text('إضافة زبون حاضر'),
              content: Column(mainAxisSize: MainAxisSize.min, children: [
                TextField(
                    controller: name,
                    decoration: const InputDecoration(labelText: 'اسم الزبون')),
                const SizedBox(height: 10),
                TextField(
                    controller: phone,
                    keyboardType: TextInputType.phone,
                    decoration:
                        const InputDecoration(labelText: 'الهاتف (اختياري)')),
              ]),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(ctx, false),
                    child: const Text('إلغاء')),
                FilledButton(
                    onPressed: () => Navigator.pop(ctx, true),
                    child: const Text('إضافة للطابور')),
              ],
            ));
    if (confirmed == true && name.text.trim().isNotEmpty) {
      try {
        await _call('createWalkInReservation', {
          'shopId': shopId,
          'customerName': name.text.trim(),
          'customerPhone': phone.text.trim()
        });
      } catch (e) {
        if (context.mounted) _showMessage(context, _friendlyError(e));
      }
    }
    name.dispose();
    phone.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final open = shop['status'] == 'open';
    final queue = FirebaseFirestore.instance
        .collection('shops')
        .doc(shopId)
        .collection('reservations')
        .where('status', whereIn: activeReservationStatuses)
        .limit(100);
    return ListView(padding: const EdgeInsets.all(18), children: [
      _WelcomeCard(
          title: 'لوحة التحكم',
          subtitle: open
              ? 'المحل مفتوح ويستقبل الحجوزات'
              : 'المحل متوقف مؤقتاً عن استقبال الحجوزات',
          status: open ? 'مفتوح' : 'مغلق',
          isOpen: open),
      const SizedBox(height: 14),
      Row(children: [
        Expanded(
            child: _MetricCard(
                value: (shop['queueCapacity'] ?? 25).toString(),
                label: 'سعة الطابور',
                icon: Icons.groups_2_outlined)),
        const SizedBox(width: 10),
        Expanded(
            child: _MetricCard(
                value: (shop['averageServiceMinutes'] ?? 20).toString(),
                label: 'دقيقة / خدمة',
                icon: Icons.schedule_rounded)),
      ]),
      const SizedBox(height: 18),
      Row(children: [
        Expanded(
            child: Text('قائمة الأدوار',
                style: Theme.of(context).textTheme.titleLarge)),
        TextButton.icon(
            onPressed: () => _walkIn(context),
            icon: const Icon(Icons.person_add_alt_1),
            label: const Text('زبون حاضر')),
      ]),
      StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: queue.snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError)
            return const _InfoCard(
                icon: Icons.error_outline,
                title: 'تعذر تحميل الطابور',
                body: 'تحقق من اتصال الإنترنت وصلاحيات المحل.');
          if (!snapshot.hasData)
            return const Padding(
                padding: EdgeInsets.all(25),
                child: Center(child: CircularProgressIndicator()));
          final docs = snapshot.data!.docs.toList()
            ..sort((a, b) => ((a.data()['queueNumber'] as num?) ?? 0)
                .compareTo((b.data()['queueNumber'] as num?) ?? 0));
          if (docs.isEmpty)
            return const Padding(
                padding: EdgeInsets.only(top: 25),
                child: _InfoCard(
                    icon: Icons.event_available_outlined,
                    title: 'الطابور فارغ',
                    body: 'ستظهر الحجوزات الجديدة هنا فور وصولها.'));
          return Column(
              children: docs.map((doc) {
            final data = doc.data();
            final status = data['status'] as String? ?? 'waiting';
            return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(children: [
                          Container(
                              width: 46,
                              height: 46,
                              decoration: BoxDecoration(
                                  color: _cream,
                                  borderRadius: BorderRadius.circular(14)),
                              alignment: Alignment.center,
                              child: Text(
                                  (data['queueNumber'] ?? '—').toString(),
                                  style: const TextStyle(
                                      fontSize: 19,
                                      color: _ink,
                                      fontWeight: FontWeight.w900))),
                          const SizedBox(width: 12),
                          Expanded(
                              child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                Text(data['customerName'] as String? ?? 'زبون',
                                    style: const TextStyle(
                                        color: _ink,
                                        fontWeight: FontWeight.w800)),
                                Text(
                                    data['source'] == 'walk_in'
                                        ? 'حضور مباشر'
                                        : 'حجز عبر التطبيق',
                                    style: const TextStyle(
                                        fontSize: 11, color: _muted)),
                              ])),
                          _StatusPill(status: status),
                        ]),
                        const SizedBox(height: 12),
                        Wrap(spacing: 8, runSpacing: 8, children: [
                          if (status == 'waiting')
                            _SmallAction(
                                label: 'نادِ الزبون',
                                icon: Icons.notifications_active_outlined,
                                onPressed: () =>
                                    _change(context, doc.id, 'called')),
                          if (status == 'called')
                            _SmallAction(
                                label: 'بدء الخدمة',
                                icon: Icons.play_arrow_rounded,
                                onPressed: () =>
                                    _change(context, doc.id, 'serving')),
                          if (status == 'serving')
                            _SmallAction(
                                label: 'إنهاء الخدمة',
                                icon: Icons.check_circle_outline,
                                onPressed: () =>
                                    _change(context, doc.id, 'completed')),
                          if (status == 'waiting' || status == 'called')
                            _SmallAction(
                                label: 'تخطي',
                                icon: Icons.skip_next_rounded,
                                onPressed: () =>
                                    _change(context, doc.id, 'skipped')),
                          if (status == 'waiting' || status == 'called')
                            _SmallAction(
                                label: 'إلغاء',
                                icon: Icons.close_rounded,
                                onPressed: () =>
                                    _change(context, doc.id, 'cancelled')),
                        ]),
                      ]),
                ));
          }).toList());
        },
      ),
    ]);
  }
}

class _InvitationsTab extends StatefulWidget {
  const _InvitationsTab({required this.shopId, required this.shopName});
  final String shopId;
  final String shopName;
  @override
  State<_InvitationsTab> createState() => _InvitationsTabState();
}

class _InvitationsTabState extends State<_InvitationsTab> {
  String? _token;
  int? _expiresAt;
  bool _busy = false;
  String? _error;
  Future<void> _generate() async {
    setState(() {
      _busy = true;
      _error = null;
      _token = null;
    });
    try {
      final result = await _call('createInvitation', {'shopId': widget.shopId});
      if (!mounted) return;
      setState(() {
        _token = result['token'] as String?;
        _expiresAt = (result['expiresAtMillis'] as num?)?.toInt();
      });
    } catch (e) {
      if (mounted) setState(() => _error = _friendlyError(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = _token == null ? null : 'barberly://join?token=$_token';
    final expired = _expiresAt != null &&
        DateTime.now().millisecondsSinceEpoch > _expiresAt!;
    return ListView(padding: const EdgeInsets.all(20), children: [
      Text('دعوة زبون جديد', style: Theme.of(context).textTheme.headlineSmall),
      const SizedBox(height: 8),
      const Text(
          'أنشئ رمزاً خاصاً لمرة واحدة. لا تنشره على الإنترنت؛ أرسله فقط للزبون الذي تريد إضافته.'),
      const SizedBox(height: 20),
      Card(
          child: Padding(
              padding: const EdgeInsets.all(22),
              child: Column(children: [
                const Icon(Icons.qr_code_2_rounded, size: 46, color: _gold),
                const SizedBox(height: 12),
                const Text('رمز دعوة آمن',
                    style: TextStyle(
                        color: _ink,
                        fontSize: 18,
                        fontWeight: FontWeight.w800)),
                const SizedBox(height: 7),
                const Text('صالح لمدة 15 دقيقة ويُستخدم مرة واحدة فقط.',
                    textAlign: TextAlign.center),
                const SizedBox(height: 18),
                if (data != null && !expired) ...[
                  QrImageView(
                      data: data, size: 218, backgroundColor: Colors.white),
                  const SizedBox(height: 10),
                  Text(widget.shopName,
                      style: const TextStyle(
                          color: _ink, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 6),
                  const Text('اعرض الرمز للزبون لمسحه من تطبيق BARBERLY.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 12)),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () async {
                      await Clipboard.setData(ClipboardData(text: data));
                      if (context.mounted)
                        _showMessage(context, 'تم نسخ رابط الدعوة.');
                    },
                    icon: const Icon(Icons.copy_rounded),
                    label: const Text('نسخ رابط الدعوة'),
                  ),
                ] else if (expired) ...[
                  const _InfoCard(
                      icon: Icons.timer_off_outlined,
                      title: 'انتهت صلاحية الرمز',
                      body: 'أنشئ رمزاً جديداً قبل دعوة الزبون.'),
                ] else ...[
                  const Icon(Icons.qr_code_2_outlined, size: 78, color: _line),
                  const SizedBox(height: 8),
                  const Text('لم يتم إنشاء رمز بعد.'),
                ],
                const SizedBox(height: 16),
                FilledButton(
                    onPressed: _busy ? null : _generate,
                    child: _busy
                        ? const _ButtonLoader()
                        : Text(_token == null || expired
                            ? 'إنشاء رمز دعوة'
                            : 'إنشاء دعوة أخرى')),
                if (_error != null)
                  Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Text(_error!,
                          style: const TextStyle(color: Colors.red))),
              ]))),
    ]);
  }
}

class _ShopSettingsTab extends StatelessWidget {
  const _ShopSettingsTab({required this.shopId, required this.shop});
  final String shopId;
  final Map<String, dynamic> shop;
  @override
  Widget build(BuildContext context) {
    final open = shop['status'] == 'open';
    return ListView(padding: const EdgeInsets.all(20), children: [
      Text('إعدادات المحل', style: Theme.of(context).textTheme.headlineSmall),
      const SizedBox(height: 16),
      _InfoCard(
          icon: Icons.storefront_outlined,
          title: shop['name'] as String? ?? 'محل الحلاقة',
          body: shop['city'] as String? ?? '—'),
      const SizedBox(height: 12),
      Card(
          child: Padding(
              padding: const EdgeInsets.all(18),
              child: Row(children: [
                Icon(
                    open
                        ? Icons.store_mall_directory_outlined
                        : Icons.pause_circle_outline,
                    color: _gold,
                    size: 28),
                const SizedBox(width: 12),
                Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      Text(open ? 'المحل مفتوح' : 'المحل مغلق',
                          style: const TextStyle(
                              color: _ink, fontWeight: FontWeight.w800)),
                      const Text('التحكم في استقبال الحجوزات الجديدة',
                          style: TextStyle(fontSize: 12)),
                    ])),
                Switch(
                  value: open,
                  activeThumbColor: _gold,
                  onChanged: (value) async {
                    try {
                      await _call('setShopStatus', {
                        'shopId': shopId,
                        'status': value ? 'open' : 'closed'
                      });
                    } catch (e) {
                      if (context.mounted)
                        _showMessage(context, _friendlyError(e));
                    }
                  },
                ),
              ]))),
      const SizedBox(height: 12),
      const _InfoCard(
          icon: Icons.lock_outline,
          title: 'خصوصية المحل',
          body:
              'لا يظهر محلك في دليل عام. لا يستطيع الزبائن الانضمام إلا باستخدام دعوة صالحة تصدرها أنت.'),
    ]);
  }
}

class _WelcomeCard extends StatelessWidget {
  const _WelcomeCard(
      {required this.title,
      required this.subtitle,
      required this.status,
      required this.isOpen});
  final String title;
  final String subtitle;
  final String status;
  final bool isOpen;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(21),
        decoration: BoxDecoration(
          color: _ink,
          borderRadius: BorderRadius.circular(22),
          gradient: const LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: [_ink, Color(0xFF30302D)]),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const Icon(Icons.content_cut_rounded, color: _gold, size: 25),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                  color: isOpen
                      ? const Color(0x263EBB75)
                      : const Color(0x26FFFFFF),
                  borderRadius: BorderRadius.circular(20)),
              child: Text(status,
                  style: TextStyle(
                      color: isOpen ? const Color(0xFF9BE5B9) : Colors.white70,
                      fontSize: 11,
                      fontWeight: FontWeight.w800)),
            ),
          ]),
          const SizedBox(height: 18),
          Text(title,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 21,
                  fontWeight: FontWeight.w900)),
          const SizedBox(height: 6),
          Text(subtitle,
              style: const TextStyle(color: Colors.white70, fontSize: 12)),
        ]),
      );
}

class _Metric extends StatelessWidget {
  const _Metric({required this.value, required this.label});
  final String value;
  final String label;
  @override
  Widget build(BuildContext context) => Column(children: [
        Text(value,
            style: const TextStyle(
                color: _ink, fontWeight: FontWeight.w900, fontSize: 20)),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 11, color: _muted)),
      ]);
}

class _MetricCard extends StatelessWidget {
  const _MetricCard(
      {required this.value, required this.label, required this.icon});
  final String value;
  final String label;
  final IconData icon;
  @override
  Widget build(BuildContext context) => Card(
          child: Padding(
        padding: const EdgeInsets.all(15),
        child: Row(children: [
          Icon(icon, color: _gold, size: 25),
          const SizedBox(width: 10),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(value,
                    style: const TextStyle(
                        color: _ink,
                        fontSize: 20,
                        fontWeight: FontWeight.w900)),
                Text(label,
                    style: const TextStyle(color: _muted, fontSize: 10)),
              ])),
        ]),
      ));
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.status});
  final String status;
  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      'called' => const Color(0xFFB7791F),
      'serving' || 'completed' => const Color(0xFF276749),
      'cancelled' => const Color(0xFF9B2C2C),
      'skipped' => const Color(0xFF718096),
      _ => const Color(0xFF52647A),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
          color: color.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(20)),
      child: Text(_statusLabel(status),
          style: TextStyle(
              color: color, fontSize: 11, fontWeight: FontWeight.w800)),
    );
  }
}

class _SmallAction extends StatelessWidget {
  const _SmallAction(
      {required this.label, required this.icon, required this.onPressed});
  final String label;
  final IconData icon;
  final VoidCallback onPressed;
  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 16),
        label: Text(label, style: const TextStyle(fontSize: 11)),
        style: OutlinedButton.styleFrom(
            minimumSize: const Size(0, 38),
            padding: const EdgeInsets.symmetric(horizontal: 10)),
      );
}

class _ButtonLoader extends StatelessWidget {
  const _ButtonLoader();
  @override
  Widget build(BuildContext context) => const SizedBox(
      width: 20,
      height: 20,
      child: CircularProgressIndicator(strokeWidth: 2, color: _gold));
}

class _LoadingPage extends StatelessWidget {
  const _LoadingPage();
  @override
  Widget build(BuildContext context) => const Scaffold(
      body: Center(child: CircularProgressIndicator(color: _gold)));
}

Future<Map<String, dynamic>> _call(
    String name, Map<String, dynamic> data) async {
  final result = await FirebaseFunctions.instanceFor(region: 'europe-west1')
      .httpsCallable(name)
      .call(data);
  final value = result.data;
  if (value is Map) return Map<String, dynamic>.from(value);
  return <String, dynamic>{};
}

void _showMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
}

String _friendlyError(Object error) {
  if (error is FirebaseFunctionsException) {
    switch (error.code) {
      case 'unauthenticated':
        return 'انتهت جلسة الدخول. أعد تسجيل الدخول.';
      case 'permission-denied':
        return 'ليست لديك صلاحية لتنفيذ هذه العملية.';
      case 'failed-precondition':
        return error.message ?? 'لا يمكن تنفيذ العملية في الحالة الحالية.';
      case 'resource-exhausted':
        return error.message ?? 'وصل المحل إلى الحد الأقصى للطابور.';
      case 'not-found':
        return error.message ?? 'لم يتم العثور على البيانات المطلوبة.';
      default:
        return error.message ?? 'تعذر الاتصال بالخادم.';
    }
  }
  if (error is FirebaseAuthException)
    return error.message ?? 'تعذر التحقق من رقم الهاتف.';
  return error.toString().replaceFirst('Exception: ', '');
}

String _statusLabel(String status) => switch (status) {
      'called' => 'تم النداء',
      'serving' => 'قيد الخدمة',
      'completed' => 'مكتمل',
      'cancelled' => 'ملغى',
      'skipped' => 'تم التخطي',
      _ => 'بانتظار الدور',
    };
