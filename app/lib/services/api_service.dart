import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/form_definition.dart';

class ApiService {
  // Change this to your machine's IP when testing on Android device
  static const String _baseUrl = 'http://localhost:3000/api';

  Future<List<String>> getFormIds() async {
    final response = await http.get(Uri.parse('$_baseUrl/forms'));

    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body) as List;
      return data.map((e) => e as String).toList();
    }

    throw Exception('Failed to load form list: ${response.statusCode}');
  }

  Future<FormDefinition> getFormById(String id) async {
    final response = await http.get(Uri.parse('$_baseUrl/forms/$id'));

    if (response.statusCode == 200) {
      return FormDefinition.fromJson(
        jsonDecode(response.body) as Map<String, dynamic>,
      );
    }

    throw Exception('Failed to load form "$id": ${response.statusCode}');
  }
}
