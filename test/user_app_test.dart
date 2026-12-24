import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_assessment_amanjain/main.dart';
import 'package:flutter_assessment_amanjain/services/user_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

const _users = [
  {
    'id': 1,
    'name': 'Leanne Graham',
    'username': 'Bret',
    'email': 'Sincere@april.biz',
    'phone': '1-770-736-8031 x56442',
    'website': 'hildegard.org',
    'address': {
      'street': 'Kulas Light',
      'suite': 'Apt. 556',
      'city': 'Gwenborough',
      'zipcode': '92998-3874',
    },
    'company': {
      'name': 'Romaguera-Crona',
      'catchPhrase': 'Multi-layered client-server neural-net',
    },
  },
  {
    'id': 2,
    'name': 'Ervin Howell',
    'username': 'Antonette',
    'email': 'Shanna@melissa.tv',
    'phone': '010-692-6593 x09125',
    'website': 'anastasia.net',
  },
];

http.Response _usersResponse() => http.Response(jsonEncode(_users), 200);

Widget _app(MockClientHandler handler) =>
    UserListingApp(userService: UserService(client: MockClient(handler)));

void main() {
  testWidgets('shows a loader and then the users', (tester) async {
    await tester.pumpWidget(_app((_) async => _usersResponse()));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pumpAndSettle();
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.text('Leanne Graham'), findsOneWidget);
    expect(find.text('Sincere@april.biz'), findsOneWidget);
    expect(find.text('1-770-736-8031 x56442'), findsOneWidget);
  });

  testWidgets('filters by name, ignoring case', (tester) async {
    await tester.pumpWidget(_app((_) async => _usersResponse()));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'ERVIN');
    await tester.pump();
    expect(find.text('Ervin Howell'), findsOneWidget);
    expect(find.text('Leanne Graham'), findsNothing);

    await tester.enterText(find.byType(TextField), 'nobody');
    await tester.pump();
    expect(find.text('No users found'), findsOneWidget);

    await tester.tap(find.byTooltip('Clear search'));
    await tester.pump();
    expect(find.text('Leanne Graham'), findsOneWidget);
  });

  testWidgets('opens the details screen', (tester) async {
    await tester.pumpWidget(_app((_) async => _usersResponse()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Leanne Graham'));
    await tester.pumpAndSettle();
    expect(find.text('User Details'), findsOneWidget);
    expect(
      find.text('Apt. 556, Kulas Light, Gwenborough, 92998-3874'),
      findsOneWidget,
    );
  });

  testWidgets('shows an error and recovers on retry', (tester) async {
    var requestCount = 0;
    await tester.pumpWidget(
      _app((_) async {
        requestCount++;
        return requestCount == 1
            ? http.Response('Server error', 500)
            : _usersResponse();
      }),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('500'), findsOneWidget);

    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('Leanne Graham'), findsOneWidget);
  });

  for (final size in const [Size(320, 568), Size(1280, 800)]) {
    testWidgets('fits ${size.width.toInt()}px wide with large text', (
      tester,
    ) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);

      await tester.pumpWidget(_app((_) async => _usersResponse()));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Leanne Graham'), findsOneWidget);
    });
  }

  group('UserService', () {
    Future<void> expectApiError(MockClientHandler handler) => expectLater(
      UserService(client: MockClient(handler)).fetchUsers(),
      throwsA(isA<ApiException>()),
    );

    test('reports a network failure', () {
      return expectApiError((_) async => throw http.ClientException('offline'));
    });

    test('reports a response that is not JSON', () {
      return expectApiError((_) async => http.Response('<html>', 200));
    });

    test('reports JSON with the wrong shape', () {
      return expectApiError((_) async => http.Response('{"id": 1}', 200));
    });
  });
}
