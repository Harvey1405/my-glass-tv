import 'dart:convert';
import 'package:flutter/services.dart';

class AppConfig {
  static String serverUrl = "";
  static String username = "";
  static String password = "";
  static String appName = "My Glass TV";

  static Future<void> load() async {
    final data = await rootBundle.loadString('assets/config.json');
    final json = jsonDecode(data);
    serverUrl = json['serverUrl'];
    username = json['username'];
    password = json['password'];
    appName = json['appName'] ?? "My Glass TV";
  }
}
