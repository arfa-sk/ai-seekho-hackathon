import 'dart:convert';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;
import 'package:xidmat_app/core/config/api_config.dart';

class ProviderApiService {
  String get baseUrl => ApiConfig.baseUrl;

  Future<List<dynamic>> fetchProviders({String? category}) async {
    try {
      String url = '$baseUrl/providers';
      if (category != null) {
        url += '?category=${Uri.encodeComponent(category)}';
      }
      final response = await http.get(Uri.parse(url));
      
      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to load providers');
      }
    } catch (e) {
      print('Error fetching providers: $e');
      return [];
    }
  }

  Future<Map<String, dynamic>?> analyzeIntent(String text) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/analyze-intent'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'text': text}),
      );
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return null;
    } catch (e) {
      print('Error analyzing intent: $e');
      return null;
    }
  }

  Future<Map<String, dynamic>?> fetchProviderDetails(String id) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/providers/$id'));
      
      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        return null;
      }
    } catch (e) {
      print('Error fetching provider details: $e');
      return null;
    }
  }
}
