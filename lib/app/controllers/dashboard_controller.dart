import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../services/storage_service.dart';
import 'kurs_controller.dart';

class DashboardController extends GetxController {
  final StorageService _storage = Get.find<StorageService>();

  final RxInt currentIndex = 0.obs;
  final RxBool isDarkMode = false.obs;

  @override
  void onInit() {
    super.onInit();
    isDarkMode.value = _storage.isDarkMode;
  }

  void changeTab(int index) {
    currentIndex.value = index;
  }

  Future<void> toggleTheme() async {
    isDarkMode.value = !isDarkMode.value;
    await _storage.setDarkMode(isDarkMode.value);
    Get.changeThemeMode(isDarkMode.value ? ThemeMode.dark : ThemeMode.light);
  }

  Future<void> refreshRates() async {
    final kursController = Get.find<KursController>();
    await kursController.fetchData();
  }
}
