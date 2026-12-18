import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_exception.dart';
import '../../core/routes.dart';
import '../../core/widgets/list_state_view.dart';
import 'trip.dart';
import 'trips_model.dart';

class TripsScreen extends StatelessWidget {
  const TripsScreen({super.key});
  Future<void> _edit(BuildContext context, [Trip? trip]) async {
    final saved = await Navigator.pushNamed<Trip>(
      context,
      Routes.form,
      arguments: trip,
    );
    if (saved != null && context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Saved ${saved.country}')));
    }
  }

  Future<void> _delete(BuildContext context, Trip trip) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Delete trip to ${trip.country}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (yes != true || !context.mounted || trip.id == null) return;
    try {
      await context.read<TripsModel>().remove(trip.id!);
    } on ApiException catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(errorMessage(e))));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final m = context.watch<TripsModel>();
    return Scaffold(
      appBar: AppBar(title: const Text('My trips')),
      floatingActionButton: FloatingActionButton(
        onPressed: m.saving ? null : () => _edit(context),
        child: const Icon(Icons.add),
      ),
      body: ListStateView(
        loading: m.loading,
        error: m.error,
        empty: m.items.isEmpty,
        emptyLabel: 'Your travel plans will appear here.',
        emptyAction: 'Plan a trip',
        onEmpty: () => _edit(context),
        retry: m.load,
        child: RefreshIndicator(
          onRefresh: m.load,
          child: ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            itemCount: m.items.length,
            itemBuilder: (_, i) {
              final trip = m.items[i];
              return ListTile(
                title: Text(trip.country),
                subtitle: Text(
                  '${trip.status} · ${trip.date.toIso8601String().split('T').first}',
                ),
                onTap: m.saving ? null : () => _edit(context, trip),
                trailing: m.saving
                    ? const CircularProgressIndicator()
                    : IconButton(
                        tooltip: 'Delete',
                        onPressed: () => _delete(context, trip),
                        icon: const Icon(Icons.delete_outline),
                      ),
              );
            },
          ),
        ),
      ),
    );
  }
}
