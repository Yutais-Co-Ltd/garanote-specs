import 'package:material_ui/material_ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart' show GlobalWidgetsLocalizations;

import 'screens/home_shell.dart';
import 'services/app_state.dart';
import 'services/vehicle_spec_sync_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await appState.load();
  await VehicleSpecSyncService.instance.initAndSyncInBackground();
  runApp(const MotoHelperApp());
}

class MotoHelperApp extends StatelessWidget {
  const MotoHelperApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '機車保養小幫手',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.orange),
        useMaterial3: true,
      ),
      locale: const Locale('zh', 'TW'),
      supportedLocales: const [Locale('zh', 'TW')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: const HomeShell(),
    );
  }
}

