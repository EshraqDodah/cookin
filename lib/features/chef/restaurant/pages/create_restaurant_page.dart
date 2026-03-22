import 'dart:io';

import 'package:cookin/core/constants/app_colors.dart';
import 'package:cookin/features/auth/widgets/auth_button.dart';
import 'package:cookin/features/auth/widgets/auth_text_field.dart';
import 'package:cookin/features/chef/home/pages/home_page.dart';
import 'package:cookin/features/chef/restaurant/cubit/restaurant_cubit.dart';
import 'package:cookin/features/chef/restaurant/cubit/restaurant_state.dart';
import 'package:cookin/features/chef/restaurant/model/restaurant_model.dart';
import 'package:cookin/features/chef/restaurant/services/cloudinary_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';

class CreateRestaurantPage extends StatefulWidget {
  final String uid;

  const CreateRestaurantPage({super.key, required this.uid});

  @override
  State<CreateRestaurantPage> createState() => _CreateRestaurantPageState();
}

class _CreateRestaurantPageState extends State<CreateRestaurantPage> {
  final _formKey = GlobalKey<FormState>();
  XFile? _pickedImage;

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _openingTimeController = TextEditingController();
  final TextEditingController _closingTimeController = TextEditingController();
  final TextEditingController _deliveryFeeController = TextEditingController();
  final TextEditingController _deliveryTimeController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    _phoneController.dispose();
    _openingTimeController.dispose();
    _closingTimeController.dispose();
    _deliveryFeeController.dispose();
    _deliveryTimeController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        _pickedImage = image;
      });
    }
  }

  void _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    String? imageUrl;
    if (_pickedImage != null) {
      imageUrl = await CloudinaryService().uploadImage(_pickedImage!);
    }

    final restaurant = Restaurant(
      ownerId: widget.uid,
      name: _nameController.text.trim(),
      description: _descriptionController.text.trim(),
      location: _locationController.text.trim(),
      phone: _phoneController.text.trim(),
      openingTime: _openingTimeController.text.trim(),
      closingTime: _closingTimeController.text.trim(),
      deliveryFee: _deliveryFeeController.text.trim(),
      deliveryTime: _deliveryTimeController.text.trim(),
      imageUrl: imageUrl,
    );

    context.read<RestaurantCubit>().createRestaurant(restaurant);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.whiteColor,
      body: BlocConsumer<RestaurantCubit, RestaurantState>(
        listener: (context, state) {
          if (state is RestaurantSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("Restaurant created successfully")),
            );
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const HomePage()),
            );
          } else if (state is RestaurantError) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.message)));
          }
        },
        builder: (context, state) {
          final isLoading = state is RestaurantLoading;

          return SingleChildScrollView(
            padding: EdgeInsets.all(24.w),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(height: 45.h),
                  Text(
                    "Create Your Restaurant",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 26.sp,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textColor,
                    ),
                  ),
                  SizedBox(height: 10.h),

                  // Restaurant Image
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      Container(
                        height: 180.h,
                        decoration: BoxDecoration(
                          color: const Color(0xffF0F5FA),
                          borderRadius: BorderRadius.circular(20.r),
                        ),
                        child: _pickedImage != null
                            ? Image.file(
                                File(_pickedImage!.path),
                                fit: BoxFit.cover,
                                width: double.infinity,
                              )
                            : const Center(
                                child: Icon(
                                  Icons.restaurant,
                                  size: 60,
                                  color: Colors.grey,
                                ),
                              ),
                      ),
                      Positioned(
                        bottom: 10,
                        right: 10,
                        child: GestureDetector(
                          onTap: _pickImage,
                          child: CircleAvatar(
                            backgroundColor: AppColors.primaryColor,
                            child: const Icon(
                              Icons.camera_alt,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  // Stack(
                  //   alignment: Alignment.center,
                  //   children: [
                  //     Container(
                  //       height: 180.h,
                  //       decoration: BoxDecoration(
                  //         color: const Color(0xffF0F5FA),
                  //         borderRadius: BorderRadius.circular(20.r),
                  //       ),
                  //       child: const Center(
                  //         child: Icon(
                  //           Icons.restaurant,
                  //           size: 60,
                  //           color: Colors.grey,
                  //         ),
                  //       ),
                  //     ),
                  //     Positioned(
                  //       bottom: 10,
                  //       right: 10,
                  //       child: CircleAvatar(
                  //         backgroundColor: AppColors.primaryColor,
                  //         child: const Icon(
                  //           Icons.camera_alt,
                  //           color: Colors.white,
                  //         ),
                  //       ),
                  //     ),
                  //   ],
                  // ),
                  SizedBox(height: 13.h),
                  Text(
                    "Fill the information to setup your restaurant",
                    style: TextStyle(
                      fontSize: 14.sp,
                      color: AppColors.textLightColor,
                    ),
                  ),
                  SizedBox(height: 13.h),

                  // Name
                  AuthTextField(
                    hintText: "Restaurant Name",
                    prefixIcon: Icons.restaurant_menu,
                    controller: _nameController,
                    validator: (v) =>
                        v == null || v.isEmpty ? 'Enter restaurant name' : null,
                  ),
                  SizedBox(height: 16.h),

                  // Description
                  AuthTextField(
                    hintText: "Description",
                    maxLines: 3,
                    controller: _descriptionController,
                    validator: (v) =>
                        v == null || v.isEmpty ? 'Enter description' : null,
                  ),
                  SizedBox(height: 16.h),

                  // Location
                  AuthTextField(
                    hintText: "Location",
                    prefixIcon: Icons.location_on_outlined,
                    controller: _locationController,
                    validator: (v) =>
                        v == null || v.isEmpty ? 'Enter location' : null,
                  ),
                  SizedBox(height: 16.h),

                  // Phone
                  AuthTextField(
                    hintText: "Phone Number",
                    prefixIcon: Icons.phone_outlined,
                    controller: _phoneController,
                    validator: (v) =>
                        v == null || v.isEmpty ? 'Enter phone number' : null,
                  ),
                  SizedBox(height: 20.h),

                  // Opening & Closing Times
                  Row(
                    children: [
                      Expanded(
                        child: AuthTextField(
                          hintText: "Opening Time",
                          prefixIcon: Icons.access_time,
                          controller: _openingTimeController,
                          validator: (v) => v == null || v.isEmpty
                              ? 'Enter opening time'
                              : null,
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: AuthTextField(
                          hintText: "Closing Time",
                          prefixIcon: Icons.access_time_filled,
                          controller: _closingTimeController,
                          validator: (v) => v == null || v.isEmpty
                              ? 'Enter closing time'
                              : null,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 16.h),

                  // Delivery Fee & Time (optional)
                  Row(
                    children: [
                      Expanded(
                        child: AuthTextField(
                          hintText: "Delivery Fee (Optional)",
                          prefixIcon: Icons.delivery_dining,
                          controller: _deliveryFeeController,
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: AuthTextField(
                          hintText: "Delivery Time (Optional)",
                          prefixIcon: Icons.timer_outlined,
                          controller: _deliveryTimeController,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 30.h),

                  // Create Button
                  AuthButton(
                    text: "Create Restaurant",
                    onPressed: () {
                      if (!isLoading) _submitForm();
                    },
                    isLoading: isLoading,
                  ),
                  SizedBox(height: 20.h),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
