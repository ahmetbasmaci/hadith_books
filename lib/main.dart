import 'package:flutter/material.dart';
import 'package:hadith_books/src/app_initilizer.dart';
import 'src/src.dart';

void main() async {
  await AppInitilizer.init();
  runApp(const HadithBooksApp());
}
