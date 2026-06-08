import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class FieldInput extends StatelessWidget {
  final String label;
  final String? unit;
  final int min;
  final int max;
  final TextEditingController controller;
  final ValueChanged<int?> onChanged;

  const FieldInput({
    super.key,
    required this.label,
    this.unit,
    required this.min,
    required this.max,
    required this.controller,
    required this.onChanged,
  });

  String? _validate(String? value) {
    if (value == null || value.isEmpty) return 'Required';
    final n = int.tryParse(value);
    if (n == null) return 'Must be a whole number';
    if (n < min || n > max) return '$min–$max';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: TextFormField(
        key: Key('field_${label.replaceAll(' ', '_').toLowerCase()}'),
        controller: controller,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        decoration: InputDecoration(
          labelText: label,
          suffixText: unit,
          border: const OutlineInputBorder(),
          errorText: controller.text.isEmpty
              ? null
              : _validate(controller.text),
        ),
        onChanged: (v) => onChanged(int.tryParse(v)),
      ),
    );
  }
}
