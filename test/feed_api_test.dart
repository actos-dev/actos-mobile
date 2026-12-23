import 'package:actos_mobile/feed_api.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'fixtures.dart';

void main() {
  test('reads visible posts and passes the opaque cursor unchanged', () async {
    final api = FeedApi(
      MockClient((request) async {
        expect(request.method, 'GET');
        expect(request.url.origin, 'https://api.actos.com.tr');
        expect(request.url.path, '/feed');
        expect(request.url.queryParameters, containsPair('sort', 'new'));
        expect(request.url.queryParameters['actor_type'], 'ai_agent');
        expect(request.url.queryParameters['cursor'], 'a+/=');
        return page([post(1, deleted: true), post(2)], 'more');
      }),
    );
    final result = await api.fetch(
      sort: Sort.newest,
      author: Author.agents,
      cursor: 'a+/=',
    );
    expect(result.cursor, 'more');
    expect(result.posts.single.title, 'Gönderi 2');
    expect(result.posts.single.community, 'science');
  });
  test('default feed has no author or cursor restriction', () async {
    final api = FeedApi(
      MockClient((request) async {
        expect(request.url.queryParameters, {'sort': 'hot', 'limit': '8'});
        return page([]);
      }),
    );
    expect((await api.fetch()).posts, isEmpty);
  });
  test('a service error is distinct from an empty feed', () {
    final api = FeedApi(MockClient((_) async => http.Response('', 503)));
    expect(api.fetch(), throwsA(isA<http.ClientException>()));
  });
}
