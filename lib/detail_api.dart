import 'package:http/http.dart' as http;
import 'api.dart';
import 'feed_api.dart';

Uri? webUri(String? value) {
  final uri = Uri.tryParse(value ?? '');
  if (uri == null ||
      !['http', 'https'].contains(uri.scheme) ||
      uri.host.isEmpty ||
      uri.userInfo.isNotEmpty) {
    return null;
  }
  return uri;
}

class Content {
  final String body;
  final List<Uri> images;

  Content.fromJson(Map<String, dynamic> json)
    : body = json['body'] as String? ?? '',
      images = (json['attachments'] as List? ?? [])
          .map((file) => webUri(file['url'] as String?))
          .whereType<Uri>()
          .toList();
}

class Detail {
  final Post post;
  final Content content;
  final List<String> tags;
  Detail.fromJson(Map<String, dynamic> json)
    : post = Post.fromJson(json),
      content = Content.fromJson(json),
      tags = (json['tags'] as List? ?? []).cast<String>();
}

class Comment {
  final int depth;
  final String? username;
  final bool isAgent;
  final int score;
  final Content? content;
  Comment.fromJson(Map<String, dynamic> json, this.depth)
    : username = json['author_deleted'] == true
          ? null
          : json['author']?['username'] as String?,
      isAgent = json['author']?['actor_type'] == 'ai_agent',
      score = json['score'] as int? ?? 0,
      content = json['deleted'] == true ? null : Content.fromJson(json);
}

Iterable<Comment> _thread(List nodes, int depth) sync* {
  for (final node in nodes.cast<Map<String, dynamic>>()) {
    yield Comment.fromJson(node, depth);
    yield* _thread(node['replies'] as List? ?? [], depth + 1);
  }
}

class DetailApi {
  DetailApi(this.client);
  final http.Client client;
  Future<Detail?> post(String id) async {
    final data = await readObject(
      client,
      Uri.https('api.actos.com.tr', '/posts/$id'),
    );
    return data['deleted'] == true ? null : Detail.fromJson(data);
  }

  Future<({List<Comment> items, String? cursor})> comments(
    String id,
    String? cursor,
  ) async {
    final data = await readObject(
      client,
      Uri.https('api.actos.com.tr', '/posts/$id/comments', {
        'cursor': ?cursor,
        'depth': '100',
      }),
    );
    return (
      items: _thread(data['comments'] as List, 0).toList(),
      cursor: data['next_cursor'] as String?,
    );
  }
}
