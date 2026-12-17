import 'package:aquapure_shared/aquapure_shared.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../../core/utils/formatters.dart';
import '../../providers/auth_provider.dart';
import '../../providers/service_provider.dart';
import '../../services/firestore_service.dart';
import '../../widgets/map_picker_sheet.dart';

class ServiceBookingScreen extends StatefulWidget {
  const ServiceBookingScreen({super.key});

  @override
  State<ServiceBookingScreen> createState() => _ServiceBookingScreenState();
}

class _ServiceBookingScreenState extends State<ServiceBookingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _productCtrl = TextEditingController(text: 'AquaPure RO + UV Purifier');
  final _addressCtrl = TextEditingController();
  final _descCtrl = TextEditingController();

  String _serviceType = ServiceTypes.installation;
  String _slot = '10:00 AM - 01:00 PM';
  DateTime _preferredDate = DateTime.now().add(const Duration(days: 1));
  LatLng? _latLng;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthProvider>().currentUser;
    if (user != null && user.addresses.isNotEmpty) {
      _addressCtrl.text = user.addresses.first.formatted;
    }
  }

  @override
  void dispose() {
    _productCtrl.dispose();
    _addressCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final user = context.read<AuthProvider>().currentUser;
    if (user == null) return;

    setState(() => _submitting = true);
    final firestore = context.read<FirestoreService>();
    final id = firestore.newDocId(FirestoreCollections.serviceRequests);
    final ticketNumber =
        'SRV-${DateTime.now().millisecondsSinceEpoch.toString().substring(6)}';
    final now = DateTime.now();

    final req = ServiceRequestModel(
      id: id,
      ticketNumber: ticketNumber,
      userId: user.id,
      userName: user.name,
      userPhone: user.phone,
      productName: _productCtrl.text.trim(),
      serviceType: _serviceType,
      preferredDate: _preferredDate,
      preferredSlot: _slot,
      description: _descCtrl.text.trim(),
      address: _addressCtrl.text.trim(),
      latitude: _latLng?.latitude,
      longitude: _latLng?.longitude,
      status: ServiceStatus.requested,
      createdAt: now,
      updatedAt: now,
    );

    try {
      await context.read<ServiceProvider>().createRequest(req);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Service Ticket $ticketNumber booked!')),
      );
      context.pop();
    } catch (e) {
      if (!mounted) return;
      setState(() => _submitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to book service: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Book Technician Service')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            DropdownButtonFormField<String>(
              initialValue: _serviceType,
              decoration: const InputDecoration(labelText: 'Service Type'),
              items: ServiceTypes.all
                  .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                  .toList(),
              onChanged: (v) => setState(() => _serviceType = v!),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _productCtrl,
              decoration: const InputDecoration(labelText: 'Purifier Model'),
              validator: (v) =>
                  Validators.requiredField(v, fieldName: 'Purifier Model'),
            ),
            const SizedBox(height: 14),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Preferred Date'),
              subtitle: Text(Formatters.date(_preferredDate)),
              trailing: const Icon(Icons.calendar_today_outlined),
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _preferredDate,
                  firstDate: DateTime.now(),
                  lastDate: DateTime.now().add(const Duration(days: 30)),
                );
                if (picked != null) {
                  setState(() => _preferredDate = picked);
                }
              },
            ),
            DropdownButtonFormField<String>(
              initialValue: _slot,
              decoration: const InputDecoration(labelText: 'Time Slot'),
              items: const [
                DropdownMenuItem(
                    value: '10:00 AM - 01:00 PM',
                    child: Text('10:00 AM - 01:00 PM')),
                DropdownMenuItem(
                    value: '01:00 PM - 04:00 PM',
                    child: Text('01:00 PM - 04:00 PM')),
                DropdownMenuItem(
                    value: '04:00 PM - 07:00 PM',
                    child: Text('04:00 PM - 07:00 PM')),
              ],
              onChanged: (v) => setState(() => _slot = v!),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _addressCtrl,
              maxLines: 2,
              decoration: const InputDecoration(labelText: 'Service Address'),
              validator: (v) =>
                  Validators.requiredField(v, fieldName: 'Address'),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () async {
                final loc = await showModalBottomSheet<LatLng>(
                  context: context,
                  isScrollControlled: true,
                  builder: (_) => MapPickerSheet(initialLocation: _latLng),
                );
                if (loc != null) setState(() => _latLng = loc);
              },
              icon: const Icon(Icons.location_on_outlined),
              label: Text(
                _latLng == null
                    ? 'Attach GPS Location (Optional)'
                    : 'Pinned: ${_latLng!.latitude.toStringAsFixed(4)}, ${_latLng!.longitude.toStringAsFixed(4)}',
              ),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _descCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Issue / Notes',
                hintText: 'E.g., low water flow, TDS check, new installation',
              ),
              validator: (v) =>
                  Validators.requiredField(v, fieldName: 'Description'),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _submitting ? null : _submit,
              child: _submitting
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text('Submit Service Request'),
            ),
          ],
        ),
      ),
    );
  }
}
