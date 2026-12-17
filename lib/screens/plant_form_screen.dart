import 'package:flutter/material.dart';

import '../models/plant.dart';
import '../state/scopes.dart';

/// Creates a new plant, or edits [plant] when it is given.
class PlantFormScreen extends StatefulWidget {
  const PlantFormScreen({super.key, this.plant});

  final Plant? plant;

  @override
  State<PlantFormScreen> createState() => _PlantFormScreenState();
}

class _PlantFormScreenState extends State<PlantFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.plant?.name);
  late final _location = TextEditingController(text: widget.plant?.location);
  late final _days = TextEditingController(text: widget.plant?.waterDays.toString());
  late bool _isIndoor = widget.plant?.isIndoor ?? false;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _location.dispose();
    _days.dispose();
    super.dispose();
  }

  String? _required(String? value) =>
      (value == null || value.trim().isEmpty) ? 'This field is required' : null;

  String? _validDays(String? value) {
    final days = int.tryParse(value?.trim() ?? '');
    if (days == null || days < 1 || days > 365) {
      return 'Enter a number of days from 1 to 365';
    }
    return null;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final store = PlantScope.read(context);
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final plant = Plant(
      id: widget.plant?.id,
      name: _name.text.trim(),
      location: _location.text.trim(),
      waterDays: int.parse(_days.text.trim()),
      isIndoor: _isIndoor,
    );

    setState(() => _saving = true);
    try {
      if (widget.plant == null) {
        await store.add(plant);
      } else {
        await store.update(plant);
      }
      if (mounted) navigator.pop();
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('$e')));
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.plant == null ? 'Add plant' : 'Edit plant'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _name,
              decoration: const InputDecoration(labelText: 'Plant name'),
              validator: _required,
            ),
            TextFormField(
              controller: _location,
              decoration: const InputDecoration(labelText: 'Location (e.g. Balcony)'),
              validator: _required,
            ),
            TextFormField(
              controller: _days,
              decoration: const InputDecoration(labelText: 'Water every (days)'),
              keyboardType: TextInputType.number,
              validator: _validDays,
            ),
            SwitchListTile(
              title: const Text('Indoor plant'),
              value: _isIndoor,
              onChanged: (value) => setState(() => _isIndoor = value),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _saving ? null : _save,
              child: Text(_saving ? 'Saving...' : 'Save'),
            ),
          ],
        ),
      ),
    );
  }
}
