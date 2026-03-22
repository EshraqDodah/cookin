import 'dart:async';

import 'package:cookin/core/constants/app_colors.dart';
import 'package:cookin/features/customer/home/pages/bottom_navbar.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:latlong2/latlong.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocationSelectionPage extends StatefulWidget {
  const LocationSelectionPage({super.key});

  @override
  State<LocationSelectionPage> createState() => _LocationSelectionPageState();
}

class _LocationSelectionPageState extends State<LocationSelectionPage> {
  List<Map<String, dynamic>> results = [];
  final TextEditingController controller = TextEditingController();
  final Dio dio = Dio();
  Timer? debounce;
  final MapController mapController = MapController();

  Map<String, dynamic>? selectedPlace;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadSavedLocation();
  }

  Future<void> _loadSavedLocation() async {
    final prefs = await SharedPreferences.getInstance();
    final savedLat = prefs.getDouble('user_latitude');
    final savedLng = prefs.getDouble('user_longitude');
    final savedAddress = prefs.getString('user_address');

    if (savedLat != null && savedLng != null && savedAddress != null) {
      setState(() {
        selectedPlace = {
          'geometry': {
            'coordinates': [savedLng, savedLat],
          },
          'properties': {'display_name': savedAddress},
        };
        controller.text = savedAddress;
      });

      mapController.move(LatLng(savedLat, savedLng), 15);
    }
  }

  Future<void> _saveLocation() async {
    if (selectedPlace == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a location first'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      final coords = selectedPlace!['geometry']['coordinates'];
      final lat = coords[1];
      final lng = coords[0];
      final address = controller.text;

      final prefs = await SharedPreferences.getInstance();
      await prefs.setDouble('user_latitude', lat);
      await prefs.setDouble('user_longitude', lng);
      await prefs.setString('user_address', address);
      await prefs.setBool('location_selected', true);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Location saved successfully!'),
            backgroundColor: Colors.green,
          ),
        );

        // الانتقال إلى الصفحة الرئيسية
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const BottomNavbar()),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving location: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  // دالة البحث
  void search(String query) {
    if (debounce?.isActive ?? false) debounce!.cancel();

    debounce = Timer(const Duration(milliseconds: 300), () async {
      if (query.isEmpty) {
        setState(() {
          results = [];
        });
        return;
      }

      final url =
          'https://photon.komoot.io/api/?q=${Uri.encodeComponent(query)}&lang=en&limit=10&bbox=34.922,29.183,39.301,33.375';
      try {
        final response = await dio.get(
          url,
          options: Options(
            headers: {
              "User-Agent": "CookinApp/1.0",
              "Accept": "application/json",
            },
          ),
        );

        if (mounted) {
          setState(() {
            results = List<Map<String, dynamic>>.from(
              response.data['features'],
            );
          });
        }
      } catch (e) {
        print("Error searching: $e");
      }
    });
  }

  // الحصول على اسم المكان من الإحداثيات
  Future<void> getLocationName(LatLng latLng) async {
    final url =
        'https://nominatim.openstreetmap.org/reverse?accept-language=en&lat=${latLng.latitude}&lon=${latLng.longitude}&format=json';
    try {
      final response = await dio.get(
        url,
        options: Options(
          headers: {"User-Agent": "Cookin/1.0", "Accept": "application/json"},
        ),
      );

      final placeName = response.data['display_name'] ?? 'Unknown location';

      if (mounted) {
        setState(() {
          controller.text = placeName;
          selectedPlace = {
            'geometry': {
              'coordinates': [latLng.longitude, latLng.latitude],
            },
            'properties': {'display_name': placeName},
          };
          results = [];
        });
      }
    } catch (e) {
      print("Error fetching place name: $e");
    }
  }

  // اختيار مكان من القائمة
  void selectPlace(Map<String, dynamic> feature) {
    setState(() {
      selectedPlace = feature;
      final props = feature['properties'] ?? {};
      controller.text =
          "${props['name'] ?? ''}, ${props['state'] ?? ''}, ${props['country'] ?? ''}"
              .replaceAll(RegExp(r',\s*$'), '');
      results = [];
    });

    final coords = feature['geometry']['coordinates'];
    final latLng = LatLng(coords[1], coords[0]);

    mapController.move(latLng, 15);
  }

  @override
  void dispose() {
    controller.dispose();
    debounce?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    LatLng? markerPosition;
    if (selectedPlace != null) {
      final coords = selectedPlace!['geometry']['coordinates'];
      markerPosition = LatLng(coords[1], coords[0]);
    }

    return Scaffold(
      backgroundColor: AppColors.whiteColor,
      appBar: AppBar(
        title: const Text(
          'Select Your Location',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: AppColors.whiteColor,
          ),
        ),
        backgroundColor: AppColors.primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Column(
        children: [
          // حقل البحث
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: controller,
              decoration: InputDecoration(
                hintText: 'Search for your city or area',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: AppColors.primaryColor,
                    width: 2,
                  ),
                ),
                prefixIcon: const Icon(Icons.search),
                suffixIcon: controller.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          controller.clear();
                          setState(() {
                            results = [];
                            selectedPlace = null;
                          });
                        },
                      )
                    : null,
                filled: true,
                fillColor: Colors.grey.shade50,
              ),
              onChanged: (val) => search(val),
            ),
          ),

          // قائمة الاقتراحات
          if (results.isNotEmpty)
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(8),
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.1),
                    spreadRadius: 1,
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              constraints: const BoxConstraints(maxHeight: 250),
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: results.length,
                itemBuilder: (context, index) {
                  final item = results[index];
                  final props = item['properties'] ?? {};
                  return ListTile(
                    leading: const Icon(Icons.location_on, color: Colors.grey),
                    title: Text(
                      props['name'] ?? "-",
                      style: const TextStyle(fontWeight: FontWeight.w500),
                    ),
                    subtitle: Text(
                      '${props['state'] ?? ""}, ${props['country'] ?? ""}'
                          .replaceAll(RegExp(r'^,\s*'), ''),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    onTap: () => selectPlace(item),
                  );
                },
              ),
            ),

          // الخريطة
          Expanded(
            child: Container(
              margin: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.2),
                    spreadRadius: 2,
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: FlutterMap(
                  mapController: mapController,
                  options: MapOptions(
                    initialCenter: markerPosition ?? const LatLng(31.95, 35.91),
                    initialZoom: 13,
                    onTap: (tapPosition, latLng) {
                      getLocationName(latLng);
                    },
                  ),
                  children: [
                    TileLayer(
                      urlTemplate:
                          "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
                      userAgentPackageName: 'com.cookin.cookin',
                    ),
                    if (markerPosition != null)
                      MarkerLayer(
                        markers: [
                          Marker(
                            point: markerPosition!,
                            width: 50,
                            height: 50,
                            child: const Icon(
                              Icons.location_pin,
                              color: Colors.red,
                              size: 50,
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          ),

          // زر الحفظ
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: ElevatedButton(
              onPressed: isLoading ? null : _saveLocation,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryColor,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 2,
              ),
              child: isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: const Text(
                        'SAVE LOCATION',
                        style: TextStyle(fontSize: 18),
                      ),
                    ),
            ),
          ),
          SizedBox(height: 20.w),
        ],
      ),
    );
  }
}
