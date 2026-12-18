import '../../core/api/api_exception.dart';
import 'user.dart';
import 'user_repository.dart';

class FakeUserRepository implements UserRepository {
  FakeUserRepository({this.fail = false, this.delay = Duration.zero});
  final bool fail;
  final Duration delay;
  final _users = [
    for (final pair in [(1, 'Aida'), (2, 'Timur')])
      User(
        id: pair.$1,
        name: pair.$2,
        username: pair.$2.toLowerCase(),
        email: '${pair.$2.toLowerCase()}@example.org',
        phone: '',
        website: null,
        address: const Address(
          street: 'Abay',
          suite: '1',
          city: 'Almaty',
          zipcode: '050000',
          geo: Geo(lat: 43.24, lng: 76.89),
        ),
        company: (name: 'KBTU', catchPhrase: 'Learn together'),
      ),
  ];
  Future<void> _ready() async {
    if (delay != Duration.zero) await Future<void>.delayed(delay);
    if (fail) throw const NoConnectionException();
  }

  @override
  Future<UsersResult> getAll() async {
    await _ready();
    return (items: List<User>.unmodifiable(_users), fromCache: false);
  }

  @override
  Future<User> getById(int id) async {
    await _ready();
    return _users.firstWhere(
      (u) => u.id == id,
      orElse: () => throw const NotFoundException(),
    );
  }

  @override
  Future<User> create(User draft) async {
    await _ready();
    final saved = User.fromJson({...draft.toJson(), 'id': _users.length + 1});
    _users.add(saved);
    return saved;
  }
}
