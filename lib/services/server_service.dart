import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/server.dart';
import 'auth_service.dart';

class ServerService {
  static final ServerService _instance = ServerService._internal();
  factory ServerService() => _instance;
  ServerService._internal();

  static ServerService get instance => _instance;

  final String serversUrl = 'https://kamogadaniel.pythonanywhere.com/servers.json';
  final String baseUrl = 'https://kamogadaniel.pythonanywhere.com';

  Future<List<Server>> fetchServers() async {
    final uri = Uri.parse(serversUrl);
    final res = await http.get(uri);
    if (res.statusCode == 200) {
      final Map<String, dynamic> body = json.decode(res.body);
      final List<dynamic> items = body['servers'] ?? [];
      return items.map((e) => Server.fromJson(e)).toList();
    } else {
      throw Exception('Failed to load servers: ${res.statusCode}');
    }
  }

  Future<String> fetchConfig(Server server) async {
    final auth = AuthService.instance;
    final user = auth.currentUser;
    if (user == null) throw Exception('Not authenticated');
    if (!user.isActive || user.isExpired) {
      throw Exception('Account expired/inactive');
    }

    final encoded = Uri.encodeComponent(server.name);
    final uri = Uri.parse('$baseUrl/config/$encoded');
    final res = await http.get(uri);
    if (res.statusCode == 200) {
      return res.body;
    } else if (res.statusCode == 403) {
      throw Exception('Access denied or expired');
    } else {
      throw Exception('Failed to fetch config: ${res.statusCode}');
    }
  }
}
