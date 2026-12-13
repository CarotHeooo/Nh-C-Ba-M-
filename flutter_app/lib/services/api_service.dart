import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = 'https://nhacobame.maxtnoob.workers.dev';
  String? _token;

  Future<Map<String, dynamic>> login(String username, String password) async {
    final res = await http.post(
      Uri.parse('$baseUrl/api/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'username': username, 'password': password}),
    );
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    if (res.statusCode == 200) {
      _token = data['token'] as String;
      return data;
    }
    throw Exception(data['error'] ?? 'Dang nhap that bai');
  }

  Map<String, String> get _authHeaders => {
        'Content-Type': 'application/json',
        if (_token != null) 'Authorization': 'Bearer $_token',
      };

  Future<List<dynamic>> fetchMembers() async {
    final res = await http.get(Uri.parse('$baseUrl/api/members'), headers: _authHeaders);
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    return (data['members'] as List<dynamic>?) ?? [];
  }

  Future<void> addMember(Map<String, dynamic> payload) async {
    await http.post(Uri.parse('$baseUrl/api/members'), headers: _authHeaders, body: jsonEncode(payload));
  }

  Future<List<dynamic>> fetchTasks() async {
    final res = await http.get(Uri.parse('$baseUrl/api/tasks'), headers: _authHeaders);
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    return (data['tasks'] as List<dynamic>?) ?? [];
  }

  Future<void> toggleTask(int id) async {
    await http.patch(Uri.parse('$baseUrl/api/tasks/$id/toggle'), headers: _authHeaders);
  }

  Future<void> triggerSos(String sourceLabel, String lat, String lng, String address) async {
    await http.post(
      Uri.parse('$baseUrl/api/sos'),
      headers: _authHeaders,
      body: jsonEncode({'source_label': sourceLabel, 'lat': lat, 'lng': lng, 'address': address}),
    );
  }
}
