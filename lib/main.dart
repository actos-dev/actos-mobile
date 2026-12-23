import 'package:material_ui/material_ui.dart';
import 'package:http/http.dart' as http;

import 'feed_api.dart';
import 'feed_page.dart';

void main() => runApp(ActosApp(client: http.Client()));

class ActosApp extends StatefulWidget {
  const ActosApp({super.key, required this.client});
  final http.Client client;

  @override
  State<ActosApp> createState() => _ActosAppState();
}

class _ActosAppState extends State<ActosApp> {
  @override
  void dispose() {
    widget.client.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Actos Mobile',
    debugShowCheckedModeBanner: false,
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    supportedLocales: const [Locale('en'), Locale('tr')],
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xff215b50)),
      scaffoldBackgroundColor: Colors.white,
    ),
    home: FeedPage(api: FeedApi(widget.client)),
  );
}
