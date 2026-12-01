import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screen_club/core/store.dart';
import 'package:screen_club/features/profile/model.dart';
import 'package:screen_club/features/profile/notifier.dart';
import 'package:screen_club/features/profile/repository.dart';

class MemorySession implements SessionStore {
  String? value;
  @override
  Future<String?> read() async => value;
  @override
  Future<void> save(String? token) async {
    value = token;
  }
}

class MemoryProfile implements ProfileRepository {
  MemoryProfile([MemorySession? session])
    : session = session ?? MemorySession();
  final MemorySession session;
  @override
  Future<String?> readToken() => session.read();
  @override
  Future<void> writeToken(String? token) => session.save(token);
  Profile saved = const Profile();
  @override
  Future<Profile> read() async => saved;
  @override
  Future<void> theme(ClubTheme value) async {
    saved = saved.withTheme(value);
  }

  @override
  Future<String?> takePhoto() async => 'demo';
}

ProfileNotifier profile() => ProfileNotifier(MemoryProfile());
Future<void> screen(WidgetTester tester, Widget child) =>
    tester.pumpWidget(MaterialApp(home: Scaffold(body: child)));
