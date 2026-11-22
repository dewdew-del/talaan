import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'theme.dart';

void main() {
  runApp(const ProviderScope(child: TalaanApp()));
}

class TalaanApp extends StatelessWidget {
  const TalaanApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Talaan',
      theme: talaanTheme(),
      home: const Scaffold(body: Center(child: Text('Talaan'))),
    );
  }
}
