import 'package:get/get.dart';
import '../controllers/detail_kurs_controller.dart';

class DetailKursBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<DetailKursController>(() => DetailKursController());
  }
}
