import 'package:get/get.dart';

import '../../services/api_service.dart';
import '../../services/auth_service.dart';
import '../../services/profile_service.dart';
import '../../src/auth/controller/auth_controller.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<ApiService>(ApiService(), permanent: true);
    Get.put<AuthService>(AuthService(), permanent: true);
    Get.put<ProfileService>(ProfileService(), permanent: true);
    Get.put<AuthController>(AuthController(), permanent: true);
  }
}
