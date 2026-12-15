import 'dart:developer';

import '../../core/controller.dart';
import '../../core/errors.dart';

import 'model.dart';
import 'repository.dart';

class ProfileNotifier extends Controller {
  ProfileNotifier(this.repository);
  final ProfileRepository repository;

  String? token;
  Profile profile = const Profile();
  bool starting = true, busy = false;
  String? error;
  Future<void> restore() async {
    await _run(() async {
      profile = await repository.read();
      token = await repository.readToken();
      starting = false;
    });
  }

  Future<void> login(String login, String password) async {
    if (validateLogin(login) != null || validatePassword(password) != null) {
      return;
    }
    await _run(() async {
      const value = 'screen-club-demo';
      await repository.writeToken(value);
      token = value;
    });
  }

  Future<void> logout() => _run(() async {
    await repository.writeToken(null);
    token = null;
  });
  Future<void> expired() async {
    token = null;
    error = message(const Unauthorized401());
    changed();
    try {
      await repository.writeToken(null);
    } catch (e) {
      log('Session removal failed', error: e);
    }
  }

  Future<void> setTheme(ClubTheme value) => _run(() async {
    await repository.theme(value);
    profile = profile.withTheme(value);
  });
  Future<void> photo() => _run(() async {
    final path = await repository.takePhoto();
    if (path != null) profile = profile.withPhoto(path);
  });
  Future<void> _run(Future<void> Function() action) async {
    if (busy) return;
    busy = true;
    error = null;
    changed();
    try {
      await action();
    } catch (e) {
      log('Device operation failed', error: e);
      error = 'Could not complete this action. Try again.';
    } finally {
      busy = false;
      changed();
    }
  }
}
