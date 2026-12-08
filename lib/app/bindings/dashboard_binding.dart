import 'package:get/get.dart';
import '../controllers/dashboard_controller.dart';
import '../controllers/konverter_controller.dart';
import '../controllers/kurs_controller.dart';

class DashboardBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<DashboardController>(() => DashboardController());
    Get.lazyPut<KursController>(() => KursController());
    Get.lazyPut<KonverterController>(() => KonverterController());
  }
}
