import 'package:cookin/core/constants/app_colors.dart';
import 'package:cookin/features/chef/dashboard/pages/dashboard_page.dart';
import 'package:cookin/features/chef/menu/pages/menu_page.dart';
import 'package:cookin/features/chef/orders/pages/orders_page.dart';
import 'package:cookin/features/chef/products/pages/add_product_page.dart';
import 'package:cookin/features/chef/profile/pages/profile_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _currentIndex = 0;

  final List<Widget> _pages = [
    DashboardPage(),
    MenuPage(),
    Center(child: Text("data3")),
    OrdersPage(),
    ProfilePage(),
    // Center(child: Text("data5")),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xffF7F8F9),
      body: _pages[_currentIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: BottomNavigationBar(
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.transparent,
          elevation: 0,
          currentIndex: _currentIndex,
          onTap: (index) {
            if (index == 2) {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AddProductPage()),
              );
              return;
            }

            setState(() {
              _currentIndex = index;
            });
          },
          selectedItemColor: AppColors.primaryColor,
          unselectedItemColor: const Color(0xFFAFAFAF),
          showSelectedLabels: false,
          showUnselectedLabels: false,
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home_filled), label: ""),
            BottomNavigationBarItem(icon: Icon(Icons.menu), label: ""),
            BottomNavigationBarItem(
              icon: Icon(Icons.add_circle, size: 40),
              label: "",
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.receipt_outlined),
              label: "",
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline),
              label: "",
            ),
          ],
        ),
      ),
    );
  }
}

//
// class LocationSearchPhoton extends StatefulWidget {
//   const LocationSearchPhoton({super.key});
//
//   @override
//   _LocationSearchPhotonState createState() => _LocationSearchPhotonState();
// }
//
// class _LocationSearchPhotonState extends State<LocationSearchPhoton> {
//   List results = [];
//   final controller = TextEditingController();
//   Dio dio = Dio();
//   Timer? debounce;
//   MapController _mapController = MapController();
//
//   // المكان المختار
//   Map<String, dynamic>? selectedPlace;
//
//   void search(String query) {
//     if (debounce?.isActive ?? false) debounce!.cancel();
//
//     debounce = Timer(const Duration(milliseconds: 300), () async {
//       if (query.isEmpty) return;
//
//       final url =
//           'https://photon.komoot.io/api/?q=${Uri.encodeComponent(query)}&lang=en&limit=10&bbox=34.922,29.183,39.301,33.375';
//       try {
//         final response = await dio.get(
//           url,
//           options: Options(
//             headers: {
//               "User-Agent": "CookinApp/1.0 (your_email@example.com)",
//               // هنا يتم تحديد الـ User-Agent
//               "Accept": "application/json",
//             },
//           ),
//         );
//
//         setState(() {
//           results = response.data['features'];
//         });
//       } catch (e) {
//         print("Error: $e");
//       }
//     });
//   }
//
//   // الدالة لاستخراج اسم المكان بناءً على الإحداثيات
//   Future<void> getLocationName(LatLng latLng) async {
//     print("/////");
//     print(latLng.latitude);
//     final url =
//         'https://nominatim.openstreetmap.org/reverse?accept-language=en&lat=${latLng.latitude}&lon=${latLng.longitude}&format=json';
//     try {
//       final response = await dio.get(
//         url,
//         options: Options(
//           headers: {"User-Agent": "Cookin/1.0", "Accept": "application/json"},
//         ),
//       );
//       final placeName = response.data['display_name'] ?? 'Unknown location';
//       setState(() {
//         controller.text = placeName;
//       });
//     } catch (e) {
//       print("Error fetching place name: $e");
//     }
//   }
//
//   void selectPlace(Map<String, dynamic> feature) {
//     setState(() {
//       selectedPlace = feature;
//       final props = feature['properties'] ?? {};
//       controller.text =
//           "${props['name'] ?? '-'}, ${props['state'] ?? '-'}, ${props['country'] ?? '-'}";
//       results = [];
//     });
//     final coords = feature['geometry']['coordinates'];
//     final latLng = LatLng(coords[1], coords[0]);
//
//     _mapController.move(latLng, 15); // التحريك إلى الموقع
//   }
//
//   @override
//   void dispose() {
//     controller.dispose();
//     debounce?.cancel();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     LatLng? markerPosition;
//     if (selectedPlace != null) {
//       final coords = selectedPlace!['geometry']['coordinates'];
//       markerPosition = LatLng(coords[1], coords[0]); // lat, lon
//     }
//
//     return Column(
//       children: [
//         Padding(
//           padding: const EdgeInsets.all(16.0),
//           child: TextField(
//             controller: controller,
//             decoration: InputDecoration(
//               hintText: 'Enter city or region name',
//               border: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(12),
//               ),
//               suffixIcon: const Icon(Icons.search),
//             ),
//             onChanged: (val) => search(val),
//           ),
//         ),
//
//         // قائمة الاقتراحات
//         if (results.isNotEmpty)
//           Container(
//             margin: const EdgeInsets.symmetric(horizontal: 16),
//             padding: const EdgeInsets.all(4),
//             decoration: BoxDecoration(
//               border: Border.all(color: Colors.grey.shade300),
//               borderRadius: BorderRadius.circular(8),
//               color: Colors.white,
//             ),
//             constraints: const BoxConstraints(maxHeight: 250),
//             child: ListView.builder(
//               shrinkWrap: true,
//               itemCount: results.length,
//               itemBuilder: (context, index) {
//                 final item = results[index];
//                 final props = item['properties'] ?? {};
//                 return ListTile(
//                   title: Text(props['name'] ?? "-"),
//                   subtitle: Text(
//                     '${props['state'] ?? "-"}, ${props['country'] ?? "-"}',
//                   ),
//                   onTap: () => selectPlace(item),
//                 );
//               },
//             ),
//           ),
//
//         const SizedBox(height: 16),
//
//         // الخريطة
//         Expanded(
//           child: FlutterMap(
//             mapController: _mapController,
//             options: MapOptions(
//               initialCenter: markerPosition ?? LatLng(31.95, 35.91),
//               // الأردن تقريبا
//               initialZoom: 19,
//               onTap: (tapPosition, latLng) {
//                 getLocationName(latLng);
//               },
//             ),
//             children: [
//               TileLayer(
//                 urlTemplate: "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
//                 userAgentPackageName: 'com.cookin.cookin', // تحديد التطبيق
//               ),
//               if (markerPosition != null)
//                 MarkerLayer(
//                   markers: [
//                     Marker(
//                       point: markerPosition,
//                       width: 40,
//                       height: 40,
//                       child: const Icon(
//                         Icons.location_on,
//                         color: Colors.red,
//                         size: 40,
//                       ),
//                     ),
//                   ],
//                 ),
//             ],
//           ),
//         ),
//       ],
//     );
//   }
// }
