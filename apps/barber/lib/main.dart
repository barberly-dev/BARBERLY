import 'package:barberly_core/barberly_core.dart';
import 'package:flutter/material.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  const appId = String.fromEnvironment('FIREBASE_BARBER_APP_ID');
  final firebaseReady = await BarberlyFirebase.initialize(appId: appId);
  runApp(BarberlyBarberApp(firebaseReady: firebaseReady));
}
