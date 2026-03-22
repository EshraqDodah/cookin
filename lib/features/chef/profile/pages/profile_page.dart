import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cookin/core/constants/app_colors.dart';
import 'package:cookin/features/auth/widgets/auth_button.dart';
import 'package:cookin/features/chef/restaurant/cubit/restaurant_cubit.dart';
import 'package:cookin/features/chef/restaurant/model/restaurant_model.dart';
import 'package:cookin/features/chef/restaurant/services/cloudinary_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final _formKey = GlobalKey<FormState>();
  XFile? _pickedImage;
  bool _isEditing = false;
  bool _isLoading = true;

  // Controllers
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _openingTimeController = TextEditingController();
  final TextEditingController _closingTimeController = TextEditingController();
  final TextEditingController _deliveryFeeController = TextEditingController();
  final TextEditingController _deliveryTimeController = TextEditingController();

  String _restaurantId = '';
  String _currentImageUrl = '';
  String _email = '';

  @override
  void initState() {
    super.initState();
    _loadRestaurantData();
    _loadUserEmail();
  }

  Future<void> _loadUserEmail() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      setState(() {
        _email = user.email ?? '';
      });
    }
  }

  Future<void> _loadRestaurantData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      final restaurantId = prefs.getString('restaurantId') ?? '';

      if (restaurantId.isEmpty) {
        final currentUser = FirebaseAuth.instance.currentUser;
        if (currentUser != null) {
          final restaurantSnapshot = await FirebaseFirestore.instance
              .collection('restaurants')
              .where('ownerId', isEqualTo: currentUser.uid)
              .limit(1)
              .get();

          if (restaurantSnapshot.docs.isNotEmpty) {
            _restaurantId = restaurantSnapshot.docs.first.id;
            await prefs.setString('restaurantId', _restaurantId);
          }
        }
      } else {
        _restaurantId = restaurantId;
      }

      if (_restaurantId.isNotEmpty) {
        final restaurantDoc = await FirebaseFirestore.instance
            .collection('restaurants')
            .doc(_restaurantId)
            .get();

        if (restaurantDoc.exists) {
          final data = restaurantDoc.data();
          _nameController.text = data?['name'] ?? '';
          _descriptionController.text = data?['description'] ?? '';
          _locationController.text = data?['location'] ?? '';
          _phoneController.text = data?['phone'] ?? '';
          _openingTimeController.text = data?['openingTime'] ?? '';
          _closingTimeController.text = data?['closingTime'] ?? '';
          _deliveryFeeController.text = data?['deliveryFee'] ?? '';
          _deliveryTimeController.text = data?['deliveryTime'] ?? '';
          _currentImageUrl = data?['imageUrl'] ?? '';
        }
      }
    } catch (e) {
      print('Error loading restaurant: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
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

  Future<void> _saveChanges() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      String? imageUrl = _currentImageUrl;

      if (_pickedImage != null) {
        imageUrl = await CloudinaryService().uploadImage(_pickedImage!);
      }

      final restaurant = Restaurant(
        id: _restaurantId,
        ownerId: FirebaseAuth.instance.currentUser?.uid ?? '',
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

      final cubit = context.read<RestaurantCubit>();
      await cubit.updateRestaurant(restaurant);

      setState(() {
        _isEditing = false;
        _currentImageUrl = imageUrl ?? '';
        _pickedImage = null;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Profile updated successfully'),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.r),
          ),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.r),
          ),
        ),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8F9),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : CustomScrollView(
              slivers: [
                /// Hero Image Header
                SliverAppBar(
                  expandedHeight: 280.h,
                  pinned: true,
                  floating: true,
                  backgroundColor: Colors.transparent,
                  elevation: 0,
                  flexibleSpace: Stack(
                    fit: StackFit.expand,
                    children: [
                      /// Background Image
                      Container(
                        decoration: BoxDecoration(
                          image:
                              (_pickedImage != null ||
                                  _currentImageUrl.isNotEmpty)
                              ? DecorationImage(
                                  image: _pickedImage != null
                                      ? FileImage(File(_pickedImage!.path))
                                      : NetworkImage(_currentImageUrl)
                                            as ImageProvider,
                                  fit: BoxFit.cover,
                                )
                              : null,
                          gradient:
                              (_pickedImage == null && _currentImageUrl.isEmpty)
                              ? LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    AppColors.primaryColor,
                                    AppColors.primaryColor.withOpacity(0.7),
                                  ],
                                )
                              : null,
                        ),
                        child:
                            (_pickedImage == null && _currentImageUrl.isEmpty)
                            ? Center(
                                child: Icon(
                                  Icons.restaurant,
                                  size: 80.sp,
                                  color: Colors.white.withOpacity(0.5),
                                ),
                              )
                            : Container(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      Colors.transparent,
                                      Colors.black.withOpacity(0.6),
                                    ],
                                  ),
                                ),
                              ),
                      ),

                      /// Edit Button
                      if (!_isEditing)
                        Positioned(
                          top: MediaQuery.of(context).padding.top + 16.h,
                          right: 16.w,
                          child: Container(
                            decoration: BoxDecoration(
                              color: AppColors.primaryColor,
                              borderRadius: BorderRadius.circular(30.r),
                              border: Border.all(
                                color: AppColors.primaryColor.withOpacity(0.3),
                                width: 2,
                              ),
                            ),
                            child: IconButton(
                              onPressed: () {
                                setState(() {
                                  _isEditing = true;
                                });
                              },
                              icon: Icon(
                                Icons.edit_outlined,
                                size: 20.sp,
                                color: AppColors.whiteColor,
                              ),
                            ),
                          ),
                        ),

                      /// Edit Image Button (only when editing)
                      if (_isEditing)
                        Positioned(
                          bottom: 20.h,
                          right: 20.w,
                          child: GestureDetector(
                            onTap: _pickImage,
                            child: Container(
                              padding: EdgeInsets.all(12.w),
                              decoration: BoxDecoration(
                                color: AppColors.primaryColor,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.2),
                                    blurRadius: 12,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Icon(
                                Icons.camera_alt,
                                size: 24.sp,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),

                      /// Restaurant Name Overlay
                      Positioned(
                        bottom: 20.h,
                        left: 20.w,
                        right: 20.w,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (!_isEditing)
                              Text(
                                _nameController.text.isEmpty
                                    ? "Restaurant Name"
                                    : _nameController.text,
                                style: TextStyle(
                                  fontSize: 28.sp,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                  shadows: [
                                    Shadow(
                                      color: Colors.black.withOpacity(0.3),
                                      blurRadius: 8,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                              ),
                            if (!_isEditing)
                              Text(
                                _locationController.text.isEmpty
                                    ? "Location"
                                    : _locationController.text,
                                style: TextStyle(
                                  fontSize: 14.sp,
                                  color: Colors.white.withOpacity(0.9),
                                  shadows: [
                                    Shadow(
                                      color: Colors.black.withOpacity(0.3),
                                      blurRadius: 4,
                                      offset: const Offset(0, 1),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                /// Content
                SliverPadding(
                  padding: EdgeInsets.all(24.w),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      /// Edit Mode Toggle (Visual)
                      if (_isEditing)
                        Container(
                          margin: EdgeInsets.only(bottom: 24.h),
                          padding: EdgeInsets.symmetric(
                            horizontal: 16.w,
                            vertical: 12.h,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primaryColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(16.r),
                            border: Border.all(
                              color: AppColors.primaryColor.withOpacity(0.3),
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.edit_note,
                                color: AppColors.primaryColor,
                                size: 20.sp,
                              ),
                              SizedBox(width: 12.w),
                              Expanded(
                                child: Text(
                                  "Editing Mode - Make your changes and save",
                                  style: TextStyle(
                                    fontSize: 13.sp,
                                    color: AppColors.primaryColor,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                      /// Form
                      Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildInfoCard(
                              title: "Restaurant Information",
                              icon: Icons.restaurant_menu,
                              children: [
                                _buildTextField(
                                  label: "Restaurant Name",
                                  controller: _nameController,
                                  icon: Icons.restaurant_menu,
                                  enabled: _isEditing,
                                ),
                                SizedBox(height: 16.h),
                                _buildTextField(
                                  label: "Description",
                                  controller: _descriptionController,
                                  icon: Icons.description_outlined,
                                  maxLines: 3,
                                  enabled: _isEditing,
                                ),
                                SizedBox(height: 16.h),
                                _buildTextField(
                                  label: "Location",
                                  controller: _locationController,
                                  icon: Icons.location_on_outlined,
                                  enabled: _isEditing,
                                ),
                                SizedBox(height: 16.h),
                                _buildTextField(
                                  label: "Phone Number",
                                  controller: _phoneController,
                                  icon: Icons.phone_outlined,
                                  enabled: _isEditing,
                                ),
                              ],
                            ),

                            SizedBox(height: 20.h),

                            _buildInfoCard(
                              title: "Operating Hours",
                              icon: Icons.access_time,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: _buildTextField(
                                        label: "Opening Time",
                                        controller: _openingTimeController,
                                        icon: Icons.access_time,
                                        enabled: _isEditing,
                                      ),
                                    ),
                                    SizedBox(width: 12.w),
                                    Expanded(
                                      child: _buildTextField(
                                        label: "Closing Time",
                                        controller: _closingTimeController,
                                        icon: Icons.access_time_filled,
                                        enabled: _isEditing,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),

                            SizedBox(height: 20.h),

                            _buildInfoCard(
                              title: "Delivery Information",
                              icon: Icons.delivery_dining,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: _buildTextField(
                                        label: "Delivery Fee",
                                        controller: _deliveryFeeController,
                                        icon: Icons.delivery_dining,
                                        enabled: _isEditing,
                                      ),
                                    ),
                                    SizedBox(width: 12.w),
                                    Expanded(
                                      child: _buildTextField(
                                        label: "Delivery Time",
                                        controller: _deliveryTimeController,
                                        icon: Icons.timer_outlined,
                                        enabled: _isEditing,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),

                            SizedBox(height: 20.h),

                            _buildInfoCard(
                              title: "Account Information",
                              icon: Icons.account_circle,
                              children: [
                                Container(
                                  padding: EdgeInsets.all(16.w),
                                  decoration: BoxDecoration(
                                    color: const Color(0xffF6F6F6),
                                    borderRadius: BorderRadius.circular(16.r),
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 48.w,
                                        height: 48.w,
                                        decoration: BoxDecoration(
                                          color: AppColors.primaryColor
                                              .withOpacity(0.1),
                                          borderRadius: BorderRadius.circular(
                                            14.r,
                                          ),
                                        ),
                                        child: Icon(
                                          Icons.email_outlined,
                                          size: 24.sp,
                                          color: AppColors.primaryColor,
                                        ),
                                      ),
                                      SizedBox(width: 16.w),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              "Email Address",
                                              style: TextStyle(
                                                fontSize: 12.sp,
                                                color: Colors.grey.shade600,
                                              ),
                                            ),
                                            SizedBox(height: 4.h),
                                            Text(
                                              _email,
                                              style: TextStyle(
                                                fontSize: 14.sp,
                                                fontWeight: FontWeight.w600,
                                                color: AppColors.textColor,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                if (_isEditing)
                                  Padding(
                                    padding: EdgeInsets.only(top: 12.h),
                                    child: InkWell(
                                      onTap: () {
                                        // TODO: Change password
                                      },
                                      child: Container(
                                        padding: EdgeInsets.all(16.w),
                                        decoration: BoxDecoration(
                                          color: const Color(0xffF6F6F6),
                                          borderRadius: BorderRadius.circular(
                                            16.r,
                                          ),
                                        ),
                                        child: Row(
                                          children: [
                                            Icon(
                                              Icons.lock_outline,
                                              size: 20.sp,
                                              color: AppColors.primaryColor,
                                            ),
                                            SizedBox(width: 12.w),
                                            Text(
                                              "Change Password",
                                              style: TextStyle(
                                                fontSize: 14.sp,
                                                color: AppColors.primaryColor,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                            const Spacer(),
                                            Icon(
                                              Icons.arrow_forward_ios,
                                              size: 14.sp,
                                              color: Colors.grey.shade400,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),

                            SizedBox(height: 30.h),

                            if (_isEditing)
                              AuthButton(
                                text: "Save Changes",
                                onPressed: _saveChanges,
                                isLoading: _isLoading,
                              ),

                            SizedBox(height: 30.h),
                          ],
                        ),
                      ),
                    ]),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildInfoCard({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36.w,
                height: 36.w,
                decoration: BoxDecoration(
                  color: AppColors.primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Icon(icon, size: 20.sp, color: AppColors.primaryColor),
              ),
              SizedBox(width: 12.w),
              Text(
                title,
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textColor,
                ),
              ),
            ],
          ),
          SizedBox(height: 20.h),
          ...children,
        ],
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    int maxLines = 1,
    bool enabled = true,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 13.sp,
            color: Colors.grey.shade600,
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(height: 8.h),
        Container(
          decoration: BoxDecoration(
            color: enabled ? Colors.white : const Color(0xffF6F6F6),
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(color: Colors.grey.shade200, width: 1.5),
          ),
          child: TextFormField(
            controller: controller,
            enabled: enabled,
            maxLines: maxLines,
            style: TextStyle(fontSize: 14.sp, color: AppColors.textColor),
            decoration: InputDecoration(
              hintText: "Enter $label",
              hintStyle: TextStyle(
                fontSize: 14.sp,
                color: Colors.grey.shade400,
              ),
              prefixIcon: Icon(
                icon,
                size: 20.sp,
                color: enabled ? AppColors.primaryColor : Colors.grey.shade500,
              ),
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(
                horizontal: 16.w,
                vertical: 14.h,
              ),
            ),
            validator: enabled
                ? (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter $label';
                    }
                    return null;
                  }
                : null,
          ),
        ),
      ],
    );
  }
}
