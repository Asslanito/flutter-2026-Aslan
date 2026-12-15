import 'package:flutter/foundation.dart';

abstract class Controller extends ChangeNotifier {
  bool alive = true;
  void changed() {
    if (alive) notifyListeners();
  }

  @override
  void dispose() {
    alive = false;
    super.dispose();
  }
}
