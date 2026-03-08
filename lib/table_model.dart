class SelectedTable {
  final int id;
  final int seats;

  SelectedTable({
    required this.id,
    required this.seats,
  });

  // ✅ REQUIRED FOR RESTORE
  factory SelectedTable.fromJson(Map<String, dynamic> json) {
    return SelectedTable(
      id: json["table_id"] ?? json["id"],
      seats: json["seats"],
    );
  }

  // ✅ REQUIRED FOR SAVE
  Map<String, dynamic> toJson() {
    return {
      "table_id": id,
      "seats": seats,
    };
  }

  @override
  String toString() => "Table $id ($seats seats)";
}

