import 'package:fyinderflutterapplication/src/auth/screens/signup_screen.dart';
import 'package:get/get.dart';

import '../../src/auth/controller/auth_controller.dart';
import '../../src/auth/screens/login_screen.dart';
import '../../src/onboarding/controller/onboarding_controller.dart';
import '../../src/onboarding/screens/onboarding_screen.dart';
import '../../src/splash/screens/splash_screen.dart';
import 'app_routes.dart';

class AppPages {
  static final pages = [
    GetPage(name: AppRoutes.splash, page: () => const SplashScreen()),
    GetPage(
      name: AppRoutes.onboarding,
      page: () => const OnboardingScreen(),
      binding: BindingsBuilder(() {
        Get.lazyPut<OnboardingController>(() => OnboardingController());
      }),
    ),
    GetPage(
      name: AppRoutes.login,
      page: () => const LoginScreen(),
      binding: BindingsBuilder(() {
        Get.lazyPut<AuthController>(() => AuthController());
      }),
    ),

    GetPage(
      name: AppRoutes.signup,
      page: () => const SignupScreen(),
      binding: BindingsBuilder(() {
        Get.lazyPut<AuthController>(() => AuthController());
      }),
    ),
  ];
}
