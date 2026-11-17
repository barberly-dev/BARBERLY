import 'package:barberly_core/barberly_core.dart';
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  const appId = String.fromEnvironment('FIREBASE_CUSTOMER_APP_ID');
  final firebaseReady = await BarberlyFirebase.initialize(appId: appId);
  runApp(BarberlyCustomerApp(
    firebaseReady: firebaseReady,
    scanInvitation: (context) => Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => const CustomerScannerPage()),
    ),
  ));
}

class CustomerScannerPage extends StatefulWidget {
  const CustomerScannerPage({super.key});
  @override
  State<CustomerScannerPage> createState() => _CustomerScannerPageState();
}

class _CustomerScannerPageState extends State<CustomerScannerPage> {
  bool _handled = false;

  void _onDetect(BarcodeCapture capture) {
    if (_handled) return;
    for (final barcode in capture.barcodes) {
      final raw = barcode.rawValue;
      if (raw == null || raw.isEmpty) continue;
      final uri = Uri.tryParse(raw);
      final shopId = uri?.queryParameters['shopId'];
      final token = uri?.queryParameters['token'];
      if (uri?.scheme != 'barberly' ||
          uri?.host != 'join' ||
          shopId == null ||
          shopId.isEmpty ||
          token == null ||
          token.length < 30) {
        continue;
      }
      _handled = true;
      Navigator.of(context).pop('$shopId|$token');
      return;
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('مسح رمز دعوة المحل')),
        body: Stack(children: [
          MobileScanner(onDetect: _onDetect),
          Align(
            alignment: Alignment.center,
            child: Container(
              width: 260,
              height: 260,
              decoration: BoxDecoration(
                  border: Border.all(color: const Color(0xFFD7B36A), width: 3),
                  borderRadius: BorderRadius.circular(24)),
            ),
          ),
          const Positioned(
            left: 24,
            right: 24,
            bottom: 35,
            child: Text('وجّه الكاميرا نحو رمز الدعوة الذي يعرضه الحلاق.',
                textAlign: TextAlign.center,
                style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    shadows: [Shadow(color: Colors.black87, blurRadius: 8)])),
          ),
        ]),
      );
}
