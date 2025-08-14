import 'package:flutter/material.dart';
import 'pages/menu_page.dart';
import 'pages/data_page.dart';
import 'pages/plot_page.dart';

void main() {
  runApp(MyApp());//aca arranca la app
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BLE App',
      initialRoute: '/',
      routes: {
        '/data': (context) => DataPage(),
      },
      home: MenuPage(),
      debugShowCheckedModeBanner: false,
    );
  }
}