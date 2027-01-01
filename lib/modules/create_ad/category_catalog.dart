import 'package:classified_marketplace_demo/models/create_add_category_model.dart';

class CreateAdCategoriesList {
  static List<CreateAdCategoryModel> categoryList = [
    CreateAdCategoryModel(
        title: 'Vehicles', categoryList: vehiclesSubCategoryList),
    CreateAdCategoryModel(
        title: 'Properties', categoryList: propertiesSubCategoryList),
    CreateAdCategoryModel(
        title: 'Electronics', categoryList: electronicsSubCategoryList),
    CreateAdCategoryModel(
        title: 'Animals & birds', categoryList: animalsAndBirdSubCategoryList),
    CreateAdCategoryModel(
        title: 'Services', categoryList: servicesSubCategoryList),
    CreateAdCategoryModel(title: 'Jobs', categoryList: jobsSubCategoryList),
    CreateAdCategoryModel(
        title: 'Travel & Tripe', categoryList: travelAndTripSubCategoryList),
    CreateAdCategoryModel(
        title: 'Number & Plates', categoryList: numberAndPlatesSubCategoryList),
    CreateAdCategoryModel(
        title: 'Jobseeker', categoryList: jobSeekersSubCategoryList),
    CreateAdCategoryModel(
        title: 'Family Needs', categoryList: familyNeedsSubCategoryList),
  ];
  static List<String> vehiclesSubCategoryList = [
    'Cars',
    'Car showroom',
    'Motorcycle',
    'Rent Cars',
    'Heavy equipment',
    'Offshore Tools',
    'Spare Parts',
  ];
  static List<String> propertiesSubCategoryList = [
    'Property',
    'Lands',
    'Furniture',
  ];
  static List<String> servicesSubCategoryList = [
    'Air Condition',
    'Pest Control',
    'Cleaning Services',
    'Construction',
    'Moving Furniture',
    'Maintenance Service',
  ];
  static List<String> familyNeedsSubCategoryList = [
    'Men stuff',
    'Women stuff',
    'Kids stuff',
    'Gift & Flower',
    'Foods',
  ];
  static List<String> electronicsSubCategoryList = [
    'Mobiles',
    'Electronics',
    'Home Appliances',
    'Camera & Video',
    'Electronic games',
  ];
  static List<String> sportsAndFitnessSubCategoryList = [
    'Health',
    'Sport & Fitness',
    'Smart & Bicycle',
  ];
  static List<String> travelAndTripSubCategoryList = [
    'Tourism',
    'Trips & Camping',
  ];
  static List<String> numberAndPlatesSubCategoryList = [
    'Mobile Number',
    'Car Plates',
  ];
  static List<String> animalsAndBirdSubCategoryList = [
    'Animals',
    'Birds',
  ];
  static List<String> jobsSubCategoryList = [
    'Driving',
    'Engineering',
    'Teacher',
    'Media',
    'Accounting',
    'Healthcare/Medical',
    'Law/Legal',
    'Salon & Spa',
    'Design',
    'Management',
    'Safety',
    'Cook',
  ];
  static List<String> jobSeekersSubCategoryList = [
    'Driving',
    'Engineering',
    'Teacher',
    'Media',
    'Accounting',
    'Healthcare/Medical',
    'Law/Legal',
    'Salon & Spa',
    'Design',
    'Management',
    'Safety',
    'Cook',
  ];
}
