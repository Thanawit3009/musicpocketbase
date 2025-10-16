import 'package:flutter/material.dart';
import 'tracks_list_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Music Tracks',
      theme: ThemeData(
          useMaterial3: true, colorSchemeSeed: const Color(0xFF3F51B5)),
      home: const TracksListPage(),
    );
  }
}
