import 'package:classified_marketplace_demo/views/screens/create%20ad/add%20product%20details/add%20animal%20&%20bird%20detail/add_animal_and_bird_detail.dart';
import 'package:classified_marketplace_demo/views/screens/create%20ad/add%20product%20details/add%20electronic%20detail/add_electronics_detail.dart';
import 'package:classified_marketplace_demo/views/screens/create%20ad/add%20product%20details/add%20family%20needs%20detail/add_family_need_detail.dart';
import 'package:classified_marketplace_demo/views/screens/create%20ad/add%20product%20details/add%20job%20detail/add_job_detail.dart';
import 'package:classified_marketplace_demo/views/screens/create%20ad/add%20product%20details/add%20number%20plate%20detail/add_number_and_plate_detail.dart';
import 'package:classified_marketplace_demo/views/screens/create%20ad/add%20product%20details/add%20service%20detail/add_services_detail.dart';
import 'package:classified_marketplace_demo/views/screens/create%20ad/add%20product%20details/add%20vehicle%20detail/add_vehicle_detail.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../views/screens/create ad/add product details/add property detail/add_property_detail.dart';
import '../views/widgets/navigation_transitions.dart';

class CreateAddSelectCategoryController extends GetxController {
  static CreateAddSelectCategoryController get instance => Get.find();
  RxString selectedCategory = ''.obs;

  // Future<void> goToAddDetailsScreen({required BuildContext context}) async {
  //   Navigator.push(
  //       context, BottomToTopTransition(const CreateAdAddPropertyDetail()));
  // }

  Future<void> goToAddDetailsScreen({required BuildContext context}) async {
    switch (selectedCategory.toString()) {
      case 'Vehicles':
        Navigator.push(
          context,
          BottomToTopTransition(const CreateAdAddVehicleDetail()),
        );
        break;
      case 'Properties':
        Navigator.push(
          context,
          BottomToTopTransition(const CreateAdAddPropertyDetail()),
        );
        break;
      case 'Electronics':
        Navigator.push(
          context,
          BottomToTopTransition(const CreateAdAddElectronicDetail()),
        );
        break;
      case 'Animals & birds':
        Navigator.push(
          context,
          BottomToTopTransition(const CreateAdAddAnimalAndBirdDetail()),
        );
        break;
      case 'Services':
        Navigator.push(
          context,
          BottomToTopTransition(const CreateAdAddServiceDetail()),
        );
        break;
      case 'Jobs':
        Navigator.push(
          context,
          BottomToTopTransition(const CreateAdAddJobDetail()),
        );
        break;
      case 'Travel & Tripe':
        // Navigator.push(context,
        //     BottomToTopTransition(const TravelAndTripSubCategoryScreen()));
        break;
      case 'Number & Plates':
        Navigator.push(
          context,
          BottomToTopTransition(const CreateAdAddNumberAndPlateDetail()),
        );
        break;
      case 'Jobseeker':
        // Navigator.push(context,
        //     BottomToTopTransition(const JobseekersSubCategoryScreen()));
        break;
      case 'Family Needs':
        Navigator.push(
          context,
          BottomToTopTransition(const CreateAdAddFamilyNeedDetail()),
        );
        break;
      default:
    }
  }
}
