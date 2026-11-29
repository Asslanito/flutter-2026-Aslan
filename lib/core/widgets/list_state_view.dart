import 'package:flutter/material.dart';

import '../api/api_exception.dart';

String errorMessage(ApiException error) => switch (error) {
  NoConnectionException() => 'No connection',
  ServerException(:final status) => 'Server error ($status)',
  NotFoundException() => 'Item not found',
  UnauthorizedException() => 'Sign in again',
  BadResponseException(:final detail) => detail ?? 'Unreadable response',
};

class ListStateView extends StatelessWidget {
  const ListStateView({
    super.key,
    required this.loading,
    required this.error,
    required this.empty,
    required this.emptyLabel,
    required this.emptyAction,
    required this.onEmpty,
    required this.retry,
    required this.child,
  });
  final bool loading, empty;
  final ApiException? error;
  final String emptyLabel, emptyAction;
  final VoidCallback retry, onEmpty;
  final Widget child;
  @override
  Widget build(BuildContext context) {
    if (loading) return const Center(child: CircularProgressIndicator());
    final issue = error;
    if (issue == null && !empty) return child;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            issue == null ? Icons.explore_outlined : Icons.cloud_off_outlined,
            size: 42,
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              issue == null ? emptyLabel : errorMessage(issue),
              textAlign: TextAlign.center,
            ),
          ),
          FilledButton(
            onPressed: issue == null ? onEmpty : retry,
            child: Text(issue == null ? emptyAction : 'Retry'),
          ),
        ],
      ),
    );
  }
}
