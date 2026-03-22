// import 'package:cookin/core/constants/app_colors.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
//
// class AddProductPage extends StatefulWidget {
//   const AddProductPage({super.key});
//
//   @override
//   State<AddProductPage> createState() => _AddProductPageState();
// }
//
// class _AddProductPageState extends State<AddProductPage> {
//   final _formKey = GlobalKey<FormState>();
//
//   String name = "";
//   double price = 0.0;
//   String category = "Breakfast";
//   bool hasDelivery = true;
//   bool hasPickup = false;
//   String imageUrl = "";
//
//   final List<String> categories = ["Breakfast", "Lunch", "Dinner"];
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: AppColors.whiteColor,
//       appBar: AppBar(
//         backgroundColor: AppColors.whiteColor,
//         elevation: 0,
//         leading: IconButton(
//           icon: Icon(
//             Icons.arrow_back_ios_new_rounded,
//             color: AppColors.textColor,
//           ),
//           onPressed: () => Navigator.pop(context),
//         ),
//         title: Text(
//           "Add New Product",
//           style: TextStyle(
//             fontSize: 18.sp,
//             fontWeight: FontWeight.bold,
//             color: AppColors.textColor,
//           ),
//         ),
//       ),
//       body: SafeArea(
//         child: SingleChildScrollView(
//           padding: EdgeInsets.all(24.w),
//           child: Form(
//             key: _formKey,
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 /// NAME
//                 Text(
//                   "Product Name",
//                   style: TextStyle(
//                     fontSize: 14.sp,
//                     fontWeight: FontWeight.w600,
//                   ),
//                 ),
//                 SizedBox(height: 8.h),
//                 TextFormField(
//                   decoration: InputDecoration(
//                     hintText: "Enter product name",
//                     filled: true,
//                     fillColor: const Color(0xffF7F8F9),
//                     border: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(16.r),
//                       borderSide: BorderSide.none,
//                     ),
//                   ),
//                   onSaved: (val) => name = val ?? "",
//                   validator: (val) => val == null || val.isEmpty
//                       ? "Please enter product name"
//                       : null,
//                 ),
//                 SizedBox(height: 16.h),
//
//                 /// PRICE
//                 Text(
//                   "Price (\$)",
//                   style: TextStyle(
//                     fontSize: 14.sp,
//                     fontWeight: FontWeight.w600,
//                   ),
//                 ),
//                 SizedBox(height: 8.h),
//                 TextFormField(
//                   keyboardType: TextInputType.number,
//                   decoration: InputDecoration(
//                     hintText: "Enter price",
//                     filled: true,
//                     fillColor: const Color(0xffF7F8F9),
//                     border: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(16.r),
//                       borderSide: BorderSide.none,
//                     ),
//                   ),
//                   onSaved: (val) => price = double.tryParse(val ?? "0") ?? 0.0,
//                   validator: (val) =>
//                       val == null || val.isEmpty ? "Please enter price" : null,
//                 ),
//                 SizedBox(height: 16.h),
//
//                 /// CATEGORY
//                 Text(
//                   "Category",
//                   style: TextStyle(
//                     fontSize: 14.sp,
//                     fontWeight: FontWeight.w600,
//                   ),
//                 ),
//                 SizedBox(height: 8.h),
//                 DropdownButtonFormField<String>(
//                   value: category,
//                   items: categories
//                       .map((e) => DropdownMenuItem(value: e, child: Text(e)))
//                       .toList(),
//                   onChanged: (val) => setState(() => category = val!),
//                   decoration: InputDecoration(
//                     filled: true,
//                     fillColor: const Color(0xffF7F8F9),
//                     border: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(16.r),
//                       borderSide: BorderSide.none,
//                     ),
//                   ),
//                 ),
//                 SizedBox(height: 16.h),
//
//                 /// IMAGE URL
//                 Text(
//                   "Image URL",
//                   style: TextStyle(
//                     fontSize: 14.sp,
//                     fontWeight: FontWeight.w600,
//                   ),
//                 ),
//                 SizedBox(height: 8.h),
//                 TextFormField(
//                   decoration: InputDecoration(
//                     hintText: "Enter image URL",
//                     filled: true,
//                     fillColor: const Color(0xffF7F8F9),
//                     border: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(16.r),
//                       borderSide: BorderSide.none,
//                     ),
//                   ),
//                   onSaved: (val) => imageUrl = val ?? "",
//                   validator: (val) => val == null || val.isEmpty
//                       ? "Please enter image URL"
//                       : null,
//                 ),
//                 SizedBox(height: 16.h),
//
//                 /// DELIVERY / PICKUP
//                 Row(
//                   children: [
//                     Expanded(
//                       child: CheckboxListTile(
//                         title: Text("Delivery"),
//                         value: hasDelivery,
//                         onChanged: (val) => setState(() => hasDelivery = val!),
//                       ),
//                     ),
//                     Expanded(
//                       child: CheckboxListTile(
//                         title: Text("Pickup"),
//                         value: hasPickup,
//                         onChanged: (val) => setState(() => hasPickup = val!),
//                       ),
//                     ),
//                   ],
//                 ),
//                 SizedBox(height: 24.h),
//
//                 /// SAVE BUTTON
//                 SizedBox(
//                   width: double.infinity,
//                   child: ElevatedButton(
//                     onPressed: _saveProduct,
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: AppColors.primaryColor,
//                       padding: EdgeInsets.symmetric(vertical: 16.h),
//                       shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(16.r),
//                       ),
//                     ),
//                     child: Text(
//                       "Save Product",
//                       style: TextStyle(
//                         fontSize: 16.sp,
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
//
//   void _saveProduct() {
//     if (_formKey.currentState!.validate()) {
//       _formKey.currentState!.save();
//
//       // هنا تضيف المنتج للقائمة أو DB
//       final newProduct = {
//         'id': DateTime.now().millisecondsSinceEpoch.toString(),
//         'name': name,
//         'price': price,
//         'category': category,
//         'rating': 0.0,
//         'reviews': 0,
//         'hasDelivery': hasDelivery,
//         'hasPickup': hasPickup,
//         'image': imageUrl,
//       };
//
//       Navigator.pop(context, newProduct); // ترجع المنتج للصفحة السابقة
//     }
//   }
// }

