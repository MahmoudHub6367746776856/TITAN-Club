import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:titan_club/main.dart';

class _MockStorage implements Storage {
  final Map<String, dynamic> _values = {};

  @override
  dynamic read(String key) => _values[key];

  @override
  Future<void> write(String key, dynamic value) async =>
      _values[key] = value;

  @override
  Future<void> delete(String key) async => _values.remove(key);

  @override
  Future<void> clear() async => _values.clear();

  @override
  Future<void> close() async {}
}

void main() {
  setUp(() {
    HydratedBloc.storage = _MockStorage();
  });

  testWidgets('Titan club login and dashboard render correctly',
      (tester) async {
    await tester.pumpWidget(const TitanClubApp());
    await tester.pumpAndSettle();

    // Login screen renders the premium brand and welcome statement.
    expect(find.text('TITAN CLUB'), findsOneWidget);
    expect(find.text('Welcome Back, Titan'), findsOneWidget);
    expect(find.text('SIGN IN'), findsOneWidget);

    // Sign in through the existing auth flow.
    await tester.enterText(find.byType(TextFormField).at(0), 'titan');
    await tester.enterText(find.byType(TextFormField).at(1), 'password');
    await tester.ensureVisible(find.text('SIGN IN'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('SIGN IN'));
    await tester.pumpAndSettle();

    expect(find.text('Welcome Back, Titan'), findsOneWidget);
    expect(find.text('ELITE TIER'), findsOneWidget);
    expect(find.text('ID: TC-84920'), findsOneWidget);
    expect(find.text("TODAY'S PROTOCOL"), findsOneWidget);
    expect(find.text('Hypertrophy Chest & Back'), findsOneWidget);
    expect(find.text('START SESSION'), findsOneWidget);
    expect(find.text('FACILITY STATUS'), findsOneWidget);
  });
}
