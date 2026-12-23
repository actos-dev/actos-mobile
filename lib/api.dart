import 'dart:convert';

import 'package:http/http.dart' as http;

Future<Map<String, dynamic>> readObject(http.Client client, Uri url) async {
  final response = await client
      .get(url, headers: {'User-Agent': 'ActosMobile/1.0'})
      .timeout(const Duration(seconds: 15));
  if (response.statusCode != 200) {
    throw http.ClientException('HTTP ${response.statusCode}', url);
  }
  return jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
}
