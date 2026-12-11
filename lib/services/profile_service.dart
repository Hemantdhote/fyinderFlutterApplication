import 'package:dio/dio.dart';
import 'package:get/get.dart' hide FormData, MultipartFile;

import '../core/constants/api_constants.dart';
import 'api_service.dart';

class ProfileService {
  final ApiService _api = Get.find<ApiService>();

  Future<Map<String, dynamic>> onboardUserProfile({
    required String fullName,
    required String imagePath,
  }) async {
    final FormData formData = FormData.fromMap(<String, dynamic>{
      'full_name': fullName,
      'profile_image': await _buildMultipartFile(imagePath),
    });

    return _api.request(
      ApiConstants.onboardUserProfile,
      method: 'POST',
      data: formData,
      isMultipart: true,
    );
  }

  Future<Map<String, dynamic>> addResume({
    required String resumePath,
  }) async {
    final FormData formData = FormData.fromMap(<String, dynamic>{
      'resume': await _buildMultipartFile(resumePath),
    });

    return _api.request(
      ApiConstants.addResume,
      method: 'PATCH',
      data: formData,
      isMultipart: true,
    );
  }

  Future<MultipartFile> _buildMultipartFile(String path) {
    final String fileName = path.split(RegExp(r'[/\\]')).last;
    return MultipartFile.fromFile(
      path,
      filename: fileName,
    );
  }
}
