import 'package:fyinderflutterapplication/src/auth/screens/create_new_password_screen.dart';
import 'package:fyinderflutterapplication/src/auth/screens/forgot_password_screen.dart';
import 'package:fyinderflutterapplication/src/auth/screens/signup_screen.dart';
import 'package:fyinderflutterapplication/src/auth/screens/verify_otp_screen.dart';
import 'package:fyinderflutterapplication/src/home/screens/home_screen.dart';
import 'package:fyinderflutterapplication/src/profile/controller/profile_controller.dart';
import 'package:fyinderflutterapplication/src/profile/screens/profile_screen.dart';
import 'package:fyinderflutterapplication/src/profile/screens/upload_profile_screen.dart';
import 'package:fyinderflutterapplication/src/profile/screens/upload_resume_screen.dart';
import 'package:fyinderflutterapplication/src/video_resume/controller/video_resume_controller.dart';
import 'package:fyinderflutterapplication/src/video_resume/screens/choose_video_screen.dart';
import 'package:fyinderflutterapplication/src/video_resume/screens/preview_video_screen.dart';
import 'package:fyinderflutterapplication/src/video_resume/screens/record_video_screen.dart';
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

    GetPage(
      name: AppRoutes.forgotPassword,
      page: () => const ForgotPasswordScreen(),
      binding: BindingsBuilder(() {
        Get.lazyPut<AuthController>(() => AuthController());
      }),
    ),


    GetPage(
      name: AppRoutes.verifyOtp,
      page: () => const VerifyOtpScreen(),
      binding: BindingsBuilder(() {
        Get.lazyPut<AuthController>(() => AuthController());
      }),
    ),
    GetPage(
      name: AppRoutes.createNewPassword,
      page: () => const CreateNewPasswordScreen(),
      binding: BindingsBuilder(() {
        Get.lazyPut<AuthController>(() => AuthController());
      }),
    ),
    GetPage(
      name: AppRoutes.uploadProfile,
      page: () => const UploadProfileScreen(),
      binding: BindingsBuilder(() {
        Get.lazyPut<ProfileController>(() => ProfileController());
      }),
    ),
    GetPage(
      name: AppRoutes.uploadResume,
      page: () => const UploadResumeScreen(),
      binding: BindingsBuilder(() {
        if (!Get.isRegistered<ProfileController>()) {
          Get.lazyPut<ProfileController>(() => ProfileController());
        }
      }),
    ),
    GetPage(
      name: AppRoutes.profile,
      page: () => const ProfileScreen(),
      binding: BindingsBuilder(() {
        if (!Get.isRegistered<ProfileController>()) {
          Get.lazyPut<ProfileController>(() => ProfileController());
        }
      }),
    ),
    GetPage(
      name: AppRoutes.chooseVideo,
      page: () => const ChooseVideoScreen(),
      binding: BindingsBuilder(() {
        if (!Get.isRegistered<VideoResumeController>()) {
          Get.lazyPut<VideoResumeController>(() => VideoResumeController());
        }
      }),
    ),
    GetPage(
      name: AppRoutes.recordVideo,
      page: () => const RecordVideoScreen(),
      binding: BindingsBuilder(() {
        if (!Get.isRegistered<VideoResumeController>()) {
          Get.lazyPut<VideoResumeController>(() => VideoResumeController());
        }
      }),
    ),
    GetPage(
      name: AppRoutes.previewVideo,
      page: () => const PreviewVideoScreen(),
      binding: BindingsBuilder(() {
        if (!Get.isRegistered<VideoResumeController>()) {
          Get.lazyPut<VideoResumeController>(() => VideoResumeController());
        }
      }),
    ),


    GetPage(
      name: AppRoutes.home,
      page: () => const HomeScreen(),
      binding: BindingsBuilder(() {
        Get.lazyPut<AuthController>(() => AuthController());
      }),
    ),
  ];
}
