// ignore_for_file: deprecated_member_use
import 'dart:io';
import 'package:classified_marketplace_demo/utils/app_colors.dart';
import 'package:classified_marketplace_demo/utils/app_images.dart';
import 'package:classified_marketplace_demo/utils/responsive_sizes.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class CreateAdAddProductImage extends StatefulWidget {
  const CreateAdAddProductImage({super.key});

  @override
  State<CreateAdAddProductImage> createState() =>
      _CreateAdAddProductImageState();
}

class _CreateAdAddProductImageState extends State<CreateAdAddProductImage> {
  final picker = ImagePicker();
  late Future<XFile?> pickedFile = Future.value(null);

  Future getImage() async {
    setState(() {});
    pickedFile = picker
        .pickImage(source: ImageSource.gallery)
        .whenComplete(() => setState(() {}));
  }

  final picker1 = ImagePicker();
  late Future<XFile?> pickedFile1 = Future.value(null);

  Future getImage1() async {
    final pickedImage = await picker1.pickImage(source: ImageSource.gallery);
    if (pickedImage != null) {
      setState(() {
        pickedFile1 = Future.value(pickedImage);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<XFile?>(
      future: pickedFile1,
      builder: (context, snap) {
        if (snap.hasData) {
          return GestureDetector(
            onTap: () {
              getImage1();
            },
            child: Container(
              height: ResponsiveSize.h * 180,
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(9.96),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(9.96),
                child: Image.file(File(snap.data!.path), fit: BoxFit.cover),
              ),
            ),
          );
        } else {
          return GestureDetector(
            onTap: () {
              getImage1();
            },
            child: Container(
              height: ResponsiveSize.h * 180,
              width: double.infinity,
              decoration: BoxDecoration(
                color: AppColors.textFieldFillColor,
                borderRadius: BorderRadius.circular(9.96),
              ),
              child: Center(
                child: Image.asset(
                  AppAssets.selectImage,
                  height: ResponsiveSize.h * 95,
                ),
              ),
            ),
          );
        }
      },
    );
  }
}