// import 'dart:io';
//
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:cookin/core/constants/app_colors.dart';
// import 'package:cookin/features/auth/widgets/auth_button.dart';
// import 'package:cookin/features/chef/products/models/product_model.dart';
// import 'package:cookin/features/chef/restaurant/services/cloudinary_service.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:image_picker/image_picker.dart';
//
// class AddProductPage extends StatefulWidget {
//   const AddProductPage({super.key});
//
//   @override
//   State<AddProductPage> createState() => _AddProductPageState();
// }
//
// class _AddProductPageState extends State<AddProductPage> {
//   final _formKey = GlobalKey<FormState>();
//
//   final nameController = TextEditingController();
//   final priceController = TextEditingController();
//   final descController = TextEditingController();
//   final prepController = TextEditingController();
//
//   bool isDelivery = true;
//   bool isPickup = true;
//   bool isAvailable = true;
//
//   XFile? _pickedImage;
//   List<Map<String, dynamic>> categories = [];
//   String? selectedCategoryId;
//
//   @override
//   void initState() {
//     super.initState();
//     fetchCategories();
//   }
//
//   Future<void> fetchCategories() async {
//     final snapshot = await FirebaseFirestore.instance
//         .collection('categories')
//         .get();
//
//     final fetched = snapshot.docs.map((doc) {
//       return {'id': doc.id, 'name': doc['name'] ?? ''};
//     }).toList();
//
//     setState(() {
//       categories = fetched;
//     });
//   }
//
//   Future<void> _pickImage() async {
//     final picker = ImagePicker();
//     final image = await picker.pickImage(source: ImageSource.gallery);
//     if (image != null) {
//       setState(() {
//         _pickedImage = image;
//       });
//     }
//   }
//
//   Future<void> _saveProduct() async {
//     if (!_formKey.currentState!.validate()) return;
//
//     final currentUser = FirebaseAuth.instance.currentUser!;
//
//     final restaurantSnapshot = await FirebaseFirestore.instance
//         .collection('restaurants')
//         .where('ownerId', isEqualTo: currentUser.uid)
//         .limit(1)
//         .get();
//
//     if (restaurantSnapshot.docs.isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text('No restaurant found for current user')),
//       );
//       return;
//     }
//
//     final restaurantId = restaurantSnapshot.docs.first.id;
//
//     String? imageUrl;
//     if (_pickedImage != null) {
//       imageUrl = await CloudinaryService().uploadImage(_pickedImage!);
//     }
//
//     // 3️⃣ إنشاء كائن Product
//     final product = Product(
//       id: '',
//       // سيحدد Firestore ID تلقائيًا
//       name: nameController.text.trim(),
//       price: double.parse(priceController.text.trim()),
//       description: descController.text.trim(),
//       categoryId: selectedCategoryId!,
//       availableFor: {'delivery': isDelivery, 'pickup': isPickup},
//       prepTime: int.parse(prepController.text.trim()),
//       isAvailable: isAvailable,
//       imageUrl: imageUrl ?? '',
//       createdAt: Timestamp.now(),
//       ownerId: currentUser.uid,
//       restaurantId: restaurantId,
//     );
//
//     // 4️⃣ إضافة المنتج إلى Firestore
//     final docRef = await FirebaseFirestore.instance
//         .collection('products')
//         .add(product.toMap());
//
//     // 5️⃣ تحديث الـ ID داخل الكائن (اختياري)
//     product.id = docRef.id;
//
//     // 6️⃣ إظهار رسالة نجاح والعودة للخلف
//     Navigator.pop(context);
//     ScaffoldMessenger.of(
//       context,
//     ).showSnackBar(const SnackBar(content: Text('Item added successfully!')));
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.white,
//
//       body: SingleChildScrollView(
//         padding: EdgeInsets.all(24.w),
//
//         child: Form(
//           key: _formKey,
//
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               /// Title
//               Padding(
//                 padding: EdgeInsets.symmetric(vertical: 24.0.w),
//                 child: Row(
//                   children: [
//                     InkWell(
//                       onTap: () => Navigator.pop(context),
//                       child: Container(
//                         width: 50.r,
//                         height: 50.r,
//                         decoration: const BoxDecoration(
//                           color: Color(0xffECF0F4),
//                           shape: BoxShape.circle,
//                         ),
//                         child: Icon(
//                           Icons.arrow_back_ios_new_rounded,
//                           size: 20.sp,
//                         ),
//                       ),
//                     ),
//
//                     SizedBox(width: 18.w),
//
//                     Text(
//                       'My Food List',
//                       style: TextStyle(
//                         fontSize: 18.sp,
//                         fontWeight: FontWeight.bold,
//                         color: AppColors.textColor,
//                       ),
//                     ),
//
//                     const Spacer(),
//
//                     Text(
//                       'RESET',
//                       style: TextStyle(
//                         fontSize: 14.sp,
//                         color: AppColors.primaryColor,
//                       ),
//                     ),
//                     // Container(
//                     //   width: 50.r,
//                     //   height: 50.r,
//                     //   decoration: const BoxDecoration(
//                     //     color: Color(0xffECF0F4),
//                     //     shape: BoxShape.circle,
//                     //   ),
//                     //   child: Icon(
//                     //     Icons.search,
//                     //     size: 22.sp,
//                     //     color: AppColors.textColor,
//                     //   ),
//                     // ),
//                   ],
//                 ),
//               ),
//
//               /// Image Upload
//               Center(
//                 child: InkWell(
//                   onTap: _pickImage, // عند الضغط يفتح المعرض
//                   child: Container(
//                     width: double.infinity,
//                     height: 150.w,
//                     decoration: BoxDecoration(
//                       color: Colors.grey.shade200,
//                       borderRadius: BorderRadius.circular(20.r),
//                     ),
//                     child: _pickedImage == null
//                         ? Column(
//                             mainAxisAlignment: MainAxisAlignment.center,
//                             children: [
//                               Icon(
//                                 Icons.cloud_upload,
//                                 size: 40.sp,
//                                 color: Colors.grey,
//                               ),
//                               SizedBox(height: 8.h),
//                               Text(
//                                 'Upload Image',
//                                 style: TextStyle(
//                                   color: Colors.grey,
//                                   fontSize: 14.sp,
//                                 ),
//                               ),
//                             ],
//                           )
//                         : ClipRRect(
//                             borderRadius: BorderRadius.circular(20.r),
//                             child: Image.file(
//                               File(_pickedImage!.path),
//                               width: double.infinity,
//                               height: 150.w,
//                               fit: BoxFit.cover,
//                             ),
//                           ),
//                   ),
//                 ),
//               ),
//
//               SizedBox(height: 24.h),
//
//               /// Item Name
//               _buildLabel('Item Name'),
//               SizedBox(height: 8.h),
//               _buildTextField(
//                 'Enter item name',
//                 controller: nameController,
//                 validator: (value) {
//                   if (value == null || value.isEmpty) {
//                     return 'Item name is required';
//                   }
//                   if (value.length < 3) {
//                     return 'Minimum 3 characters';
//                   }
//                   return null;
//                 },
//               ),
//
//               SizedBox(height: 16.h),
//
//               /// Price
//               _buildLabel('Price'),
//               SizedBox(height: 8.h),
//               _buildTextField(
//                 'Enter price',
//                 isNumber: true,
//                 controller: priceController,
//                 validator: (value) {
//                   if (value == null || value.isEmpty) {
//                     return 'Price is required';
//                   }
//                   if (double.tryParse(value) == null) {
//                     return 'Enter valid number';
//                   }
//                   return null;
//                 },
//               ),
//
//               SizedBox(height: 16.h),
//
//               /// Category
//               _buildLabel('Category'),
//               SizedBox(height: 8.h),
//
//               DropdownButtonFormField<String>(
//                 value: selectedCategoryId,
//                 isExpanded: true,
//                 menuMaxHeight: 250.h,
//                 decoration: InputDecoration(
//                   filled: true,
//                   fillColor: Colors.grey.shade100,
//                   border: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(10.r),
//                   ),
//                   contentPadding: EdgeInsets.symmetric(
//                     horizontal: 16.w,
//                     vertical: 14.h,
//                   ),
//                 ),
//                 icon: Icon(
//                   Icons.keyboard_arrow_down_rounded,
//                   color: AppColors.primaryColor,
//                 ),
//                 dropdownColor: Colors.white,
//                 borderRadius: BorderRadius.circular(12.r),
//                 items: categories.map((cat) {
//                   return DropdownMenuItem(
//                     value: cat['id'] as String,
//                     child: Text(cat['name']),
//                   );
//                 }).toList(),
//                 onChanged: (value) {
//                   setState(() {
//                     selectedCategoryId = value; // تخزين ID وليس الاسم
//                   });
//                 },
//                 validator: (value) {
//                   if (value == null) return 'Please select category';
//                   return null;
//                 },
//                 hint: const Text('Select category'),
//               ),
//
//               SizedBox(height: 16.h),
//
//               /// Description
//               _buildLabel('Description'),
//               SizedBox(height: 8.h),
//               _buildTextField(
//                 'Enter description',
//                 controller: descController,
//                 maxLines: 3,
//                 validator: (value) {
//                   if (value == null || value.isEmpty) {
//                     return 'Description required';
//                   }
//                   return null;
//                 },
//               ),
//
//               SizedBox(height: 16.h),
//
//               /// Delivery / Pickup
//               _buildLabel('Available for'),
//               SizedBox(height: 8.h),
//
//               Container(
//                 padding: EdgeInsets.all(16.w),
//                 decoration: BoxDecoration(
//                   border: Border.all(color: Colors.grey.shade300),
//                   borderRadius: BorderRadius.circular(12.r),
//                 ),
//
//                 child: Column(
//                   children: [
//                     /// Delivery
//                     Row(
//                       children: [
//                         Checkbox(
//                           value: isDelivery,
//                           onChanged: (value) {
//                             setState(() {
//                               isDelivery = value ?? true;
//                             });
//                           },
//                           activeColor: AppColors.primaryColor,
//                         ),
//
//                         Expanded(
//                           child: Text(
//                             'Delivery',
//                             style: TextStyle(
//                               fontSize: 14.sp,
//                               color: AppColors.textColor,
//                             ),
//                           ),
//                         ),
//
//                         Icon(
//                           Icons.delivery_dining,
//                           color: AppColors.primaryColor,
//                         ),
//                       ],
//                     ),
//
//                     Divider(height: 16.h),
//
//                     /// Pickup
//                     Row(
//                       children: [
//                         Checkbox(
//                           value: isPickup,
//                           onChanged: (value) {
//                             setState(() {
//                               isPickup = value ?? true;
//                             });
//                           },
//                           activeColor: AppColors.primaryColor,
//                         ),
//
//                         Expanded(
//                           child: Text(
//                             'Pickup',
//                             style: TextStyle(
//                               fontSize: 14.sp,
//                               color: AppColors.textColor,
//                             ),
//                           ),
//                         ),
//
//                         Icon(Icons.storefront, color: Colors.green),
//                       ],
//                     ),
//                   ],
//                 ),
//               ),
//
//               SizedBox(height: 16.h),
//
//               /// Prep Time + Availability
//               Row(
//                 children: [
//                   Expanded(child: _buildLabel('Prep Time (min)')),
//                   SizedBox(width: 30.w),
//                   Expanded(child: _buildLabel('Available')),
//                 ],
//               ),
//
//               SizedBox(height: 8.h),
//
//               Row(
//                 children: [
//                   SizedBox(
//                     width: 120.w,
//                     child: _buildTextField(
//                       '30',
//                       isNumber: true,
//                       controller: prepController,
//                     ),
//                   ),
//
//                   SizedBox(width: 25.w),
//
//                   SizedBox(
//                     width: 100.w,
//                     child: SwitchListTile(
//                       value: isAvailable,
//                       onChanged: (value) {
//                         setState(() {
//                           isAvailable = value;
//                         });
//                       },
//                       activeColor: Colors.white,
//                       activeTrackColor: AppColors.primaryColor,
//                       inactiveThumbColor: Colors.grey,
//                       title: const Text(''),
//                       contentPadding: EdgeInsets.zero,
//                     ),
//                   ),
//                 ],
//               ),
//
//               SizedBox(height: 32.h),
//
//               /// Save Button
//               AuthButton(
//                 text: "Save Changes",
//                 onPressed: () {
//                   _saveProduct();
//                 },
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildLabel(String text) {
//     return Text(
//       text,
//       style: TextStyle(
//         fontSize: 14.sp,
//         fontWeight: FontWeight.w600,
//         color: AppColors.textColor,
//       ),
//     );
//   }
//
//   Widget _buildTextField(
//     String hint, {
//     bool isNumber = false,
//     int maxLines = 1,
//     TextEditingController? controller,
//     String? Function(String?)? validator,
//   }) {
//     return TextFormField(
//       controller: controller,
//       keyboardType: isNumber ? TextInputType.number : TextInputType.text,
//       validator: validator,
//       maxLines: maxLines,
//
//       decoration: InputDecoration(
//         hintText: hint,
//         filled: true,
//         fillColor: Colors.grey.shade100,
//
//         border: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(10.r),
//           borderSide: BorderSide(color: Colors.grey.shade300),
//         ),
//
//         enabledBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(10.r),
//           borderSide: BorderSide(color: Colors.grey.shade300),
//         ),
//
//         focusedBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(10.r),
//           borderSide: BorderSide(color: AppColors.primaryColor, width: 1.2),
//         ),
//
//         errorBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(10.r),
//           borderSide: const BorderSide(color: Colors.red),
//         ),
//
//         focusedErrorBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(10.r),
//           borderSide: const BorderSide(color: Colors.red),
//         ),
//
//         contentPadding: EdgeInsets.symmetric(
//           horizontal: 16.w,
//           vertical: maxLines > 1 ? 16.h : 14.h,
//         ),
//       ),
//     );
//   }
// }
import 'dart:io';

import 'package:cookin/core/constants/app_colors.dart';
import 'package:cookin/features/auth/widgets/auth_button.dart';
import 'package:cookin/features/chef/products/cubit/product_cubit.dart';
import 'package:cookin/features/chef/products/cubit/product_state.dart';
import 'package:cookin/features/chef/products/models/product_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';

class EditProductPage extends StatefulWidget {
  final Product product;

  const EditProductPage({super.key, required this.product});

  @override
  State<EditProductPage> createState() => _EditProductPageState();
}

class _EditProductPageState extends State<EditProductPage> {
  final _formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final priceController = TextEditingController();
  final descController = TextEditingController();
  final prepController = TextEditingController();

  bool isDelivery = true;
  bool isPickup = true;
  bool isAvailable = true;

  XFile? _pickedImage;
  String? selectedCategoryId;

  @override
  void initState() {
    super.initState();

    nameController.text = widget.product.name;
    priceController.text = widget.product.price.toString();
    descController.text = widget.product.description;
    prepController.text = widget.product.prepTime.toString();

    isDelivery = widget.product.availableFor['delivery'] ?? true;
    isPickup = widget.product.availableFor['pickup'] ?? true;
    isAvailable = widget.product.isAvailable;

    selectedCategoryId = widget.product.categoryId;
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

  void _updateProduct(BuildContext context) {
    if (!_formKey.currentState!.validate()) return;

    final updatedProduct = Product(
      id: widget.product.id,
      name: nameController.text.trim(),
      price: double.parse(priceController.text.trim()),
      description: descController.text.trim(),
      categoryId: selectedCategoryId!,
      availableFor: {'delivery': isDelivery, 'pickup': isPickup},
      prepTime: int.parse(prepController.text.trim()),
      isAvailable: isAvailable,
      imageUrl: widget.product.imageUrl,
      createdAt: widget.product.createdAt,
      ownerId: widget.product.ownerId,
      restaurantId: widget.product.restaurantId,
    );

    context.read<ProductCubit>().updateProduct(
      product: updatedProduct,
      image: _pickedImage,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ProductCubit()..fetchCategories(),
      child: BlocConsumer<ProductCubit, ProductState>(
        listener: (context, state) {
          if (state is ProductSaved) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Product updated successfully!')),
            );

            Navigator.pop(context);
          }

          if (state is ProductError) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.message)));
          }

          if (state is ProductCategoriesLoaded) {
            if (selectedCategoryId == null && state.categories.isNotEmpty) {
              selectedCategoryId = state.categories.first['id'];
            }
          }
        },
        builder: (context, state) {
          final categories = state is ProductCategoriesLoaded
              ? state.categories
              : [];

          final isLoading = state is ProductLoading;

          return Scaffold(
            backgroundColor: Colors.white,
            body: SingleChildScrollView(
              padding: EdgeInsets.all(24.w),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    /// Title
                    Padding(
                      padding: EdgeInsets.symmetric(vertical: 24.0.w),
                      child: Row(
                        children: [
                          InkWell(
                            onTap: () => Navigator.pop(context),
                            child: Container(
                              width: 50.r,
                              height: 50.r,
                              decoration: const BoxDecoration(
                                color: Color(0xffECF0F4),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.arrow_back_ios_new_rounded,
                                size: 20.sp,
                              ),
                            ),
                          ),

                          SizedBox(width: 18.w),

                          Text(
                            'My Food List',
                            style: TextStyle(
                              fontSize: 18.sp,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textColor,
                            ),
                          ),

                          const Spacer(),

                          Text(
                            'RESET',
                            style: TextStyle(
                              fontSize: 14.sp,
                              color: AppColors.primaryColor,
                            ),
                          ),
                        ],
                      ),
                    ),

                    Center(
                      child: InkWell(
                        onTap: _pickImage,
                        child: Container(
                          width: double.infinity,
                          height: 150.w,
                          decoration: BoxDecoration(
                            color: Colors.grey.shade200,
                            borderRadius: BorderRadius.circular(20.r),
                          ),
                          child: _pickedImage == null
                              ? Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.cloud_upload,
                                      size: 40.sp,
                                      color: Colors.grey,
                                    ),
                                    SizedBox(height: 8.h),
                                    Text(
                                      'Upload Image',
                                      style: TextStyle(
                                        color: Colors.grey,
                                        fontSize: 14.sp,
                                      ),
                                    ),
                                  ],
                                )
                              : ClipRRect(
                                  borderRadius: BorderRadius.circular(20.r),
                                  child: Image.file(
                                    File(_pickedImage!.path),
                                    width: double.infinity,
                                    height: 150.w,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                        ),
                      ),
                    ),

                    SizedBox(height: 24.h),

                    /// Item Name
                    _buildLabel('Item Name'),
                    SizedBox(height: 8.h),
                    _buildTextField(
                      'Enter item name',
                      controller: nameController,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Item name is required';
                        }
                        if (value.length < 3) {
                          return 'Minimum 3 characters';
                        }
                        return null;
                      },
                    ),

                    SizedBox(height: 16.h),

                    /// Price
                    _buildLabel('Price'),
                    SizedBox(height: 8.h),
                    _buildTextField(
                      'Enter price',
                      isNumber: true,
                      controller: priceController,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Price is required';
                        }
                        if (double.tryParse(value) == null) {
                          return 'Enter valid number';
                        }
                        return null;
                      },
                    ),

                    SizedBox(height: 16.h),

                    /// Category
                    _buildLabel('Category'),
                    SizedBox(height: 8.h),

                    DropdownButtonFormField<String>(
                      value: selectedCategoryId,
                      isExpanded: true,
                      menuMaxHeight: 250.h,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: Colors.grey.shade100,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10.r),
                        ),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 16.w,
                          vertical: 14.h,
                        ),
                      ),
                      icon: Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color: AppColors.primaryColor,
                      ),
                      dropdownColor: Colors.white,
                      borderRadius: BorderRadius.circular(12.r),
                      items: categories.map((cat) {
                        return DropdownMenuItem<String>(
                          value: cat['id'] as String,
                          child: Text(cat['name'] as String),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          selectedCategoryId = value;
                        });
                      },
                      validator: (value) {
                        if (value == null) return 'Please select category';
                        return null;
                      },
                      hint: const Text('Select category'),
                    ),

                    SizedBox(height: 16.h),

                    /// Description
                    _buildLabel('Description'),
                    SizedBox(height: 8.h),
                    _buildTextField(
                      'Enter description',
                      controller: descController,
                      maxLines: 3,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Description required';
                        }
                        return null;
                      },
                    ),

                    SizedBox(height: 16.h),

                    /// Delivery / Pickup
                    _buildLabel('Available for'),
                    SizedBox(height: 8.h),

                    Container(
                      padding: EdgeInsets.all(16.w),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Checkbox(
                                value: isDelivery,
                                onChanged: (value) {
                                  setState(() {
                                    isDelivery = value ?? true;
                                  });
                                },
                                activeColor: AppColors.primaryColor,
                              ),
                              Expanded(
                                child: Text(
                                  'Delivery',
                                  style: TextStyle(
                                    fontSize: 14.sp,
                                    color: AppColors.textColor,
                                  ),
                                ),
                              ),
                              Icon(
                                Icons.delivery_dining,
                                color: AppColors.primaryColor,
                              ),
                            ],
                          ),

                          Divider(height: 16.h),

                          Row(
                            children: [
                              Checkbox(
                                value: isPickup,
                                onChanged: (value) {
                                  setState(() {
                                    isPickup = value ?? true;
                                  });
                                },
                                activeColor: AppColors.primaryColor,
                              ),
                              Expanded(
                                child: Text(
                                  'Pickup',
                                  style: TextStyle(
                                    fontSize: 14.sp,
                                    color: AppColors.textColor,
                                  ),
                                ),
                              ),
                              Icon(Icons.storefront, color: Colors.green),
                            ],
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 16.h),

                    /// Prep Time + Availability
                    Row(
                      children: [
                        Expanded(child: _buildLabel('Prep Time (min)')),
                        SizedBox(width: 30.w),
                        Expanded(child: _buildLabel('Available')),
                      ],
                    ),

                    SizedBox(height: 8.h),

                    Row(
                      children: [
                        SizedBox(
                          width: 120.w,
                          child: _buildTextField(
                            '30',
                            isNumber: true,
                            controller: prepController,
                          ),
                        ),

                        SizedBox(width: 25.w),

                        SizedBox(
                          width: 100.w,
                          child: SwitchListTile(
                            value: isAvailable,
                            onChanged: (value) {
                              setState(() {
                                isAvailable = value;
                              });
                            },
                            activeColor: Colors.white,
                            activeTrackColor: AppColors.primaryColor,
                            inactiveThumbColor: Colors.grey,
                            title: const Text(''),
                            contentPadding: EdgeInsets.zero,
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: 32.h),

                    /// Save Button
                    AuthButton(
                      text: "Update Product",
                      isLoading: isLoading,
                      onPressed: () => _updateProduct(context),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 14.sp,
        fontWeight: FontWeight.w600,
        color: AppColors.textColor,
      ),
    );
  }

  Widget _buildTextField(
    String hint, {
    bool isNumber = false,
    int maxLines = 1,
    TextEditingController? controller,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      validator: validator,
      maxLines: maxLines,
      decoration: InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: Colors.grey.shade100,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10.r)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10.r),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10.r),
          borderSide: BorderSide(color: AppColors.primaryColor, width: 1.2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10.r),
          borderSide: const BorderSide(color: Colors.red),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10.r),
          borderSide: const BorderSide(color: Colors.red),
        ),
        contentPadding: EdgeInsets.symmetric(
          horizontal: 16.w,
          vertical: maxLines > 1 ? 16.h : 14.h,
        ),
      ),
    );
  }
}
