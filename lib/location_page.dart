import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;

import 'api_config.dart';
import 'receipt_page.dart';
import 'user_session.dart';
import 'cart_model.dart';

class LocationPage extends StatefulWidget {
  final List<CartItem> foodList; // ✅ REQUIRED
  final double totalAmount;      // ✅ REQUIRED

  const LocationPage({
    super.key,
    required this.foodList,
    required this.totalAmount,
  });

  @override
  State<LocationPage> createState() => _LocationPageState();
}

class _LocationPageState extends State<LocationPage> {
  // ================= CONTROLLERS =================
  final MapController mapController = MapController();

  final TextEditingController searchController = TextEditingController();
  final TextEditingController addressController = TextEditingController();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController detailAddressController =
      TextEditingController();

  // ================= LOCATION =================
  LatLng selectedLocation = const LatLng(11.5564, 104.9282);
  final int userId = 11;

  @override
  void initState() {
    super.initState();
    _updateAddressText();
  }

  @override
  void dispose() {
    searchController.dispose();
    addressController.dispose();
    nameController.dispose();
    phoneController.dispose();
    detailAddressController.dispose();
    super.dispose();
  }

  // ================= HELPERS =================
  void _updateAddressText() {
    addressController.text =
        "Lat: ${selectedLocation.latitude}, Lng: ${selectedLocation.longitude}";
  }

  void _showError(String msg) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Error"),
        content: Text(msg),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }

  // ================= GPS =================
  Future<void> findMyLocation() async {
    try {
      final pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.bestForNavigation,
      );

      setState(() {
        selectedLocation = LatLng(pos.latitude, pos.longitude);
        _updateAddressText();
      });

      mapController.move(selectedLocation, 17);
    } catch (_) {
      _showError("Unable to get current location");
    }
  }

  // ================= SEARCH =================
  Future<void> searchLocation(String query) async {
    if (query.isEmpty) return;

    final url = Uri.parse(
      "https://nominatim.openstreetmap.org/search?q=$query&format=json&limit=1",
    );

    try {
      final res = await http.get(
        url,
        headers: {"User-Agent": "Flutter App"},
      );

      final data = jsonDecode(res.body);
      if (data.isEmpty) {
        _showError("Location not found");
        return;
      }

      setState(() {
        selectedLocation = LatLng(
          double.parse(data[0]["lat"]),
          double.parse(data[0]["lon"]),
        );
        _updateAddressText();
      });

      mapController.move(selectedLocation, 17);
    } catch (_) {
      _showError("Search failed");
    }
  }

  // ================= SAVE LOCATION =================
  Future<void> saveLocation() async {
    if (nameController.text.isEmpty ||
        phoneController.text.isEmpty ||
        detailAddressController.text.isEmpty) {
      _showError("Please fill all fields");
      return;
    }

    final token = UserSession.token;
    if (token == null || token.isEmpty) {
      _showError("Session expired. Please login again.");
      return;
    }

    final res = await http.post(
      Uri.parse("${ApiConfig.baseUrl}/locations/"),
      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json",
      },
      body: jsonEncode({
        "user": userId,
        "name": nameController.text,
        "phone": phoneController.text,
        "latitude": selectedLocation.latitude,
        "longitude": selectedLocation.longitude,
        "detail_address": detailAddressController.text,
      }),
    );

    if ((res.statusCode == 200 || res.statusCode == 201) && mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => ReceiptPage(
            address: detailAddressController.text,
            name: nameController.text,
            phone: phoneController.text,
            deliveryFee: 1.5,
            foodList: widget.foodList, // ✅ SAME DATA AS BOOKING
          ),
        ),
      );
    } else {
      _showError("Failed to save location");
    }
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF7F0),
      appBar: AppBar(
        title: const Text("Location"),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: searchController,
              decoration: const InputDecoration(
                hintText: "Search location",
                prefixIcon: Icon(Icons.search),
              ),
              onSubmitted: searchLocation,
            ),
          ),
          SizedBox(
            height: 260,
            child: FlutterMap(
              mapController: mapController,
              options: MapOptions(
                center: selectedLocation,
                zoom: 15,
                onTap: (_, p) {
                  setState(() {
                    selectedLocation = p;
                    _updateAddressText();
                  });
                },
              ),
              children: [
                TileLayer(
                  urlTemplate:
                      "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
                ),
                MarkerLayer(
                  markers: [
                    Marker(
                      point: selectedLocation,
                      builder: (_) => const Icon(
                        Icons.location_pin,
                        size: 48,
                        color: Colors.red,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: findMyLocation,
            child: const Text("Find My Location"),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  TextField(
                    controller: addressController,
                    readOnly: true,
                    decoration:
                        const InputDecoration(labelText: "Address"),
                  ),
                  TextField(
                    controller: nameController,
                    decoration:
                        const InputDecoration(labelText: "Name"),
                  ),
                  TextField(
                    controller: phoneController,
                    decoration:
                        const InputDecoration(labelText: "Phone"),
                  ),
                  TextField(
                    controller: detailAddressController,
                    decoration:
                        const InputDecoration(labelText: "Detail Address"),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: saveLocation,
                      child: const Text("Save Location"),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
