import 'package:flutter/material.dart';
import 'payment_model.dart';

class PaymentDetailPage extends StatelessWidget {
  final Payment payment;

  const PaymentDetailPage({super.key, required this.payment});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.colorScheme.background,

      appBar: AppBar(
        title: const Text("Payment Detail"),
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: theme.colorScheme.onPrimary,
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Card(
            color: theme.colorScheme.surface,
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _row(theme, "Payment ID", payment.id.toString()),
                  _row(theme, "Customer", payment.customerName),
                  _row(
                    theme,
                    "Amount",
                    "\$${payment.amount.toStringAsFixed(2)}",
                  ),
                  _row(theme, "Method", payment.method),
                  _row(theme, "Status", payment.status),
                  _row(theme, "Created At", payment.createdAt.toString()),

                  const SizedBox(height: 24),

                  // ================= RECEIPT IMAGE =================
                  Text(
                    "Payment Receipt",
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 12),

                  if (payment.receiptUrl != null)
                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => _FullScreenImagePage(
                              imageUrl: payment.receiptUrl!,
                            ),
                          ),
                        );
                      },
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          height:
                              MediaQuery.of(context).size.height * 0.45,
                          width: double.infinity,
                          color: theme.dividerColor.withOpacity(0.1),
                          child: Image.network(
                            payment.receiptUrl!,
                            fit: BoxFit.contain,
                            errorBuilder: (_, __, ___) =>
                                Icon(
                              Icons.broken_image,
                              size: 120,
                              color: theme.hintColor,
                            ),
                          ),
                        ),
                      ),
                    )
                  else
                    Text(
                      "No receipt uploaded",
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.hintColor,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ================= ROW ITEM =================
  Widget _row(ThemeData theme, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Text(
            value,
            style: theme.textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}

// ================= FULL SCREEN IMAGE VIEW =================
class _FullScreenImagePage extends StatelessWidget {
  final String imageUrl;

  const _FullScreenImagePage({required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: Colors.black,

      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: const Text("Receipt"),
      ),

      body: Center(
        child: InteractiveViewer(
          minScale: 0.5,
          maxScale: 4.0,
          child: Image.network(imageUrl),
        ),
      ),
    );
  }
}
