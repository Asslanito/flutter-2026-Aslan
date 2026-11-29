import 'address.dart';
export 'geo.dart';
export 'address.dart';
class User {
  const User({
    required this.id,
    required this.name,
    required this.username,
    required this.email,
    required this.phone,
    required this.website,
    required this.address,
    required this.company,
  });

  final int id;
  final String name;
  final String username;
  final String email;
  final String phone; // raw, as sent
  final String? website; // the only optional field
  final Address address;
  final ({String name, String catchPhrase}) company;

  String get phoneDigits => phone.replaceAll(RegExp(r'[^\d+]'), '');

  factory User.fromJson(Map<String, dynamic> json) {
    final c = json['company'] as Map<String, dynamic>;
    return User(
      id: json['id'] as int,
      name: json['name'] as String,
      username: json['username'] as String,
      email: json['email'] as String,
      phone: json['phone'] as String,
      website: json['website'] as String?,
      address: Address.fromJson(json['address'] as Map<String, dynamic>),
      company: (
        name: c['name'] as String,
        catchPhrase: c['catchPhrase'] as String,
      ),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'username': username,
        'email': email,
        'phone': phone,
        'website': website,
        'address': address.toJson(),
        'company': {
          'name': company.name,
          'catchPhrase': company.catchPhrase,
        },
      };

  @override
  bool operator ==(Object other) => other is User && other.id == id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'User($id, $name, $email, ${address.city})';
}
