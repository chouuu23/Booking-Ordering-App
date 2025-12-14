// import 'package:flutter/material.dart';
// import 'cart_model.dart';
// import 'user_info_screen.dart';

// class TableBookingScreenForCart extends StatefulWidget {
//   final int guests;
//   final String date;
//   final String time;
//   final List<CartItem> foodList;

//   const TableBookingScreenForCart({
//     super.key,
//     required this.guests,
//     required this.date,
//     required this.time,
//     required this.foodList,
//   });

//   @override
//   State<TableBookingScreenForCart> createState() =>
//       _TableBookingScreenForCartState();
// }

// class _TableBookingScreenForCartState
//     extends State<TableBookingScreenForCart> with SingleTickerProviderStateMixin {
//   final List<int> seatOptions = [2, 3, 4, 5, 6];
//   int selectedSeatFilter = 4;
//   int? selectedTable;
//   late AnimationController _pulseController;
//   late Animation<double> _pulseAnimation;

//   @override
//   void initState() {
//     super.initState();
//     _pulseController = AnimationController(
//       vsync: this,
//       duration: const Duration(milliseconds: 1500),
//     )..repeat(reverse: true);
//     _pulseAnimation = Tween<double>(begin: 1.0, end: 1.08).animate(
//       CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
//     );
//   }

//   @override
//   void dispose() {
//     _pulseController.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFFF8F9FA),
//       body: CustomScrollView(
//         slivers: [
//           // Modern App Bar with Gradient
//           SliverAppBar(
//             expandedHeight: 140,
//             floating: false,
//             pinned: true,
//             backgroundColor: Colors.transparent,
//             flexibleSpace: Container(
//               decoration: const BoxDecoration(
//                 gradient: LinearGradient(
//                   begin: Alignment.topLeft,
//                   end: Alignment.bottomRight,
//                   colors: [
//                     Color(0xFFFF6B35),
//                     Color(0xFFFF8C42),
//                   ],
//                 ),
//               ),
//               child: FlexibleSpaceBar(
//                 centerTitle: true,
//                 title: const Text(
//                   'Choose Your Table',
//                   style: TextStyle(
//                     fontWeight: FontWeight.bold,
//                     fontSize: 20,
//                     color: Colors.white,
//                   ),
//                 ),
//                 background: Stack(
//                   children: [
//                     Positioned(
//                       top: 20,
//                       right: -30,
//                       child: Container(
//                         width: 100,
//                         height: 100,
//                         decoration: BoxDecoration(
//                           color: Colors.white.withOpacity(0.1),
//                           shape: BoxShape.circle,
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ),

//           SliverToBoxAdapter(
//             child: Padding(
//               padding: const EdgeInsets.all(20),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   // Booking Info Card
//                   _buildBookingInfoCard(),
//                   const SizedBox(height: 24),

//                   // Seat Filter Section
//                   const Text(
//                     'Select Table Capacity',
//                     style: TextStyle(
//                       fontSize: 18,
//                       fontWeight: FontWeight.bold,
//                       color: Color(0xFF1F2937),
//                     ),
//                   ),
//                   const SizedBox(height: 12),
//                   _buildSeatSelector(),
//                   const SizedBox(height: 28),

//                   // Table Selection Area
//                   const Text(
//                     'Available Tables',
//                     style: TextStyle(
//                       fontSize: 18,
//                       fontWeight: FontWeight.bold,
//                       color: Color(0xFF1F2937),
//                     ),
//                   ),
//                   const SizedBox(height: 16),
//                   _buildTableSelection(),
//                   const SizedBox(height: 28),

//                   // Selection Summary
//                   if (selectedTable != null) ...[
//                     _buildSelectionSummary(),
//                     const SizedBox(height: 24),
//                   ],

