class BookingModel {
  final String name;
  final String phone;
  final int guests;
  final String date;
  final String time;
  final String table;
  final List<Map<String, dynamic>> items;
  final double total;

  const BookingModel({
    required this.name,
    required this.phone,
    required this.guests,
    required this.date,
    required this.time,
    required this.table,
    required this.items,
    required this.total,
  });

  /// Convert BookingModel → JSON (for saving)
  Map<String, dynamic> toJson() {
    return {
      "name": name,
      "phone": phone,
      "guests": guests,
      "date": date,
      "time": time,
      "table": table,
      "items": items,
      "total": total,
    };
  }

  /// Convert JSON → BookingModel (for loading)
  factory BookingModel.fromJson(Map<String, dynamic> json) {
    return BookingModel(
      name: json["name"]?.toString() ?? "",
      phone: json["phone"]?.toString() ?? "",
      guests: json["guests"] is int
          ? json["guests"]
          : int.tryParse(json["guests"].toString()) ?? 0,
      date: json["date"]?.toString() ?? "",
      time: json["time"]?.toString() ?? "",
      table: json["table"]?.toString() ?? "",
      items: (json["items"] as List? ?? [])
          .map((e) => Map<String, dynamic>.from(e))
          .toList(),
      total: json["total"] is double
          ? json["total"]
          : double.tryParse(json["total"].toString()) ?? 0.0,
    );
  }
}
