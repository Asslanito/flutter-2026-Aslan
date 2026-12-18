import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_exception.dart';
import '../../core/widgets/list_state_view.dart';
import 'trip.dart';
import 'trips_model.dart';
import 'trip_destination_fields.dart';
import 'trip_plan_fields.dart';

class TripForm extends StatefulWidget {
  const TripForm({super.key, this.original, this.country});
  final Trip? original;
  final String? country;
  @override
  State<TripForm> createState() => _TripFormState();
}

class _TripFormState extends State<TripForm> {
  final key = GlobalKey<FormState>();
  late final country = TextEditingController(
    text: widget.original?.country ?? widget.country,
  );
  late final budget = TextEditingController(
    text: widget.original?.budget.toString() ?? '',
  );
  late final notes = TextEditingController(text: widget.original?.notes);
  late DateTime date =
      widget.original?.date ?? DateUtils.dateOnly(DateTime.now());
  late final day = TextEditingController(
    text: date.toIso8601String().split('T').first,
  );
  late String status = widget.original?.status ?? 'Planned';
  late int rating = widget.original?.rating ?? 3;
  bool dirty = false, busy = false;
  @override
  void dispose() {
    for (final c in [country, budget, notes, day]) {
      c.dispose();
    }
    super.dispose();
  }

  void _changed() {
    if (!dirty) setState(() => dirty = true);
  }

  Future<void> _leave(bool popped, Trip? value) async {
    if (popped || busy || !dirty) return;
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Discard unsaved changes?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Keep editing'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Discard'),
          ),
        ],
      ),
    );
    if (yes == true && mounted) Navigator.pop(context);
  }

  Future<void> _date() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: date,
      firstDate: DateTime(1900),
      lastDate: DateTime(2200),
    );
    if (picked == null || !mounted) return;
    setState(() {
      date = picked;
      day.text = date.toIso8601String().split('T').first;
      dirty = true;
    });
  }

  Future<void> _save() async {
    if (busy || !(key.currentState?.validate() ?? false)) return;
    setState(() => busy = true);
    try {
      final saved = await context.read<TripsModel>().save(
        Trip(
          id: widget.original?.id,
          country: country.text.trim(),
          date: date,
          status: status,
          budget: double.parse(budget.text.trim()),
          notes: notes.text.trim(),
          rating: rating,
        ),
      );
      if (mounted) Navigator.pop(context, saved);
    } on ApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(errorMessage(e))));
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => PopScope<Trip>(
    canPop: !dirty && !busy,
    onPopInvokedWithResult: _leave,
    child: Scaffold(
      appBar: AppBar(
        title: Text(widget.original == null ? 'Plan a trip' : 'Edit trip'),
      ),
      body: Form(
        key: key,
        onChanged: _changed,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TripDestinationFields(
              country: country,
              day: day,
              budget: budget,
              onDate: _date,
            ),
            TripPlanFields(
              status: status,
              rating: rating,
              onStatus: (v) => setState(() => status = v),
              onRating: (v) => setState(() => rating = v),
            ),
            TextFormField(
              controller: notes,
              decoration: const InputDecoration(labelText: 'Notes'),
              textInputAction: TextInputAction.done,
              onTapOutside: (_) =>
                  FocusManager.instance.primaryFocus?.unfocus(),
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: busy ? null : _save,
              child: busy
                  ? const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Save'),
            ),
          ],
        ),
      ),
    ),
  );
}
