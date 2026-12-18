import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../trips/trips_model.dart';

class TripBadge extends StatelessWidget {
  const TripBadge({super.key});
  @override
  Widget build(BuildContext context) {
    // Only changes to the number of trips rebuild this badge.
    final count = context.select<TripsModel, int>(
      (model) => model.items.length,
    );
    return Badge.count(
      count: count,
      isLabelVisible: count > 0,
      child: const Icon(Icons.bookmark_border),
    );
  }
}
