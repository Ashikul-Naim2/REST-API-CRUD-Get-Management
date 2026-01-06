import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:productapp/page/post_list_getx.dart';
import 'package:productapp/page/post_list_setstate.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'REST CRUD',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const PostListSetStatePage(),
    );
  }
}
