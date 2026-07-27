import 'package:flutter/foundation.dart';

class NavigationController extends ChangeNotifier {
  int farmerTab = 0;
  int adminTab = 0;

  void setFarmerTab(int index) {
    if (farmerTab == index) return;
    farmerTab = index;
    notifyListeners();
  }

  void setAdminTab(int index) {
    if (adminTab == index) return;
    adminTab = index;
    notifyListeners();
  }

  void reset() {
    farmerTab = 0;
    adminTab = 0;
    notifyListeners();
  }
}
