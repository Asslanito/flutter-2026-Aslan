import 'package:flutter/material.dart';

class TripDestinationFields extends StatelessWidget {
  const TripDestinationFields({
    super.key,
    required this.country,
    required this.day,
    required this.budget,
    required this.onDate,
  });
  final TextEditingController country, day, budget;
  final VoidCallback onDate;
  @override
  Widget build(BuildContext context) => Column(
    children: [
      TextFormField(
        controller: country,
        decoration: const InputDecoration(labelText: 'Country'),
        textInputAction: TextInputAction.next,
        validator: (v) => (v ?? '').trim().isEmpty ? 'Enter a country' : null,
      ),
      TextFormField(
        controller: day,
        readOnly: true,
        onTap: onDate,
        decoration: const InputDecoration(
          labelText: 'Travel date',
          suffixIcon: Icon(Icons.calendar_month),
        ),
      ),
      TextFormField(
        controller: budget,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        textInputAction: TextInputAction.next,
        decoration: const InputDecoration(labelText: 'Budget (USD)'),
        validator: (v) {
          final n = double.tryParse(v ?? '');
          return n == null || !n.isFinite || n < 0
              ? 'Enter a non-negative budget'
              : null;
        },
      ),
    ],
  );
}
