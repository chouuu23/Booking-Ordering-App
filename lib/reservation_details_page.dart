import 'package:flutter/material.dart';
import 'reservation_model.dart';
import 'reservation_api.dart';

// PDF
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class ReservationDetailsPage extends StatelessWidget {
  final int reservationId;

  const ReservationDetailsPage({
    super.key,
    required this.reservationId,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Order Details"),
        backgroundColor: Colors.orange,
      ),
      body: FutureBuilder<Reservation>(
        future: fetchReservationById(reservationId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text(snapshot.error.toString()));
          }

          if (!snapshot.hasData) {
            return const Center(child: Text("No order data"));
          }

          final order = snapshot.data!;

          // ✅ CALCULATE TOTAL PRICE
          final double calculatedTotal = order.items.fold(
            0.0,
            (sum, item) => sum + (item.price * item.quantity),
          );

          return Padding(
            padding: const EdgeInsets.all(16),
            child: Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _row("Table", order.tableName),
                    _row("Guests", order.guests.toString()),
                    _row("Date", order.date),
                    _row("Time", order.time),

                    const Divider(height: 32),

                    const Text(
                      "Items",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 8),

                    ...order.items.map(
                      (item) => _row(
                        item.productName,
                        "x${item.quantity}",
                      ),
                    ),

                    const Divider(height: 32),

                    _row(
                      "Total Price",
                      "\$${calculatedTotal.toStringAsFixed(2)}",
                    ),

                    const SizedBox(height: 28),

                    // ================= DOWNLOAD PDF BUTTON =================
                    Center(
                      child: ElevatedButton(
                        onPressed: () {
                          _downloadPdf(context, order, calculatedTotal);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange,
                          elevation: 6,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 32,
                            vertical: 14,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              "Download",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            SizedBox(width: 10),
                            Icon(Icons.download,
                                color: Colors.white, size: 20),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // ================= PDF DOWNLOAD =================
  Future<void> _downloadPdf(
    BuildContext context,
    Reservation order,
    double total,
  ) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Padding(
            padding: const pw.EdgeInsets.all(24),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  "Order Details",
                  style: pw.TextStyle(
                    fontSize: 24,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),

                pw.SizedBox(height: 20),

                _pdfRow("Table", order.tableName),
                _pdfRow("Guests", order.guests.toString()),
                _pdfRow("Date", order.date),
                _pdfRow("Time", order.time),

                pw.Divider(height: 32),

                pw.Text(
                  "Items",
                  style: pw.TextStyle(
                    fontSize: 16,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),

                pw.SizedBox(height: 8),

                ...order.items.map(
                  (item) => _pdfRow(
                    item.productName,
                    "x${item.quantity}",
                  ),
                ),

                pw.Divider(height: 32),

                _pdfRow(
                  "Total Price",
                  "\$${total.toStringAsFixed(2)}",
                  bold: true,
                ),
              ],
            ),
          );
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
    );
  }

  // ================= PDF ROW =================
  pw.Widget _pdfRow(
    String label,
    String value, {
    bool bold = false,
  }) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 8),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(label),
          pw.Text(
            value,
            style: pw.TextStyle(
              fontWeight:
                  bold ? pw.FontWeight.bold : pw.FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }

  // ================= UI ROW =================
  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
