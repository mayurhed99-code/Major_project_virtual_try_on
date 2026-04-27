import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/providers.dart';
import '../../domain/profile_models.dart';

class AddressFormPage extends ConsumerStatefulWidget {
  const AddressFormPage({super.key, this.initialAddress});

  final AppAddress? initialAddress;

  @override
  ConsumerState<AddressFormPage> createState() => _AddressFormPageState();
}

class _AddressFormPageState extends ConsumerState<AddressFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final _title = TextEditingController(
    text: widget.initialAddress?.title ?? 'Home',
  );
  late final _recipient = TextEditingController(
    text: widget.initialAddress?.recipient ?? 'Ananya Mehta',
  );
  late final _line1 = TextEditingController(
    text: widget.initialAddress?.line1 ?? '',
  );
  late final _line2 = TextEditingController(
    text: widget.initialAddress?.line2 ?? '',
  );
  late final _city = TextEditingController(
    text: widget.initialAddress?.city ?? '',
  );
  late final _state = TextEditingController(
    text: widget.initialAddress?.state ?? '',
  );
  late final _pincode = TextEditingController(
    text: widget.initialAddress?.pincode ?? '',
  );
  late final _phone = TextEditingController(
    text: widget.initialAddress?.phone ?? '',
  );
  bool _isDefault = false;

  @override
  void initState() {
    super.initState();
    _isDefault = widget.initialAddress?.isDefault ?? false;
  }

  @override
  void dispose() {
    _title.dispose();
    _recipient.dispose();
    _line1.dispose();
    _line2.dispose();
    _city.dispose();
    _state.dispose();
    _pincode.dispose();
    _phone.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.initialAddress == null ? 'Add Address' : 'Edit Address',
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            _Field(controller: _title, label: 'Label'),
            _Field(controller: _recipient, label: 'Recipient'),
            _Field(controller: _line1, label: 'Address line 1'),
            _Field(controller: _line2, label: 'Address line 2'),
            _Field(controller: _city, label: 'City'),
            _Field(controller: _state, label: 'State'),
            _Field(
              controller: _pincode,
              label: 'Pincode',
              keyboardType: TextInputType.number,
              validator: (value) {
                final trimmed = value?.trim() ?? '';
                if (!RegExp(r'^\d{6}$').hasMatch(trimmed)) {
                  return 'Enter a valid 6-digit pincode';
                }
                return null;
              },
            ),
            _Field(
              controller: _phone,
              label: 'Phone',
              keyboardType: TextInputType.phone,
              validator: (value) {
                final trimmed = value?.replaceAll(' ', '') ?? '';
                if (!RegExp(r'^\d{10}$').hasMatch(trimmed)) {
                  return 'Enter a valid 10-digit phone';
                }
                return null;
              },
            ),
            SwitchListTile(
              value: _isDefault,
              onChanged: (value) => setState(() => _isDefault = value),
              title: const Text('Set as default address'),
            ),
            const SizedBox(height: 16),
            FilledButton(onPressed: _save, child: const Text('Save address')),
          ],
        ),
      ),
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    final address = AppAddress(
      id:
          widget.initialAddress?.id ??
          'addr_${DateTime.now().millisecondsSinceEpoch}',
      title: _title.text.trim(),
      recipient: _recipient.text.trim(),
      line1: _line1.text.trim(),
      line2: _line2.text.trim(),
      city: _city.text.trim(),
      state: _state.text.trim(),
      pincode: _pincode.text.trim(),
      phone: _phone.text.replaceAll(' ', '').trim(),
      isDefault: _isDefault,
    );
    await ref.read(profileControllerProvider.notifier).saveAddress(address);
    if (mounted) {
      context.pop();
    }
  }
}

class _Field extends StatelessWidget {
  const _Field({
    required this.controller,
    required this.label,
    this.keyboardType,
    this.validator,
  });

  final TextEditingController controller;
  final String label;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        validator:
            validator ??
            (value) {
              if ((value?.trim().isEmpty ?? true)) {
                return 'Required';
              }
              return null;
            },
        decoration: InputDecoration(labelText: label),
      ),
    );
  }
}