//                   // Confirm Button
//                   _buildConfirmButton(),
//                   const SizedBox(height: 20),
//                 ],
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildBookingInfoCard() {
//     return Container(
//       padding: const EdgeInsets.all(20),
//       decoration: BoxDecoration(
//         gradient: const LinearGradient(
//           begin: Alignment.topLeft,
//           end: Alignment.bottomRight,
//           colors: [
//             Color(0xFF6366F1),
//             Color(0xFF8B5CF6),
//           ],
//         ),
//         borderRadius: BorderRadius.circular(20),
//         boxShadow: [
//           BoxShadow(
//             color: const Color(0xFF6366F1).withOpacity(0.3),
//             blurRadius: 15,
//             offset: const Offset(0, 8),
//           ),
//         ],
//       ),
//       child: Row(
//         children: [
//           Container(
//             padding: const EdgeInsets.all(14),
//             decoration: BoxDecoration(
//               color: Colors.white.withOpacity(0.2),
//               borderRadius: BorderRadius.circular(14),
//             ),
//             child: const Icon(
//               Icons.event_available_rounded,
//               color: Colors.white,
//               size: 32,
//             ),
//           ),
//           const SizedBox(width: 16),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   '${widget.guests} Guests',
//                   style: const TextStyle(
//                     fontSize: 18,
//                     fontWeight: FontWeight.bold,
//                     color: Colors.white,
//                   ),
//                 ),
//                 const SizedBox(height: 4),
//                 Text(
//                   '${widget.date} • ${widget.time}',
//                   style: TextStyle(
//                     fontSize: 14,
//                     color: Colors.white.withOpacity(0.9),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildSeatSelector() {
//     return SizedBox(
//       height: 55,
//       child: ListView.builder(
//         scrollDirection: Axis.horizontal,
//         itemCount: seatOptions.length,
//         itemBuilder: (context, index) {
//           int seat = seatOptions[index];
//           bool isSelected = seat == selectedSeatFilter;

//           return GestureDetector(
//             onTap: () {
//               setState(() {
//                 selectedSeatFilter = seat;
//                 selectedTable = null;
//               });
//             },
//             child: AnimatedContainer(
//               duration: const Duration(milliseconds: 300),
//               margin: const EdgeInsets.only(right: 12),
//               padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
//               decoration: BoxDecoration(
//                 gradient: isSelected
//                     ? const LinearGradient(
//                         colors: [Color(0xFFFF6B35), Color(0xFFFF8C42)],
//                       )
//                     : null,
//                 color: isSelected ? null : Colors.white,
//                 borderRadius: BorderRadius.circular(16),
//                 border: Border.all(
//                   color: isSelected ? Colors.transparent : const Color(0xFFE5E7EB),
//                   width: 2,
//                 ),
//                 boxShadow: isSelected
//                     ? [
//                         BoxShadow(
//                           color: const Color(0xFFFF6B35).withOpacity(0.3),
//                           blurRadius: 12,
//                           offset: const Offset(0, 6),
//                         ),
//                       ]
//                     : [
//                         BoxShadow(
//                           color: Colors.black.withOpacity(0.05),
//                           blurRadius: 8,
//                           offset: const Offset(0, 2),
//                         ),
//                       ],
//               ),
//               child: Row(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   Icon(
//                     Icons.chair_rounded,
//                     color: isSelected ? Colors.white : const Color(0xFF6B7280),
//                     size: 20,
//                   ),
//                   const SizedBox(width: 8),
//                   Text(
//                     "$seat Seats",
//                     style: TextStyle(
//                       color: isSelected ? Colors.white : const Color(0xFF1F2937),
//                       fontWeight: FontWeight.w600,
//                       fontSize: 15,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           );
//         },
//       ),
//     );
//   }

//   Widget _buildTableSelection() {
//     return Container(
//       padding: const EdgeInsets.all(24),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(20),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.05),
//             blurRadius: 15,
//             offset: const Offset(0, 4),
//           ),
//         ],
//       ),
//       child: Column(
//         children: [
//           if (selectedTable == null)
//             ScaleTransition(
//               scale: _pulseAnimation,
//               child: GestureDetector(
//                 onTap: () {
//                   setState(() {
//                     selectedTable = 4;
//                   });
//                 },
//                 child: Container(
//                   width: 120,
//                   height: 120,
//                   decoration: BoxDecoration(
//                     gradient: const LinearGradient(
//                       begin: Alignment.topLeft,
//                       end: Alignment.bottomRight,
//                       colors: [Color(0xFFFF6B35), Color(0xFFFF8C42)],
//                     ),
//                     shape: BoxShape.circle,
//                     boxShadow: [
//                       BoxShadow(
//                         color: const Color(0xFFFF6B35).withOpacity(0.4),
//                         blurRadius: 20,
//                         offset: const Offset(0, 10),
//                       ),
//                     ],
//                   ),
//                   child: Column(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//                       Text(
//                         selectedSeatFilter.toString(),
//                         style: const TextStyle(
//                           fontSize: 40,
//                           fontWeight: FontWeight.bold,
//                           color: Colors.white,
//                         ),
//                       ),
//                       const Text(
//                         'SEATS',
//                         style: TextStyle(
//                           fontSize: 12,
//                           fontWeight: FontWeight.w600,
//                           color: Colors.white,
//                           letterSpacing: 1.5,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             )
//           else
//             Container(
//               width: 120,
//               height: 120,
//               decoration: BoxDecoration(
//                 gradient: const LinearGradient(
//                   begin: Alignment.topLeft,
//                   end: Alignment.bottomRight,
//                   colors: [Color(0xFF10B981), Color(0xFF34D399)],
//                 ),
//                 shape: BoxShape.circle,
//                 boxShadow: [
//                   BoxShadow(
//                     color: const Color(0xFF10B981).withOpacity(0.4),
//                     blurRadius: 20,
//                     offset: const Offset(0, 10),
//                   ),
//                 ],
//               ),
//               child: Stack(
//                 children: [
//                   Center(
//                     child: Column(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         Text(
//                           selectedSeatFilter.toString(),
//                           style: const TextStyle(
//                             fontSize: 40,
//                             fontWeight: FontWeight.bold,
//                             color: Colors.white,
//                           ),
//                         ),
//                         const Text(
//                           'SEATS',
//                           style: TextStyle(
//                             fontSize: 12,
//                             fontWeight: FontWeight.w600,
//                             color: Colors.white,
//                             letterSpacing: 1.5,
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                   const Positioned(
//                     top: 10,
//                     right: 10,
//                     child: Icon(
//                       Icons.check_circle,
//                       color: Colors.white,
//                       size: 28,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           const SizedBox(height: 16),
//           Text(
//             selectedTable == null
//                 ? 'Tap to select Table No. 4'
//                 : 'Table No. $selectedTable Selected ✓',
//             style: TextStyle(
//               fontSize: 15,
//               fontWeight: FontWeight.w600,
//               color: selectedTable == null
//                   ? const Color(0xFF6B7280)
//                   : const Color(0xFF10B981),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildSelectionSummary() {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         const Text(
//           'Booking Summary',
//           style: TextStyle(
//             fontSize: 18,
//             fontWeight: FontWeight.bold,
//             color: Color(0xFF1F2937),
//           ),
//         ),
//         const SizedBox(height: 12),
//         Container(
//           padding: const EdgeInsets.all(20),
//           decoration: BoxDecoration(
//             color: Colors.white,
//             borderRadius: BorderRadius.circular(20),
//             border: Border.all(color: const Color(0xFFE5E7EB), width: 1),
//             boxShadow: [
//               BoxShadow(
//                 color: Colors.black.withOpacity(0.05),
//                 blurRadius: 10,
//                 offset: const Offset(0, 4),
//               ),
//             ],
//           ),
//           child: Column(
//             children: [
//               _buildSummaryRow(Icons.people_rounded, 'Guests', '${widget.guests}'),
//               _buildDivider(),
//               _buildSummaryRow(Icons.calendar_today_rounded, 'Date', widget.date),
//               _buildDivider(),
//               _buildSummaryRow(Icons.access_time_rounded, 'Time', widget.time),
//               _buildDivider(),
//               _buildSummaryRow(Icons.table_restaurant_rounded, 'Table',
//                   'No. $selectedTable ($selectedSeatFilter Seats)'),
//             ],
//           ),
//         ),
//         const SizedBox(height: 20),
        
//         // Food Items
//         const Text(
//           'Your Order',
//           style: TextStyle(
//             fontSize: 18,
//             fontWeight: FontWeight.bold,
//             color: Color(0xFF1F2937),
//           ),
//         ),
//         const SizedBox(height: 12),
//         ListView.separated(
//           shrinkWrap: true,
//           physics: const NeverScrollableScrollPhysics(),
//           itemCount: widget.foodList.length,
//           separatorBuilder: (c, i) => const SizedBox(height: 12),
//           itemBuilder: (context, index) {
//             final item = widget.foodList[index];
//             return Container(
//               padding: const EdgeInsets.all(14),
//               decoration: BoxDecoration(
//                 color: Colors.white,
//                 borderRadius: BorderRadius.circular(16),
//                 border: Border.all(color: const Color(0xFFE5E7EB), width: 1),
//                 boxShadow: [
//                   BoxShadow(
//                     color: Colors.black.withOpacity(0.04),
//                     blurRadius: 8,
//                     offset: const Offset(0, 2),
//                   ),
//                 ],
//               ),
//               child: Row(
//                 children: [
//                   ClipRRect(
//                     borderRadius: BorderRadius.circular(12),
//                     child: Image.network(
//                       item.img,
//                       width: 60,
//                       height: 60,
//                       fit: BoxFit.cover,
//                     ),
//                   ),
//                   const SizedBox(width: 14),
//                   Expanded(
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Text(
//                           item.name,
//                           style: const TextStyle(
//                             fontSize: 16,
//                             fontWeight: FontWeight.w600,
//                             color: Color(0xFF1F2937),
//                           ),
//                         ),
//                         const SizedBox(height: 4),
//                         Row(
//                           children: [
//                             Text(
//                               '\$${item.price}',
//                               style: const TextStyle(
//                                 fontSize: 15,
//                                 fontWeight: FontWeight.w600,
//                                 color: Color(0xFFFF6B35),
//                               ),
//                             ),
//                             Text(
//                               ' × ${item.quantity}',
//                               style: TextStyle(
//                                 fontSize: 14,
//                                 color: Colors.grey[600],
//                               ),
//                             ),
//                           ],
//                         ),
//                       ],
//                     ),
//                   ),
//                   Text(
//                     '\$${(item.price * item.quantity).toStringAsFixed(2)}',
//                     style: const TextStyle(
//                       fontSize: 16,
//                       fontWeight: FontWeight.bold,
//                       color: Color(0xFF1F2937),
//                     ),
//                   ),
//                 ],
//               ),
//             );
//           },
//         ),
//       ],
//     );
//   }

//   Widget _buildSummaryRow(IconData icon, String label, String value) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 8),
//       child: Row(
//         children: [
//           Container(
//             padding: const EdgeInsets.all(8),
//             decoration: BoxDecoration(
//               color: const Color(0xFFF3F4F6),
//               borderRadius: BorderRadius.circular(10),
//             ),
//             child: Icon(icon, size: 20, color: const Color(0xFF6B7280)),
//           ),
//           const SizedBox(width: 12),
//           Expanded(
//             child: Text(
//               label,
//               style: const TextStyle(
//                 fontSize: 15,
//                 color: Color(0xFF6B7280),
//               ),
//             ),
//           ),
//           Text(
//             value,
//             style: const TextStyle(
//               fontSize: 15,
//               fontWeight: FontWeight.w600,
//               color: Color(0xFF1F2937),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildDivider() {
//     return Divider(
//       height: 1,
//       thickness: 1,
//       color: Colors.grey[200],
//     );
//   }

//   Widget _buildConfirmButton() {
//     bool isEnabled = selectedTable != null;
//     return Container(
//       width: double.infinity,
//       height: 56,
//       decoration: BoxDecoration(
//         gradient: isEnabled
//             ? const LinearGradient(
//                 colors: [Color(0xFFFF6B35), Color(0xFFFF8C42)],
//               )
//             : null,
//         color: isEnabled ? null : Colors.grey[300],
//         borderRadius: BorderRadius.circular(16),
//         boxShadow: isEnabled
//             ? [
//                 BoxShadow(
//                   color: const Color(0xFFFF6B35).withOpacity(0.4),
//                   blurRadius: 15,
//                   offset: const Offset(0, 8),
//                 ),
//               ]
//             : null,
//       ),
//       child: ElevatedButton(
//         style: ElevatedButton.styleFrom(
//           backgroundColor: Colors.transparent,
//           shadowColor: Colors.transparent,
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(16),
//           ),
//         ),
//         onPressed: !isEnabled
//             ? null
//             : () {
//                 Navigator.push(
//                   context,
//                   MaterialPageRoute(
//                     builder: (_) => UserInfoScreen(
//                       guests: widget.guests,
//                       date: widget.date,
//                       time: widget.time,
//                       table: selectedTable!,
//                       seats: selectedSeatFilter,
//                       foodList: widget.foodList,
//                     ),
//                   ),
//                 );
//               },
//         child: Row(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Text(
//               "Confirm Table Booking",
//               style: TextStyle(
//                 fontSize: 17,
//                 fontWeight: FontWeight.bold,
//                 color: isEnabled ? Colors.white : Colors.grey[600],
//               ),
//             ),
//             if (isEnabled) ...[
//               const SizedBox(width: 8),
//               const Icon(Icons.arrow_forward_rounded, color: Colors.white),
//             ],
//           ],
//         ),
//       ),
//     );
//   }
// }