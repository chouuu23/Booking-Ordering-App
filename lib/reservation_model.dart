class Reservation {
  final int id;
  final String tableName;
  final int guests;
  final String date;
  final String time;

  /// Backend total (may be 0.00)
  final String totalPrice;

  final List<ReservationItem> items;

  Reservation({
    required this.id,
    required this.tableName,
    required this.guests,
    required this.date,
    required this.time,
    required this.totalPrice,
    required this.items,
  });

  factory Reservation.fromJson(Map<String, dynamic> json) {
    return Reservation(
      id: json["id"],
      tableName: json["table_name"] ?? "-",
      guests: json["guests"] ?? 0,
      date: json["date"] ?? "",
      time: json["time"] ?? "",
      totalPrice: json["total_price"]?.toString() ?? "0.00",
      items: (json["items"] as List? ?? [])
          .map((e) => ReservationItem.fromJson(e))
          .toList(),
    );
  }
}

class ReservationItem {
  final int productId;
  final String productName;
  final int quantity;

  /// ✅ REQUIRED FOR TOTAL CALCULATION
  final double price;

  ReservationItem({
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.price,
  });

  factory ReservationItem.fromJson(Map<String, dynamic> json) {
    return ReservationItem(
      productId: json["product_id"],
      productName: json["product_name"] ?? "-",
      quantity: json["quantity"] ?? 0,

      /// ✅ SAFE PRICE PARSING
      price: double.tryParse(json["price"]?.toString() ?? "0") ?? 0.0,
    );
  }
}
