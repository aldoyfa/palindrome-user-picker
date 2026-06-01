import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:palindrome_user_picker/main.dart';

void main() {
  testWidgets('shows palindrome result dialog', (tester) async {
    await tester.pumpWidget(MyApp(repository: _FakeUserRepository()));

    await tester.enterText(find.byType(TextField).at(1), 'step on no pets');
    await tester.tap(find.text('CHECK'));
    await tester.pumpAndSettle();

    expect(find.text('isPalindrome'), findsOneWidget);
  });

  testWidgets('passes name and selected user back to second screen', (
    tester,
  ) async {
    await tester.pumpWidget(MyApp(repository: _FakeUserRepository()));

    await tester.enterText(find.byType(TextField).first, 'John Doe');
    await tester.tap(find.text('NEXT'));
    await tester.pumpAndSettle();

    expect(find.text('Welcome'), findsOneWidget);
    expect(find.text('John Doe'), findsOneWidget);
    expect(find.text('Selected User Name'), findsOneWidget);

    await tester.tap(find.text('Choose a User'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Janet Weaver'));
    await tester.pumpAndSettle();

    expect(find.text('Janet Weaver'), findsOneWidget);
    expect(find.text('Selected User Name'), findsNothing);
  });
}

class _FakeUserRepository implements UserRepository {
  @override
  Future<UsersPage> fetchUsers({
    required int page,
    required int perPage,
  }) async {
    return const UsersPage(
      page: 1,
      totalPages: 1,
      users: [
        User(
          id: 1,
          email: 'janet.weaver@reqres.in',
          firstName: 'Janet',
          lastName: 'Weaver',
          avatar: '',
        ),
      ],
    );
  }
}
