import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/iptv_models.dart';

class IptvService {
  final String serverUrl;
  final String username;
  final String password;

  IptvService({
    required this.serverUrl,
    required this.username,
    required this.password,
  });

  String get _baseUrl => serverUrl.endsWith('/') 
      ? serverUrl.substring(0, serverUrl.length - 1) 
      : serverUrl;

  Future<bool> login() async {
    try {
      final url = Uri.parse('$_baseUrl/player_api.php?username=$username&password=$password');
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['user_info']['auth'] == 1;
      }
    } catch (e) {
      print('Login error: $e');
    }
    return false;
  }

  Future<List<IptvCategory>> getCategories() async {
    try {
      final url = Uri.parse('$_baseUrl/player_api.php?username=$username&password=$password&action=get_live_categories');
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final List data = json.decode(response.body);
        return data.map((json) => IptvCategory.fromJson(json)).toList();
      }
    } catch (e) {
      print('Get categories error: $e');
    }
    return [];
  }

  Future<List<IptvChannel>> getChannels(String categoryId) async {
    try {
      final url = Uri.parse('$_baseUrl/player_api.php?username=$username&password=$password&action=get_live_streams&category_id=$categoryId');
      final response = await http.get(url);
      if (response.statusCode == 200) {
        print('Canais JSON: ${response.body}'); // Log para ver se há URLs específicas
        final List data = json.decode(response.body);
        return data.map((json) => IptvChannel.fromJson(json)).toList();
      }
    } catch (e) {
      print('Get channels error: $e');
    }
    return [];
  }

  String buildStreamUrl(String streamId, {String extension = 'ts'}) {
    final ext = extension.isNotEmpty ? '.$extension' : '';
    return '$_baseUrl/live/$username/$password/$streamId$ext';
  }
}
