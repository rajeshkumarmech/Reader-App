import 'package:flutter/material.dart';
import 'package:readerapp/Presentation/Readerscreen.dart';

void main() {
  runApp(ReaderApp());
}

class ReaderApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "Reader",
      debugShowCheckedModeBanner: false,
      home: ReaderHome(),
    );
  }
}
