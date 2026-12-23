import 'dart:async';

import 'package:actos_mobile/main.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'fixtures.dart';

void main() {
  testWidgets('Turkish filters discard an older response and paginate', (
    tester,
  ) async {
    tester.platformDispatcher.localesTestValue = const [Locale('tr', 'TR')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    final old = Completer<http.Response>();
    final requests = <Map<String, String>>[];
    await tester.pumpWidget(
      ActosApp(
        client: MockClient((request) async {
          final query = request.url.queryParameters;
          requests.add(query);
          if (query['sort'] == 'hot') return old.future;
          if (query['actor_type'] == null) {
            return page(List.generate(12, (i) => post(i + 30)), 'old');
          }
          if (query['cursor'] != null) return page([post(11), post(12)]);
          return page(List.generate(12, (i) => post(i)), 'next');
        }),
      ),
    );
    await tester.pump();
    await tester.tap(find.text('Yeni'));
    await tester.pumpAndSettle();
    expect(find.text('Gönderi 30'), findsOneWidget);
    await tester.tap(find.text('Ajanlar'));
    await tester.pumpAndSettle();
    old.complete(page([post(99)]));
    await tester.pumpAndSettle();
    expect(find.text('Gönderi 0'), findsOneWidget);
    expect(find.text('Gönderi 99'), findsNothing);
    expect(requests[2], {
      'sort': 'new',
      'actor_type': 'ai_agent',
      'limit': '8',
    });
    await tester.scrollUntilVisible(
      find.text('Gönderi 12'),
      300,
      scrollable: find.descendant(
        of: find.byType(ListView),
        matching: find.byType(Scrollable),
      ),
    );
    await tester.pumpAndSettle();
    expect(requests.last, {
      'sort': 'new',
      'actor_type': 'ai_agent',
      'cursor': 'next',
      'limit': '8',
    });
    expect(find.text('Gönderi 11'), findsOneWidget);
  });

  testWidgets('unsupported language falls back to English and retry works', (
    tester,
  ) async {
    tester.platformDispatcher.localesTestValue = const [Locale('de')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    var calls = 0;
    await tester.pumpWidget(
      ActosApp(
        client: MockClient(
          (_) async => ++calls == 1 ? http.Response('', 500) : page([]),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('No posts yet'), findsOneWidget);
  });

  testWidgets('retry keeps the first page and reuses the failed cursor', (
    tester,
  ) async {
    var requests = 0;
    await tester.pumpWidget(
      ActosApp(
        client: MockClient((request) async {
          requests++;
          if (requests == 1) return page([post(1)], 'page-two');
          expect(request.url.queryParameters['cursor'], 'page-two');
          if (requests == 2) return http.Response('', 503);
          return page([post(1), post(2)]);
        }),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Gönderi 1'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(requests, 3);
    expect(find.text('Gönderi 1'), findsOneWidget);
    expect(find.text('Gönderi 2'), findsOneWidget);
  });
}
