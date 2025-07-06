import 'package:crickle/app/views/match/add_match_view.dart';
import 'package:get/get.dart';
import '../bindings/auth_binding.dart';
import '../bindings/sport_binding.dart';
import '../views/auth/login_view.dart';
import '../views/sport/sport_view.dart';
import 'app_routes.dart';

class AppPages {
  static const initial = AppRoutes.login;

  static final routes = [
    GetPage(
      name: AppRoutes.login,
      page: () => LoginView(),
      binding: AuthBinding(),
    ),
    GetPage(
      name: AppRoutes.sport,
      page: () => SportView(),
      binding: SportBinding(),
    ),
  ];
}
