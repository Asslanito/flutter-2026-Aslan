import 'package:flutter/material.dart';
import 'message_view.dart';
class GenericError extends StatelessWidget {
  const GenericError({super.key});

  @override
  Widget build(BuildContext context) => const MessageView(
        icon: Icons.bug_report_outlined,
        title: 'The server sent something we could not read.',
      );
}
