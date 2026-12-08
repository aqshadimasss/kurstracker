import 'package:get/get.dart';
import '../bindings/dashboard_binding.dart';
import '../bindings/detail_kurs_binding.dart';
import '../views/dashboard_view.dart';
import '../views/detail_kurs_view.dart';
import 'app_routes.dart';

class AppPages {
  static const String initial = Routes.dashboard;

  static final List<GetPage<dynamic>> routes = [
    GetPage(
      name: Routes.dashboard,
      page: () => const DashboardView(),
      binding: DashboardBinding(),
    ),
    GetPage(
      name: Routes.detailKurs,
      page: () => const DetailKursView(),
      binding: DetailKursBinding(),
    ),
  ];
}
