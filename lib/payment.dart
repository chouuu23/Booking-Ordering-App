import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:url_launcher/url_launcher.dart';
import 'package:file_picker/file_picker.dart';
import 'api_config.dart';
import 'home_screen.dart';
import 'payment_model.dart';
import 'user_session.dart';
import 'payway_webview_page.dart';
import 'package:qr_flutter/qr_flutter.dart';

class QrPaymentScreen extends StatefulWidget {
  final int bookingId;
  final double amount;
  final String method;
  final String userName;

  const QrPaymentScreen({
    super.key,
    required this.bookingId,
    required this.amount,
    required this.method,
    required this.userName,
  });

  @override
  State<QrPaymentScreen> createState() => _QrPaymentScreenState();
}

class _QrPaymentScreenState extends State<QrPaymentScreen> {
  bool _isPaying = false;

  Uint8List? _receiptBytes;
  String? _receiptName;

  static const String baseUrl = "${ApiConfig.baseUrl}";

  // ================= PAYWAY QR URL =================
  String _payWayQrUrl() {
    final amount = widget.amount.toStringAsFixed(2);

    return "https://link.payway.com.kh/aba"
        "?id=5BDC4CB78BA6"
        "&dynamic=true"
        "&amount=$amount"
        "&acc=995555061";
  }

  // ================= OPEN PAYWAY =================
  Widget _qrCard(ThemeData theme) {
    return _card(
      theme,
      Column(
        children: [
          Text("Scan with ABA Mobile", style: theme.textTheme.titleMedium),

          const SizedBox(height: 16),

          // ✅ INLINE ABA PAYWAY QR
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: theme.colorScheme.primary.withOpacity(0.2),
              ),
            ),
            child: QrImageView(
              data: _payWayQrUrl(),
              size: 220,
              backgroundColor: Colors.white,
            ),
          ),

          const SizedBox(height: 12),

          Text(
            "Amount: \$${widget.amount.toStringAsFixed(2)}",
            style: theme.textTheme.titleSmall?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            "Open ABA Mobile App and scan the QR to pay",
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }

  // ================= PICK RECEIPT =================
  Future<void> _pickReceipt() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      allowMultiple: false,
      withData: true,
    );

    if (result == null) return;

    setState(() {
      _receiptBytes = result.files.single.bytes;
      _receiptName = result.files.single.name;
    });
  }

  // ================= CREATE PAYMENT =================
  Future<Payment?> _createPayment() async {
    final token = UserSession.token;
    if (token == null) return null;

    final response = await http.post(
      Uri.parse("$baseUrl/payments/"),
      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json",
      },
      body: jsonEncode({
        "booking": widget.bookingId,
        "amount": widget.amount,
        "method": widget.method.toUpperCase(),
      }),
    );

    if (response.statusCode != 201) return null;

    return Payment.fromJson(jsonDecode(response.body));
  }

  // ================= UPLOAD RECEIPT =================
  Future<bool> _uploadReceipt(int paymentId) async {
    final token = UserSession.token;
    if (token == null || _receiptBytes == null) return false;

    final request = http.MultipartRequest(
      "POST",
      Uri.parse("$baseUrl/payments/$paymentId/upload-receipt/"),
    );

    request.headers["Authorization"] = "Bearer $token";

    request.files.add(
      http.MultipartFile.fromBytes(
        "receipt",
        _receiptBytes!,
        filename: _receiptName ?? "receipt.jpg",
      ),
    );

    final response = await request.send();
    return response.statusCode == 200;
  }

  // ================= CONFIRM PAYMENT =================
  Future<bool> _confirmPayment(int paymentId) async {
    final token = UserSession.token;
    if (token == null) return false;

    final response = await http.patch(
      Uri.parse("$baseUrl/payments/$paymentId/pay/"),
      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json",
      },
      body: jsonEncode({
        "transaction_id": "QR-${DateTime.now().millisecondsSinceEpoch}",
      }),
    );

    return response.statusCode == 200;
  }

  // ================= HANDLE PAYMENT =================
  Future<void> _handlePayment() async {
    setState(() => _isPaying = true);

    final payment = await _createPayment();
    if (payment == null) return _fail("Failed to create payment");

    final uploaded = await _uploadReceipt(payment.id);
    if (!uploaded) return _fail("Failed to upload receipt");

    final confirmed = await _confirmPayment(payment.id);
    if (!confirmed) return _fail("Payment confirmation failed");

    setState(() => _isPaying = false);

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const HomeScreen()),
      (_) => false,
    );
  }

  void _fail(String message) {
    setState(() => _isPaying = false);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (widget.amount <= 0) {
      return const Scaffold(
        body: Center(child: Text("Invalid payment amount")),
      );
    }

    return Scaffold(
      backgroundColor: theme.colorScheme.background,

      appBar: AppBar(
        title: Text("${widget.method} QR Payment"),
        backgroundColor: theme.colorScheme.surface,
        foregroundColor: theme.colorScheme.onSurface,
        elevation: 0,
      ),

      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _amountCard(theme),
                    const SizedBox(height: 24),
                    _qrCard(theme),
                    const SizedBox(height: 20),
                    _receiptUploadCard(theme),

                    const SizedBox(height: 32),

                    _paymentButton(theme),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _amountCard(ThemeData theme) {
    return _card(
      theme,
      Column(
        children: [
          Text("Amount to Pay", style: theme.textTheme.bodyMedium),
          const SizedBox(height: 6),
          Text(
            "\$${widget.amount.toStringAsFixed(2)}",
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.primary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _receiptUploadCard(ThemeData theme) {
    return _card(
      theme,
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Upload payment receipt", style: theme.textTheme.titleSmall),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 45,
            child: OutlinedButton.icon(
              onPressed: _pickReceipt,
              icon: const Icon(Icons.upload),
              label: Text(_receiptName ?? "Upload receipt"),
            ),
          ),
        ],
      ),
    );
  }

  Widget _paymentButton(ThemeData theme) {
    return SizedBox(
      width: double.infinity,
      height: 55,
      child: ElevatedButton(
        onPressed: (_isPaying || _receiptBytes == null) ? null : _handlePayment,
        style: ElevatedButton.styleFrom(
          backgroundColor: theme.colorScheme.primary,
          foregroundColor: theme.colorScheme.onPrimary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child: _isPaying
            ? const CircularProgressIndicator(color: Colors.white)
            : const Text("Payment Done", style: TextStyle(fontSize: 18)),
      ),
    );
  }

  Widget _card(ThemeData theme, Widget child) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: theme.shadowColor.withOpacity(0.15), blurRadius: 6),
        ],
      ),
      child: child,
    );
  }
}
