import "package:flutter/material.dart";
import "package:flutter/services.dart";

import "login_page.dart";
import "sell_page.dart";
import "till_store.dart";

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = await TillStore.open();
  runApp(WebPosApp(store: store));
}

class WebPosApp extends StatelessWidget {
  const WebPosApp({super.key, required this.store});

  final TillStore store;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "Web Corporation UG POS Non Efris",
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: "Roboto",
        scaffoldBackgroundColor: const Color(0xFFF5F3F0),
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFD80100), primary: const Color(0xFFD80100)),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFF5F3F0),
          foregroundColor: Color(0xFF201A1A),
          elevation: 0,
          systemOverlayStyle: SystemUiOverlayStyle.dark,
        ),
      ),
      home: AnimatedBuilder(
        animation: store,
        builder: (context, _) => store.user == null ? LoginPage(store: store) : SellPage(store: store),
      ),
    );
  }
}
