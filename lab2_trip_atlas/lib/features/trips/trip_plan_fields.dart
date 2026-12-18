import 'package:flutter/material.dart';

class TripPlanFields extends StatelessWidget {
  const TripPlanFields({
    super.key,
    required this.status,
    required this.rating,
    required this.onStatus,
    required this.onRating,
  });
  final String status;
  final int rating;
  final ValueChanged<String> onStatus;
  final ValueChanged<int> onRating;
  @override
  Widget build(BuildContext context) => Column(
    children: [
      DropdownButtonFormField<String>(
        initialValue: status,
        decoration: const InputDecoration(labelText: 'Status'),
        items: [
          for (final x in ['Planned', 'Booked', 'Visited'])
            DropdownMenuItem(value: x, child: Text(x)),
        ],
        onChanged: (v) {
          if (v != null) onStatus(v);
        },
      ),
      DropdownButtonFormField<int>(
        initialValue: rating,
        decoration: const InputDecoration(labelText: 'Interest (1–5)'),
        items: [
          for (var i = 1; i <= 5; i++)
            DropdownMenuItem(value: i, child: Text('$i')),
        ],
        onChanged: (v) {
          if (v != null) onRating(v);
        },
      ),
    ],
  );
}
