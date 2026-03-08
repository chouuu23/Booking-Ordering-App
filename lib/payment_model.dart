class Payment {
  final int id;
  final int bookingId;
  final String customerName;
  final double amount;
  final String method;
  final String status;
  final String? transactionId;
  final DateTime createdAt;

  // ✅ NEW: receipt URL
  final String? receiptUrl;

  Payment({
    required this.id,
    required this.bookingId,
    required this.customerName,
    required this.amount,
    required this.method,
    required this.status,
    this.transactionId,
    required this.createdAt,
    this.receiptUrl, // ✅ add here
  });

  factory Payment.fromJson(Map<String, dynamic> json) {
    print('Raw Payment JSON: $json');

    try {
      // ---------------- CUSTOMER NAME ----------------
      String customerName = 'Unknown';
      if (json.containsKey('booking_customer')) {
        customerName = json['booking_customer'] ?? 'Unknown';
      } else if (json.containsKey('customer_name')) {
        customerName = json['customer_name'] ?? 'Unknown';
      } else if (json.containsKey('customer') && json['customer'] != null) {
        customerName = json['customer']['name'] ?? 'Unknown';
      }

      return Payment(
        id: json['id'] ?? 0,
        bookingId: json['booking_id'] ?? 0,
        customerName: customerName,
        amount: double.tryParse(json['amount'].toString()) ?? 0.0,
        method: json['method'] ?? 'Unknown',
        status: json['status'] ?? 'Pending',
        transactionId: json['transaction_id'],
        createdAt: json['created_at'] != null
            ? DateTime.parse(json['created_at'])
            : DateTime.now(),

        // ✅ IMPORTANT: parse receipt_url
        receiptUrl: json['receipt_url'],
      );
    } catch (e, stack) {
      print("Error parsing Payment JSON: $json");
      print(e);
      print(stack);
      return Payment(
        id: 0,
        bookingId: 0,
        customerName: 'Error',
        amount: 0.0,
        method: 'Error',
        status: 'Error',
        transactionId: 'Error',
        createdAt: DateTime.now(),
        receiptUrl: null,
      );
    }
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'booking_id': bookingId,
        'customer_name': customerName,
        'amount': amount,
        'method': method,
        'status': status,
        'transaction_id': transactionId,
        'created_at': createdAt.toIso8601String(),

        // ✅ optional
        'receipt_url': receiptUrl,
      };
}
