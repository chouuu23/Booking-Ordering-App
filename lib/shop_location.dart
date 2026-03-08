// import 'package:flutter/material.dart';
// import 'package:google_maps_flutter/google_maps_flutter.dart';

// class LocationPage extends StatefulWidget {
//   const LocationPage({super.key});

//   @override
//   State<LocationPage> createState() => _LocationPageState();
// }

// class _LocationPageState extends State<LocationPage> {
//   late GoogleMapController _mapController;

//   // 📍 MOJI FOOD LOCATION (CHANGE IF NEEDED)
//   static const LatLng _mojiFoodLocation = LatLng(
//     11.5564, // Phnom Penh latitude
//     104.9282, // Phnom Penh longitude
//   );

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text(
//           "Our Location",
//           style: TextStyle(fontWeight: FontWeight.bold),
//         ),
//         centerTitle: true,
//         backgroundColor: Colors.white,
//         foregroundColor: Colors.black,
//         elevation: 0,
//       ),
//       body: GoogleMap(
//         initialCameraPosition: const CameraPosition(
//           target: _mojiFoodLocation,
//           zoom: 15,
//         ),
//         markers: {
//           const Marker(
//             markerId: MarkerId("moji_food"),
//             position: _mojiFoodLocation,
//             infoWindow: InfoWindow(
//               title: "MOJI FOOD",
//               snippet: "Phnom Penh, Cambodia",
//             ),
//           ),
//         },
//         onMapCreated: (controller) {
//           _mapController = controller;
//         },
//         myLocationButtonEnabled: true,
//         zoomControlsEnabled: true,
//       ),
//     );
//   }
// }
