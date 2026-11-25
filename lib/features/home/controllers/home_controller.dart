import 'package:get/get.dart';

enum MyDestination { overview, favorites, recent, promptMix, history, settings }

class HomeController extends GetxController {
  final selectedIndex = 0.obs;
  final myDestination = MyDestination.overview.obs;

  bool get hasInternalPage =>
      selectedIndex.value == 2 && myDestination.value != MyDestination.overview;

  void selectTab(int index) {
    if (index == selectedIndex.value &&
        index == 2 &&
        myDestination.value != MyDestination.overview) {
      myDestination.value = MyDestination.overview;
      return;
    }
    selectedIndex.value = index;
    if (index == 2) myDestination.value = MyDestination.overview;
  }

  void openMyDestination(MyDestination destination) {
    selectedIndex.value = 2;
    myDestination.value = destination;
  }

  void returnToMyOverview() {
    selectedIndex.value = 2;
    myDestination.value = MyDestination.overview;
  }

  void handleSystemBack() {
    if (selectedIndex.value == 2 &&
        myDestination.value != MyDestination.overview) {
      myDestination.value = MyDestination.overview;
      return;
    }
    if (selectedIndex.value != 0) selectedIndex.value = 0;
  }
}
