
import 'package:flutter/material.dart';
import 'package:fyinderflutterapplication/core/bindings/initial_binding.dart';
import 'package:fyinderflutterapplication/core/routes/app_pages.dart';
import 'package:fyinderflutterapplication/core/routes/app_routes.dart';
import 'package:fyinderflutterapplication/core/theme/app_theme.dart';
import 'package:get/get.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'My Application',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      initialBinding: InitialBinding(),
      initialRoute: AppRoutes.splash,
      getPages: AppPages.pages,
    );
  }
}
