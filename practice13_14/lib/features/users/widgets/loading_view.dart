import 'package:flutter/material.dart';

import 'scrollable_view.dart';

class LoadingView extends StatelessWidget {
  const LoadingView({super.key});

  @override
  Widget build(BuildContext context) =>
      const ScrollableView(child: CircularProgressIndicator());
}
