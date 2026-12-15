enum ClubTheme { system, light, dark }

class Profile {
  const Profile({this.theme = ClubTheme.system, this.photo});
  final ClubTheme theme;
  final String? photo;
  Profile withTheme(ClubTheme value) => Profile(theme: value, photo: photo);
  Profile withPhoto(String value) => Profile(theme: theme, photo: value);
}

String? validateLogin(String? value) =>
    (value ?? '').trim().isEmpty ? 'Enter a login.' : null;

String? validatePassword(String? value) =>
    (value ?? '').trim().isEmpty ? 'Enter a password.' : null;
