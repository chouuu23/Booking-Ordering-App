import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'receipt_page.dart';

class LocationPage extends StatefulWidget {
  const LocationPage({super.key});

  @override
  State<LocationPage> createState() => _LocationPageState();
}

class _LocationPageState extends State<LocationPage> {
  
  // --------------------------- SUCCESS DIALOG ---------------------------
  void showSuccessDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Success"),
        content: const Text("Your location has been saved successfully."),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);   // FIXED: Stay on the same page
            },
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }

  // --------------------------- ERROR DIALOG ----------------------------
  void showErrorDialog(String msg) {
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

  // --------------------------- CONTROLLERS -----------------------------
  final MapController mapController = MapController();
  LatLng currentLocation = const LatLng(11.5564, 104.9282);

  final TextEditingController addressController = TextEditingController();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController detailAddressController = TextEditingController();

  final int userId = 11;

  @override
  void initState() {
    super.initState();
    addressController.text =
        "Lat: ${currentLocation.latitude}, Lng: ${currentLocation.longitude}";
  }

  @override
  void dispose() {
    addressController.dispose();
    nameController.dispose();
    phoneController.dispose();
    detailAddressController.dispose();
    super.dispose();
  }

  // --------------------------- GET USER LOCATION ------------------------
  Future<void> getUserLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      showErrorDialog("Please enable GPS.");
      return;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        showErrorDialog("Location permission denied.");
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      showErrorDialog("Location permissions permanently denied.");
      return;
    }

    try {
      Position pos = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high);

      setState(() {
        currentLocation = LatLng(pos.latitude, pos.longitude);
        addressController.text =
            "Lat: ${pos.latitude}, Lng: ${pos.longitude}";
      });

      mapController.move(currentLocation, 16.0);
    } catch (e) {
      showErrorDialog("Error: $e");
    }
  }

  // --------------------------- SAVE TO API -----------------------------
  Future<void> saveLocationToAPI() async {
    final url = Uri.parse("http://127.0.0.1:8000/api/location/save/");

    final body = {
      "user": userId.toString(),
      "name": nameController.text,
      "phone": phoneController.text,
      "latitude": currentLocation.latitude.toString(),
      "longitude": currentLocation.longitude.toString(),
      "detail_address": detailAddressController.text,
    };

    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(body),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        showSuccessDialog();
      } else {
        showErrorDialog("Server error: ${response.statusCode}");
      }
    } catch (e) {
      showErrorDialog("Network error: $e");
    }
  }

  // --------------------------- UI -----------------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          "Location",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),

      body: Column(
        children: [
          // ---------------------- MAP ----------------------
          SizedBox(
            height: 250,
            child: FlutterMap(
              mapController: mapController,
              options: MapOptions(
                center: currentLocation,
                zoom: 14.0,
                onTap: (tapPosition, point) {
                  setState(() {
                    currentLocation = point;
                    addressController.text =
                        "Lat: ${point.latitude}, Lng: ${point.longitude}";
                  });
                },
              ),
              children: [
                TileLayer(
                  urlTemplate: "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
                ),
                MarkerLayer(
                  markers: [
                    Marker(
                      point: currentLocation,
                      builder: (_) => const Icon(
                        Icons.location_pin,
                        size: 50,
                        color: Colors.red,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 15),

          ElevatedButton.icon(
            onPressed: getUserLocation,
            icon: const Icon(Icons.my_location),
            label: const Text("Find my Location"),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
            ),
          ),

          const SizedBox(height: 20),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  TextField(
                    controller: addressController,
                    readOnly: true,
                    decoration: const InputDecoration(
                      labelText: "Address",
                      filled: true,
                      fillColor: Color(0xFFEFEFEF),
                    ),
                  ),

                  const SizedBox(height: 15),

                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(labelText: "Name"),
                  ),

                  const SizedBox(height: 15),

                  TextField(
                    controller: phoneController,
                    decoration: const InputDecoration(labelText: "Phone Number"),
                    keyboardType: TextInputType.phone,
                  ),

                  const SizedBox(height: 15),

                  TextField(
                    controller: detailAddressController,
                    decoration: const InputDecoration(labelText: "Detail Address"),
                  ),

                  const SizedBox(height: 25),

                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: saveLocationToAPI,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text(
                        "Save Location",
                        style: TextStyle(color: Colors.white, fontSize: 18),
                      ),
                    ),
                  ),

                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
