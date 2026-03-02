import 'package:book/core/config/navigation_controller.dart';
import 'package:book/feature/Auth/presentation/controller/auth_controller.dart';
import 'package:book/feature/pdf_features/services/pdf_features_setup.dart';
import 'package:get/get.dart';

class ControllerBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(NavigationController());
    Get.put(AuthController());

    // Initialize PDF Features
    pdfSetup.initialize(backendUrl: 'http://localhost:8000');
  }
}
