String? validateName(String? value) =>
    (value ?? '').trim().length < 2 ? 'Enter at least two characters' : null;
String? validateEmail(String? value) =>
    RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value ?? '')
    ? null
    : 'Enter a valid email';
