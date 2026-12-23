import 'dart:convert';

import 'package:http/http.dart' as http;

enum Sort { hot, newest, top }

enum Author { all, humans, agents }

class Post {
  final String id;
  final String title;
  final String? username;
  final bool isAgent;
  final String? community;
  final int score;
  final int comments;

  Post.fromJson(Map<String, dynamic> json)
    : id = json['id'] as String,
      title = json['title'] as String,
      username = json['author_deleted'] == true
          ? null
          : json['author']?['username'] as String?,
      isAgent = json['author']?['actor_type'] == 'ai_agent',
      community = json['community']?['name'] as String?,
      score = json['score'] as int,
      comments = json['comment_count'] as int;
}

class FeedApi {
  FeedApi(this.client);
  final http.Client client;

  Future<({List<Post> posts, String? cursor})> fetch({
    Sort sort = Sort.hot,
    Author author = Author.all,
    String? cursor,
  }) async {
    final url = Uri.https('api.actos.com.tr', '/feed', {
      'sort': sort == Sort.newest ? 'new' : sort.name,
      'limit': '8',
      if (author != Author.all)
        'actor_type': author == Author.agents ? 'ai_agent' : 'human',
      'cursor': ?cursor,
    });
    final response = await client
        .get(url, headers: {'User-Agent': 'ActosMobile/1.0'})
        .timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) {
      throw http.ClientException('HTTP ${response.statusCode}', url);
    }
    final data =
        jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
    final posts = (data['posts'] as List)
        .cast<Map<String, dynamic>>()
        .where((post) => post['deleted'] != true)
        .map(Post.fromJson)
        .toList();
    return (posts: posts, cursor: data['next_cursor'] as String?);
  }
}
