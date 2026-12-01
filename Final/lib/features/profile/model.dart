enum ClubTheme { system, light, dark }

class Profile {
  const Profile({this.theme = ClubTheme.system, this.photo});
  final ClubTheme theme;
  final String? photo;
  Profile withTheme(ClubTheme value) => Profile(theme: value, photo: photo);
  Profile withPhoto(String value) => Profile(theme: theme, photo: value);
}

String? validateCode(String? value) => value?.trim().toUpperCase() == 'CLUB'
    ? null
    : 'Enter the demo club code CLUB.';
