import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_airgap/flutter_airgap.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final _flutterAirgapPlugin = FlutterAirgap();

  @override
  void initState() {
    super.initState();
    initPlatformState();
  }

  // Platform messages are asynchronous, so we initialize in an async method.
  Future<void> initPlatformState() async {}

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: const Text('Plugin example app')),
        body: Center(
          child: Column(
            children: [
              ElevatedButton(
                onPressed: () async {
                  final data = await _flutterAirgapPlugin.scan();
                  print("Data $data");
                },
                child: Text("Scan"),
              ),
              ElevatedButton(
                onPressed: () {
                  _flutterAirgapPlugin.show(utf8.encode("Salam"), "Test");
                },
                child: Text("Show"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
