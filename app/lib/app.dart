import 'package:flutter/material.dart';

class LanaApp extends StatelessWidget {
  const LanaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'lana',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
      ),
      home: Scaffold(
        appBar: AppBar(title: const Text('lana')),
        body: const SizedBox.shrink(),
      ),
    );
  }
}
