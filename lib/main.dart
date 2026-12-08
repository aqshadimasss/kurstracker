import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'app/routes/app_pages.dart';
import 'app/services/kurs_service.dart';
import 'app/services/storage_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();
  await Hive.openBox(StorageService.settingsBoxName);
  await Hive.openBox(StorageService.cacheBoxName);

  final storageService = Get.put(StorageService(), permanent: true);
  Get.put(KursService(), permanent: true);

  runApp(MoneyTrackerApp(isDarkMode: storageService.isDarkMode));
}

class MoneyTrackerApp extends StatelessWidget {
  final bool isDarkMode;

  const MoneyTrackerApp({super.key, required this.isDarkMode});

  static const Color _seedColor = Color(0xFF008080);

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'MoneyTracker',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: _seedColor,
        brightness: Brightness.light,
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: _seedColor,
        brightness: Brightness.dark,
      ),
      themeMode: isDarkMode ? ThemeMode.dark : ThemeMode.light,
      initialRoute: AppPages.initial,
      getPages: AppPages.routes,
    );
  }
}
