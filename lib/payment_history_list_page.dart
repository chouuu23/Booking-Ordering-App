import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';

import 'api_config.dart';
import 'auth_provider.dart';
import 'payment_model.dart';
import 'payment_detail_page.dart';
import 'user_session.dart';

/// ==================== API ====================
Future<List<Payment>> fetchPayments() async {
  final token = UserSession.token;

  if (token == null || token.isEmpty) {
    throw Exception("Not authenticated");
  }

  final response = await http.get(
    Uri.parse("${ApiConfig.baseUrl}/payments/"),
    headers: {
      "Authorization": "Bearer $token",
      "Content-Type": "application/json",
    },
  );

  if (response.statusCode != 200) {
    throw Exception("Failed to load payments (${response.statusCode})");
  }

  final List data = jsonDecode(response.body);
  return data.map((e) => Payment.fromJson(e)).toList();
}

/// ==================== PAGE ====================
class PaymentHistoryPage extends StatefulWidget {
  const PaymentHistoryPage({super.key});

  @override
  State<PaymentHistoryPage> createState() => _PaymentHistoryPageState();
}

class _PaymentHistoryPageState extends State<PaymentHistoryPage> {
  late Future<List<Payment>> _paymentsFuture;

  /// 0 = All, 1 = 1 Day, 7 = 7 Days, 30 = 1 Month
  int _selectedDays = 0;

  @override
  void initState() {
    super.initState();
    _paymentsFuture = fetchPayments();
  }

  /// ==================== FILTER LOGIC ====================
  List<Payment> _filterByDays(List<Payment> payments) {
    if (_selectedDays == 0) return payments;

    final now = DateTime.now();
    return payments.where((p) {
      final diff = now.difference(p.createdAt).inDays;
      return diff <= _selectedDays;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final theme = Theme.of(context);

    if (!auth.isLoggedIn) {
      return Scaffold(
        body: Center(
          child: Text(
            "Please login to view payment history",
            style: theme.textTheme.bodyLarge,
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: theme.colorScheme.background,

      appBar: AppBar(
        title: const Text("Payment History"),
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: theme.colorScheme.onPrimary,
      ),

      body: Column(
        children: [
          _filterButtons(theme),

          Expanded(
            child: FutureBuilder<List<Payment>>(
              future: _paymentsFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(child: Text(snapshot.error.toString()));
                }

                final allPayments = snapshot.data ?? [];
                final filteredPayments = _filterByDays(allPayments);

                if (filteredPayments.isEmpty) {
                  return const Center(child: Text("No payment history"));
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: filteredPayments.length,
                  itemBuilder: (context, index) {
                    return PaymentCard(payment: filteredPayments[index]);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  /// ==================== FILTER BUTTONS UI ====================
  Widget _filterButtons(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          _filterChip("All", 0),
          const SizedBox(width: 8),
          _filterChip("1 Day", 1),
          const SizedBox(width: 8),
          _filterChip("7 Days", 7),
          const SizedBox(width: 8),
          _filterChip("1 Month", 30),
        ],
      ),
    );
  }

  Widget _filterChip(String label, int days) {
    final isSelected = _selectedDays == days;

    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) {
        setState(() {
          _selectedDays = days;
        });
      },
    );
  }
}

/// ==================== CARD ====================
class PaymentCard extends StatelessWidget {
  final Payment payment;

  const PaymentCard({super.key, required this.payment});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bool isPaid = payment.status.toUpperCase() == "PAID";

    final Color statusColor =
        isPaid ? Colors.green : theme.colorScheme.primary;

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => PaymentDetailPage(payment: payment),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: theme.shadowColor.withOpacity(0.15),
              blurRadius: 6,
            ),
          ],
        ),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: statusColor.withOpacity(0.15),
              child: Icon(
                _icon(payment.method),
                color: statusColor,
              ),
            ),
            const SizedBox(width: 12),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    payment.customerName,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    "ID: ${payment.id} • ${_formatDate(payment.createdAt)}",
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.hintColor,
                    ),
                  ),
                ],
              ),
            ),

            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  "\$${payment.amount.toStringAsFixed(2)}",
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Chip(
                  label: Text(
                    payment.status,
                    style: TextStyle(
                      color: statusColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  backgroundColor: statusColor.withOpacity(0.15),
                  side: BorderSide(color: statusColor),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  IconData _icon(String method) {
    switch (method.toUpperCase()) {
      case "ABA":
        return Icons.qr_code;
      case "CARD":
        return Icons.credit_card;
      case "CASH":
        return Icons.payments_outlined;
      default:
        return Icons.payment;
    }
  }

  String _formatDate(DateTime d) {
    return "${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}";
  }
}
