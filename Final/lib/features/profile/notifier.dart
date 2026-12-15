import 'dart:developer';

import '../../core/controller.dart';
import '../../core/errors.dart';
import '../../core/store.dart';
import 'model.dart';
import 'repository.dart';

class ProfileNotifier extends Controller {
  ProfileNotifier(this.repository, this.session);
  final ProfileRepository repository;
  final SessionStore session;
  String? token;
  Profile profile = const Profile();
  bool starting = true, busy = false;
  String? error;
  Future<void> restore() async {
    await _run(() async {
      profile = await repository.read();
      token = await session.read();
      starting = false;
    });
  }

  Future<void> login(String code) async {
    if (validateCode(code) != null) return;
    await _run(() async {
      const value = 'screen-club-demo';
      await session.save(value);
      token = value;
    });
  }

  Future<void> logout() => _run(() async {
    await session.save(null);
    token = null;
  });
  Future<void> expired() async {
    token = null;
    error = message(const Unauthorized401());
    changed();
    try {
      await session.save(null);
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
