import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'package:smart_parking/core/theme/app_theme.dart';
import 'package:smart_parking/core/providers/language_provider.dart';
import 'package:smart_parking/models/parking_lot.dart';
import 'package:smart_parking/models/parking_spot.dart';
import 'package:smart_parking/models/parking_session.dart';
import 'package:smart_parking/services/data_service.dart';
import 'package:smart_parking/screens/home_screen.dart';
import 'package:smart_parking/l10n/app_localizations.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive
  await Hive.initFlutter();

  // Register Hive adapters
  Hive.registerAdapter(ParkingLotAdapter());
  Hive.registerAdapter(ParkingSpotAdapter());
  Hive.registerAdapter(ParkingSessionAdapter());

  // Initialize data service and sample data
  final dataService = DataService();
  await dataService.initializeData();

  runApp(
    ChangeNotifierProvider(
      create: (_) => LanguageProvider(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<LanguageProvider>(
      builder: (context, languageProvider, child) {
        return MaterialApp(
          title: 'Smart Parking',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          
          // Localization support
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: const [
            Locale('ar', 'SA'), // Arabic (Saudi Arabia)
            Locale('en', 'US'), // English (US)
          ],
          
          // Use language provider's locale
          locale: languageProvider.locale,
          
          home: const HomeScreen(),
        );
      },
    );
  }
}
