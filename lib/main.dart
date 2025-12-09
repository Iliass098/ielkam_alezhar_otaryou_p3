import 'package:flutter/material.dart';
import 'package:ielkam_alezhar_otaryou_p1/views/main_view.dart';
import 'package:ielkam_alezhar_otaryou_p1/pages/items_list.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Practice 1',
      home: const FirstView(),
      routes: {
        '/items': (_) => const ItemsListPage(),   // NEW PAGE 3
      },
    );
  }
}
