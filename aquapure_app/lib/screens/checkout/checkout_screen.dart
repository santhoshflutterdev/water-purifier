import 'package:aquapure_shared/aquapure_shared.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../../core/utils/formatters.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/order_provider.dart';
import '../../services/firestore_service.dart';
import '../../services/payment_service.dart';
import '../../widgets/map_picker_sheet.dart';
import '../../widgets/razorpay_checkout_sheet.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _line1Ctrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  final _stateCtrl = TextEditingController();
  final _pincodeCtrl = TextEditingController();

  LatLng? _pinnedLatLng;
  String _paymentMethod = 'Razorpay';
  bool _placingOrder = false;
  late final PaymentService _paymentService;

  @override
  void initState() {
    super.initState();
    _paymentService = PaymentService();
    final user = context.read<AuthProvider>().currentUser;
    if (user != null) {
      _nameCtrl.text = user.name;
      _phoneCtrl.text = user.phone;
      if (user.addresses.isNotEmpty) {
        final addr = user.addresses.first;
        _line1Ctrl.text = addr.line1;
        _cityCtrl.text = addr.city;
        _stateCtrl.text = addr.state;
        _pincodeCtrl.text = addr.pincode;
        if (addr.latitude != null && addr.longitude != null) {
          _pinnedLatLng = LatLng(addr.latitude!, addr.longitude!);
        }
      }
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _line1Ctrl.dispose();
    _cityCtrl.dispose();
    _stateCtrl.dispose();
    _pincodeCtrl.dispose();
    _paymentService.dispose();
    super.dispose();
  }

  Future<void> _pickLocation() async {
    final result = await showModalBottomSheet<LatLng>(
      context: context,
      isScrollControlled: true,
      builder: (_) => MapPickerSheet(initialLocation: _pinnedLatLng),
    );
    if (result != null) {
      setState(() => _pinnedLatLng = result);
    }
  }

  Future<void> _placeOrder() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    final cart = context.read<CartProvider>();
    final orderProvider = context.read<OrderProvider>();
    final firestore = context.read<FirestoreService>();
    final user = auth.currentUser;
    if (user == null || cart.isEmpty) return;

    setState(() => _placingOrder = true);

    final orderId = firestore.newDocId(FirestoreCollections.orders);
    final paymentId = firestore.newDocId(FirestoreCollections.payments);
    final orderNumber =
        'AQP-${DateTime.now().millisecondsSinceEpoch.toString().substring(6)}';

    final shippingAddress = AddressModel(
      id: 'addr_${DateTime.now().millisecondsSinceEpoch}',
      label: 'Delivery',
      fullName: _nameCtrl.text.trim(),
      phone: _phoneCtrl.text.trim(),
      line1: _line1Ctrl.text.trim(),
      city: _cityCtrl.text.trim(),
      state: _stateCtrl.text.trim(),
      pincode: _pincodeCtrl.text.trim(),
      latitude: _pinnedLatLng?.latitude,
      longitude: _pinnedLatLng?.longitude,
      isDefault: true,
    );

    if (_paymentMethod == 'COD') {
      await _finalizeFirestoreOrder(
        orderId: orderId,
        orderNumber: orderNumber,
        paymentId: paymentId,
        user: user,
        cart: cart,
        orderProvider: orderProvider,
        shippingAddress: shippingAddress,
        paymentStatus: PaymentStatus.pending,
      );
      return;
    }

    if (kIsWeb || !_paymentService.isRazorpayConfigured) {
      final sheetResult = await showModalBottomSheet<PaymentResult>(
        context: context,
        isScrollControlled: true,
        builder: (_) => RazorpayCheckoutSheet(
          amountInRupees: cart.totalAmount,
          orderNumber: orderNumber,
          customerName: user.name,
        ),
      );
      if (!mounted) return;
      if (sheetResult == null || !sheetResult.success) {
        setState(() => _placingOrder = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(sheetResult?.errorMessage ?? 'Payment cancelled'),
          ),
        );
        return;
      }
      await _finalizeFirestoreOrder(
        orderId: orderId,
        orderNumber: orderNumber,
        paymentId: paymentId,
        user: user,
        cart: cart,
        orderProvider: orderProvider,
        shippingAddress: shippingAddress,
        paymentStatus: PaymentStatus.success,
        razorpayOrderId: sheetResult.orderId,
        razorpayPaymentId: sheetResult.paymentId,
        razorpaySignature: sheetResult.signature,
      );
      return;
    }

    final rzpOrderId = await _paymentService.createServerRazorpayOrder(
      amountInRupees: cart.totalAmount,
      receiptId: orderNumber,
    );

    _paymentService.openCheckout(
      amountInRupees: cart.totalAmount,
      orderNumber: orderNumber,
      customerName: user.name,
      customerEmail: user.email,
      customerPhone: user.phone,
      razorpayOrderId: rzpOrderId,
      onComplete: (result) async {
        if (!mounted) return;
        if (!result.success) {
          setState(() => _placingOrder = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(result.errorMessage ?? 'Payment failed')),
          );
          return;
        }

        await _finalizeFirestoreOrder(
          orderId: orderId,
          orderNumber: orderNumber,
          paymentId: paymentId,
          user: user,
          cart: cart,
          orderProvider: orderProvider,
          shippingAddress: shippingAddress,
          paymentStatus: PaymentStatus.success,
          razorpayOrderId: result.orderId,
          razorpayPaymentId: result.paymentId,
          razorpaySignature: result.signature,
        );
      },
    );
  }

  Future<void> _finalizeFirestoreOrder({
    required String orderId,
    required String orderNumber,
    required String paymentId,
    required UserModel user,
    required CartProvider cart,
    required OrderProvider orderProvider,
    required AddressModel shippingAddress,
    required String paymentStatus,
    String? razorpayOrderId,
    String? razorpayPaymentId,
    String? razorpaySignature,
  }) async {
    try {
      final now = DateTime.now();
      final order = OrderModel(
        id: orderId,
        orderNumber: orderNumber,
        userId: user.id,
        userName: user.name,
        userPhone: user.phone,
        userRole: user.role,
        items: List.of(cart.items),
        subtotal: cart.subtotal,
        tax: cart.tax,
        deliveryFee: cart.deliveryFee,
        totalAmount: cart.totalAmount,
        status: OrderStatus.placed,
        paymentId: paymentId,
        paymentMethod: _paymentMethod,
        paymentStatus: paymentStatus,
        shippingAddress: shippingAddress,
        statusHistory: [
          OrderStatusEntry(
            status: OrderStatus.placed,
            note: 'Order placed via AquaPure Android App',
            timestamp: now,
          ),
        ],
        createdAt: now,
        updatedAt: now,
      );

      final payment = PaymentModel(
        id: paymentId,
        orderId: orderId,
        orderNumber: orderNumber,
        userId: user.id,
        userName: user.name,
        amount: cart.totalAmount,
        method: _paymentMethod,
        razorpayOrderId: razorpayOrderId,
        razorpayPaymentId: razorpayPaymentId,
        signatureVerified: false,
        status: paymentStatus,
        createdAt: now,
      );

      await orderProvider.placeOrder(order: order, payment: payment);

      if (razorpayOrderId != null &&
          razorpayPaymentId != null &&
          razorpaySignature != null) {
        await _paymentService.verifyPaymentSignature(
          razorpayOrderId: razorpayOrderId,
          razorpayPaymentId: razorpayPaymentId,
          razorpaySignature: razorpaySignature,
          firestorePaymentId: paymentId,
        );
      }

      cart.clearCart();
      if (!mounted) return;
      setState(() => _placingOrder = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Order $orderNumber placed successfully!')),
      );
      context.go('/home');
      context.push('/order/$orderId');
    } catch (e) {
      if (!mounted) return;
      setState(() => _placingOrder = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Order failed: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'Delivery Address',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _nameCtrl,
              decoration: const InputDecoration(labelText: 'Recipient Name'),
              validator: (v) =>
                  Validators.requiredField(v, fieldName: 'Recipient Name'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _phoneCtrl,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'Phone Number'),
              validator: Validators.phone,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _line1Ctrl,
              decoration:
                  const InputDecoration(labelText: 'House / Street / Landmark'),
              validator: (v) =>
                  Validators.requiredField(v, fieldName: 'Address'),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _cityCtrl,
                    decoration: const InputDecoration(labelText: 'City'),
                    validator: (v) =>
                        Validators.requiredField(v, fieldName: 'City'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _stateCtrl,
                    decoration: const InputDecoration(labelText: 'State'),
                    validator: (v) =>
                        Validators.requiredField(v, fieldName: 'State'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _pincodeCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Pincode'),
              validator: Validators.pincode,
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _pickLocation,
              icon: const Icon(Icons.map_outlined),
              label: Text(
                _pinnedLatLng == null
                    ? 'Pin Exact Location on Map'
                    : 'Pinned: ${_pinnedLatLng!.latitude.toStringAsFixed(4)}, ${_pinnedLatLng!.longitude.toStringAsFixed(4)}',
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Payment Method',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            RadioListTile<String>(
              value: 'Razorpay',
              groupValue: _paymentMethod,
              onChanged: (v) => setState(() => _paymentMethod = v!),
              title: const Text('Razorpay (UPI / Card / NetBanking)'),
            ),
            RadioListTile<String>(
              value: 'COD',
              groupValue: _paymentMethod,
              onChanged: (v) => setState(() => _paymentMethod = v!),
              title: const Text('Cash on Delivery'),
            ),
            const SizedBox(height: 16),
            Card(
              child: ListTile(
                title: const Text('Total Payable (incl. 18% GST)'),
                trailing: Text(
                  Formatters.currency(cart.totalAmount),
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: _placingOrder || cart.isEmpty ? null : _placeOrder,
              child: _placingOrder
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Text('Pay & Place Order (${Formatters.currency(cart.totalAmount)})'),
            ),
          ],
        ),
      ),
    );
  }
}
