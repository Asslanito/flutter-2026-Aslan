import 'package:flutter/material.dart';

import '../../core/errors.dart';
import '../../core/widgets.dart';
import '../catalogue/model.dart';
import 'model.dart';
import 'notifier.dart';

class ProgrammeScreen extends StatelessWidget {
  const ProgrammeScreen(this.controller, this.discover, {super.key});
  final ProgrammeNotifier controller;
  final VoidCallback discover;
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: controller,
    builder: (_, _) => PageBody([
      Text(controller.source, style: Theme.of(context).textTheme.bodyMedium),
      const SizedBox(height: 12),
      if (controller.loading)
        const Center(child: CircularProgressIndicator())
      else if (controller.error case final e?)
        ErrorPanel(e, controller.refresh)
      else ...[
        Align(
          alignment: Alignment.centerLeft,
          child: OutlinedButton.icon(
            onPressed: controller.refresh,
            icon: const Icon(Icons.refresh),
            label: const Text('Refresh programme'),
          ),
        ),
        if (controller.items.isEmpty)
          Notice(
            'Your programme is empty. Pick a series to plan the first discussion.',
            'Find a series',
            discover,
          ),
        for (final item in controller.items)
          Card(
            child: ListTile(
              title: Text(item.showName),
              subtitle: Text('${item.itineraryLabel}\n${item.question}'),
              onTap: () =>
                  openPage<void>(context, ScreeningScreen(controller, item)),
            ),
          ),
      ],
    ]),
  );
}

class ScreeningScreen extends StatefulWidget {
  const ScreeningScreen(this.controller, this.initial, {super.key});
  final ProgrammeNotifier controller;
  final Screening initial;
  @override
  State<ScreeningScreen> createState() => _ScreeningState();
}

class _ScreeningState extends State<ScreeningScreen> {
  late Future<Show?> details = widget.controller.details(widget.initial);
  bool failed = false;
  Screening get item => widget.controller.items.firstWhere(
    (s) => s.id == widget.initial.id,
    orElse: () => widget.initial,
  );
  Future<void> remove() async {
    if (!await confirm(context, 'Remove this discussion?', 'Remove') ||
        !mounted)
      return;
    final ok = await widget.controller.remove(item.id);
    if (!mounted) return;
    if (ok) {
      Navigator.pop(context);
    } else {
      setState(() => failed = true);
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.controller,
    builder: (_, _) => Scaffold(
      appBar: AppBar(title: const Text('Discussion details')),
      body: PageBody([
        Text(item.showName, style: Theme.of(context).textTheme.headlineMedium),
        Text(item.itineraryLabel),
        const SizedBox(height: 16),
        Text(item.question, style: Theme.of(context).textTheme.titleLarge),
        const Divider(),
        FutureBuilder<Show?>(
          future: details,
          builder: (_, snapshot) {
            if (snapshot.connectionState != ConnectionState.done)
              return const LinearProgressIndicator();
            if (snapshot.error case final ApiException error)
              return ErrorPanel(
                error,
                () => setState(() => details = widget.controller.details(item)),
              );
            return Text(
              snapshot.data?.description ?? 'Series details unavailable.',
            );
          },
        ),
        const SizedBox(height: 16),
        OutlinedButton(
          onPressed: widget.controller.busy
              ? null
              : () => openPage<bool>(
                  context,
                  ScreeningForm(widget.controller, item),
                ),
          child: const Text('Edit discussion'),
        ),
        TextButton(
          onPressed: widget.controller.busy ? null : remove,
          child: const Text('Remove discussion'),
        ),
        if (widget.controller.actionError case final ApiException e when failed)
          ErrorPanel(e, remove),
      ]),
    ),
  );
}

class ScreeningForm extends StatefulWidget {
  const ScreeningForm(this.controller, this.initial, {super.key});
  final ProgrammeNotifier controller;
  final Screening initial;
  @override
  State<ScreeningForm> createState() => _FormState();
}

class _FormState extends State<ScreeningForm> {
  final form = GlobalKey<FormState>();
  late String day = widget.initial.day, question = widget.initial.question;
  bool failed = false;
  Future<void> submit() async {
    if (form.currentState?.validate() != true) return;
    final s = widget.initial;
    final ok = await widget.controller.save(
      Screening(
        s.id,
        s.showId,
        s.showName,
        day.trim(),
        question.trim(),
        countryCode: s.countryCode,
        countryName: s.countryName,
      ),
    );
    if (!mounted) return;
    if (ok) {
      Navigator.pop(context, true);
    } else {
      setState(() => failed = true);
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.controller,
    builder: (_, _) => Scaffold(
      appBar: AppBar(
        title: Text(
          widget.initial.id.isEmpty ? 'New discussion' : 'Edit discussion',
        ),
      ),
      body: PageBody([
        Form(
          key: form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.initial.showName,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              if (widget.initial.countryName case final name?) Text(name),
              const SizedBox(height: 16),
              TextFormField(
                initialValue: day,
                decoration: const InputDecoration(
                  labelText: 'Screening date',
                  hintText: 'YYYY-MM-DD',
                ),
                validator: validateDay,
                onChanged: (v) => day = v,
                keyboardType: TextInputType.datetime,
              ),
              const SizedBox(height: 12),
              TextFormField(
                initialValue: question,
                minLines: 2,
                maxLines: 5,
                decoration: const InputDecoration(
                  labelText: 'Discussion question',
                ),
                validator: validateQuestion,
                onChanged: (v) => question = v,
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: widget.controller.busy ? null : submit,
                child: const Text('Save discussion'),
              ),
              if (widget.controller.actionError case final ApiException e
                  when failed)
                ErrorPanel(e, submit),
            ],
          ),
        ),
      ]),
    ),
  );
}
