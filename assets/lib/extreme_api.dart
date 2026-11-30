import 'dart:convert';
import 'package:http/http.dart' as http;
import 'config.dart';

class XtreamApi {
  static String get base => "${AppConfig.serverUrl}/player_api.php?username=${AppConfig.username}&password=${AppConfig.password}";

  static Future<List<dynamic>> getLiveStreams() async {
    final res = await http.get(Uri.parse("$base&action=get_live_streams"));
    return jsonDecode(res.body);
  }

  static Future<List<dynamic>> getVodStreams() async {
    final res = await http.get(Uri.parse("$base&action=get_vod_streams"));
    return jsonDecode(res.body);
  }

  static Future<List<dynamic>> getSeries() async {
    final res = await http.get(Uri.parse("$base&action=get_series"));
    return jsonDecode(res.body);
  }

  static String streamUrl(String streamId, String extension) {
    return "${AppConfig.serverUrl}/live/${AppConfig.username}/${AppConfig.password}/$streamId.$extension";
  }

  static String movieUrl(String streamId, String extension) {
    return "${AppConfig.serverUrl}/movie/${AppConfig.username}/${AppConfig.password}/$streamId.$extension";
  }
}
