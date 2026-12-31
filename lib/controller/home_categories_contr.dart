import 'package:get/get.dart';

class HomeCategoryController extends GetxController {
  static HomeCategoryController get instance => Get.find();
  RxInt currentCategory = 0.obs;

  void ontap(int index) {
    currentCategory.value = index;
  }
}
