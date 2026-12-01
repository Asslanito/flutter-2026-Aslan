import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

import '../../core/store.dart';
import 'model.dart';

abstract interface class ProfileRepository {
  Future<String?> readToken();
  Future<void> writeToken(String? token);
  Future<Profile> read();
  Future<void> theme(ClubTheme value);
  Future<String?> takePhoto();
}

class DeviceProfileRepository implements ProfileRepository {
  DeviceProfileRepository(this.preferences, this.session);
  final SessionStore session;
  @override
  Future<String?> readToken() => session.read();
  @override
  Future<void> writeToken(String? token) => session.save(token);
  final Preferences preferences;
  @override
  Future<Profile> read() async {
    final theme = await preferences.read('theme');
    return Profile(
      theme: ClubTheme.values.firstWhere(
        (v) => v.name == theme,
        orElse: () => ClubTheme.system,
      ),
      photo: await preferences.read('avatar'),
    );
  }

  @override
  Future<void> theme(ClubTheme value) => preferences.save('theme', value.name);
  @override
  Future<String?> takePhoto() async {
    final image = await ImagePicker().pickImage(
      source: ImageSource.camera,
      maxWidth: 640,
      imageQuality: 80,
    );
    if (image == null) return null;
    final folder = await getApplicationDocumentsDirectory();
    final file = await File(
      image.path,
    ).copy('${folder.path}/chair-${DateTime.now().microsecondsSinceEpoch}.jpg');
    final previous = await preferences.read('avatar');
    await preferences.save('avatar', file.path);
    if (previous != null && previous.startsWith('${folder.path}/chair-')) {
      final old = File(previous);
      if (await old.exists()) await old.delete();
    }
    return file.path;
  }
}

class FakeProfileRepository extends DeviceProfileRepository {
  FakeProfileRepository(super.preferences, super.session);
  @override
  Future<String?> takePhoto() async {
    await preferences.save('avatar', 'demo');
    return 'demo';
  }
}
