/// Payment boundary. Cash on Delivery is the working MVP method.
/// UPI/Razorpay must only report success from a verified provider/webhook
/// response — never from the client alone. See docs/backend-setup.md.
enum PaymentMethod {
  cod('Cash on Delivery', 'Pay when your order arrives', true),
  upi('UPI', 'Setup required — see backend docs', false),
  razorpay(
    'Card / Netbanking (Razorpay)',
    'Setup required — see backend docs',
    false,
  );

  const PaymentMethod(this.label, this.subtitle, this.isAvailable);
  final String label;
  final String subtitle;
  final bool isAvailable;
}

abstract interface class PaymentService {
  /// Returns a provider reference on verified success, or null for COD
  /// (nothing to collect now). Throws if the method is not configured.
  Future<String?> authorize({
    required PaymentMethod method,
    required int amountPaise,
    required String orderReference,
  });
}

class CodPaymentService implements PaymentService {
  const CodPaymentService();

  @override
  Future<String?> authorize({
    required PaymentMethod method,
    required int amountPaise,
    required String orderReference,
  }) async {
    if (method != PaymentMethod.cod) {
      throw PaymentNotConfiguredException(method);
    }
    return null; // Collected on delivery.
  }
}

class PaymentNotConfiguredException implements Exception {
  const PaymentNotConfiguredException(this.method);
  final PaymentMethod method;
  @override
  String toString() =>
      '${method.label} is not configured yet. Add the provider keys and '
      'webhook verification described in docs/backend-setup.md.';
}
