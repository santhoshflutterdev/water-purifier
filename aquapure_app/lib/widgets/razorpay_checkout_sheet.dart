import 'package:flutter/material.dart';
import '../core/utils/formatters.dart';
import '../services/payment_service.dart';

class RazorpayCheckoutSheet extends StatefulWidget {
  final double amountInRupees;
  final String orderNumber;
  final String customerName;

  const RazorpayCheckoutSheet({
    super.key,
    required this.amountInRupees,
    required this.orderNumber,
    required this.customerName,
  });

  @override
  State<RazorpayCheckoutSheet> createState() => _RazorpayCheckoutSheetState();
}

class _RazorpayCheckoutSheetState extends State<RazorpayCheckoutSheet>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final _upiCtrl = TextEditingController(text: 'customer@okicici');
  final _cardNumberCtrl = TextEditingController();
  final _expiryCtrl = TextEditingController();
  final _cvvCtrl = TextEditingController();
  final _cardHolderCtrl = TextEditingController();
  bool _processing = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _cardHolderCtrl.text = widget.customerName;
  }

  @override
  void dispose() {
    _tabController.dispose();
    _upiCtrl.dispose();
    _cardNumberCtrl.dispose();
    _expiryCtrl.dispose();
    _cvvCtrl.dispose();
    _cardHolderCtrl.dispose();
    super.dispose();
  }

  Future<void> _completePayment(String methodTag) async {
    if (_tabController.index == 1) {
      final digits = _cardNumberCtrl.text.replaceAll(RegExp(r'\s+'), '');
      if (digits.length < 12 ||
          _expiryCtrl.text.trim().length < 4 ||
          _cvvCtrl.text.trim().length < 3) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please enter valid Card Number, Expiry, and CVV.'),
          ),
        );
        return;
      }
    } else if (!_upiCtrl.text.contains('@')) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid UPI ID (e.g. name@upi).')),
      );
      return;
    }

    setState(() => _processing = true);
    await Future.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;
    Navigator.of(context).pop(
      PaymentResult(
        success: true,
        paymentId: 'pay_${methodTag}_${DateTime.now().millisecondsSinceEpoch}',
        orderId: 'order_${widget.orderNumber}',
        signature: 'verified_test_sig',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final upiPayload =
        'upi://pay?pa=aquapure@icici&pn=AquaPure&tr=${widget.orderNumber}&am=${widget.amountInRupees.toStringAsFixed(2)}&cu=INR';

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: SizedBox(
          height: MediaQuery.of(context).size.height * 0.76,
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary,
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(20)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.security_rounded, color: Colors.white),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'AquaPure Secure Checkout',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 16,
                            ),
                          ),
                          Text(
                            'Order ${widget.orderNumber}',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.85),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      Formatters.currency(widget.amountInRupees),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 18,
                      ),
                    ),
                  ],
                ),
              ),
              TabBar(
                controller: _tabController,
                tabs: const [
                  Tab(icon: Icon(Icons.qr_code_2), text: 'UPI / QR Code'),
                  Tab(icon: Icon(Icons.credit_card), text: 'Card Details'),
                ],
              ),
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    // Tab 1: UPI QR + UPI ID
                    SingleChildScrollView(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          Text(
                            'Scan QR with any UPI App (GPay, PhonePe, Paytm)',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 14),
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: Colors.grey.shade300),
                            ),
                            child: CustomPaint(
                              size: const Size(156, 156),
                              painter: _DeterministicQrPainter(upiPayload),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'UPI ID: aquapure@icici',
                            style: theme.textTheme.labelMedium,
                          ),
                          const SizedBox(height: 16),
                          TextField(
                            controller: _upiCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Or Pay via UPI ID',
                              hintText: 'yourname@okaxis',
                              prefixIcon: Icon(Icons.account_balance_wallet_outlined),
                            ),
                          ),
                          const SizedBox(height: 20),
                          FilledButton(
                            onPressed: _processing
                                ? null
                                : () => _completePayment('upi'),
                            child: _processing
                                ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : Text(
                                    'Verify & Pay ${Formatters.currency(widget.amountInRupees)}',
                                  ),
                          ),
                        ],
                      ),
                    ),
                    // Tab 2: Card Details
                    SingleChildScrollView(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          TextField(
                            controller: _cardNumberCtrl,
                            keyboardType: TextInputType.number,
                            maxLength: 19,
                            decoration: const InputDecoration(
                              labelText: 'Card Number',
                              hintText: '4111 1111 1111 1111',
                              prefixIcon: Icon(Icons.credit_card),
                              counterText: '',
                            ),
                          ),
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _expiryCtrl,
                                  keyboardType: TextInputType.datetime,
                                  maxLength: 5,
                                  decoration: const InputDecoration(
                                    labelText: 'Expiry (MM/YY)',
                                    hintText: '12/28',
                                    counterText: '',
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: TextField(
                                  controller: _cvvCtrl,
                                  keyboardType: TextInputType.number,
                                  obscureText: true,
                                  maxLength: 4,
                                  decoration: const InputDecoration(
                                    labelText: 'CVV',
                                    hintText: '123',
                                    counterText: '',
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          TextField(
                            controller: _cardHolderCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Cardholder Name',
                              prefixIcon: Icon(Icons.person_outline),
                            ),
                          ),
                          const SizedBox(height: 24),
                          FilledButton(
                            onPressed: _processing
                                ? null
                                : () => _completePayment('card'),
                            child: _processing
                                ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : Text(
                                    'Pay ${Formatters.currency(widget.amountInRupees)}',
                                  ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DeterministicQrPainter extends CustomPainter {
  final String data;

  _DeterministicQrPainter(this.data);

  @override
  void paint(Canvas canvas, Size size) {
    const modules = 21;
    final cell = size.width / modules;
    final paint = Paint()..color = Colors.black;

    void drawFinder(int row, int col) {
      for (int r = 0; r < 7; r++) {
        for (int c = 0; c < 7; c++) {
          final isBorder = r == 0 || r == 6 || c == 0 || c == 6;
          final isCenter = r >= 2 && r <= 4 && c >= 2 && c <= 4;
          if (isBorder || isCenter) {
            canvas.drawRect(
              Rect.fromLTWH((col + c) * cell, (row + r) * cell, cell, cell),
              paint,
            );
          }
        }
      }
    }

    drawFinder(0, 0);
    drawFinder(0, modules - 7);
    drawFinder(modules - 7, 0);

    int hash = data.hashCode;
    for (int r = 0; r < modules; r++) {
      for (int c = 0; c < modules; c++) {
        final inTopLeft = r < 8 && c < 8;
        final inTopRight = r < 8 && c >= modules - 8;
        final inBottomLeft = r >= modules - 8 && c < 8;
        if (inTopLeft || inTopRight || inBottomLeft) continue;

        hash = (hash * 1103515245 + 12345 + r * 31 + c) & 0x7fffffff;
        if (hash % 2 == 0) {
          canvas.drawRect(
            Rect.fromLTWH(c * cell, r * cell, cell, cell),
            paint,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DeterministicQrPainter oldDelegate) =>
      oldDelegate.data != data;
}
