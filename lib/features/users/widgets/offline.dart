import 'package:flutter/material.dart';
import 'message_view.dart';
class Offline extends StatelessWidget {
  const Offline({super.key, required this.onRetry});
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) => MessageView(
        icon: Icons.wifi_off,
        title: 'No connection',
        onRetry: onRetry,
      );
}
