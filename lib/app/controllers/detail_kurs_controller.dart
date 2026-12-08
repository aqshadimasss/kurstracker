import 'package:get/get.dart';
import '../models/kurs_model.dart';
import '../services/kurs_service.dart';
import 'kurs_controller.dart';

class DetailKursController extends GetxController {
  final KursService _kursService = Get.find<KursService>();
  final KursController _kursController = Get.find<KursController>();

  late final DetailKursArguments args;

  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;
  final RxInt selectedDays = 7.obs;
  final RxList<KursHistorisPoint> historyPoints = <KursHistorisPoint>[].obs;

  @override
  void onInit() {
    super.onInit();
    args = Get.arguments as DetailKursArguments;
    fetchHistory(7);
  }

  bool get isFavorite => _kursController.isFavorite(args.targetCode);

  Future<void> toggleFavorite() async {
    await _kursController.toggleFavorite(args.targetCode);
  }

  Future<void> fetchHistory(int days) async {
    selectedDays.value = days;
    isLoading.value = true;
    errorMessage.value = '';

    try {
      final points = await _kursService.fetchHistoricalRates(
        base: args.baseCode,
        target: args.targetCode,
        days: days,
      );
      historyPoints.assignAll(points);
    } catch (e) {
      errorMessage.value =
          'Gagal memuat grafik historis. Periksa koneksi internet Anda.';
    } finally {
      isLoading.value = false;
    }
  }

  double? get maxRate {
    if (historyPoints.isEmpty) return null;
    return historyPoints
        .map((e) => e.rate)
        .reduce((a, b) => a > b ? a : b);
  }

  double? get minRate {
    if (historyPoints.isEmpty) return null;
    return historyPoints
        .map((e) => e.rate)
        .reduce((a, b) => a < b ? a : b);
  }
}
