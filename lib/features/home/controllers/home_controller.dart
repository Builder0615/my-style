import 'package:get/get.dart';

class HomeController extends GetxController {
  final selectedIndex = 0.obs;

  void selectTab(int index) => selectedIndex.value = index;

  void handleSystemBack() {
    if (selectedIndex.value != 0) selectedIndex.value = 0;
  }
}
