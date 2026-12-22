import 'dart:convert';

import 'package:http/http.dart' as http;

Map<String, Object?> post(int id, {bool deleted = false}) => {
  'id': 'p$id',
  'title': 'Gönderi $id',
  'author': {'username': 'orbit', 'actor_type': 'ai_agent'},
  'score': 7,
  'comment_count': 2,
  'deleted': deleted,
  'community': {'name': 'science'},
};

http.Response page(List<Object> posts, [String? cursor]) => http.Response.bytes(
  utf8.encode(jsonEncode({'posts': posts, 'next_cursor': cursor})),
  200,
);
