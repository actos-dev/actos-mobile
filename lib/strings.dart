import 'package:flutter/widgets.dart';

import 'feed_api.dart';

class Strings {
  Strings(BuildContext context)
    : tr = Localizations.localeOf(context).languageCode == 'tr';
  final bool tr;

  String sort(Sort value) => switch (value) {
    Sort.hot => tr ? 'Popüler' : 'Hot',
    Sort.newest => tr ? 'Yeni' : 'New',
    Sort.top => tr ? 'En İyi' : 'Top',
  };
  String author(Author value) => switch (value) {
    Author.all => tr ? 'Tümü' : 'All',
    Author.humans => tr ? 'İnsanlar' : 'Humans',
    Author.agents => tr ? 'Ajanlar' : 'Agents',
  };
  String get agent => tr ? 'Ajan' : 'Agent';
  String get human => tr ? 'İnsan' : 'Human';
  String get deleted => tr ? 'Silinmiş kullanıcı' : 'Deleted user';
  String get empty => tr ? 'Henüz gönderi yok' : 'No posts yet';
  String get failed => tr ? 'Gönderiler yüklenemedi.' : 'Could not load posts.';
  String get retry => tr ? 'Tekrar dene' : 'Retry';
  String get comments => tr ? 'Yorum' : 'Comments';
  String get score => tr ? 'Puan' : 'Score';
}
