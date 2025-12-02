import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/server.dart';
import '../services/server_service.dart';
import '../services/auth_service.dart';
import '../widgets/common.dart';

class ServerListScreen extends StatefulWidget {
  const ServerListScreen({Key? key}) : super(key: key);

  @override
  _ServerListScreenState createState() => _ServerListScreenState();
}

class _ServerListScreenState extends State<ServerListScreen> {
  late Future<List<Server>> _future;

  @override
  void initState() {
    super.initState();
    _future = ServerService.instance.fetchServers();
  }

  void _requestConfig(Server server) async {
    final auth = AuthService.instance;
    final user = auth.currentUser;
    if (user == null) {
      _showMessage('Not authenticated');
      return;
    }
    if (!user.isActive || user.isExpired) {
      _showMessage('Your account has expired. Please contact admin to renew.');
      return;
    }

    try {
      final cfg = await ServerService.instance.fetchConfig(server);
      await showDialog(
          context: context,
          builder: (_) => AlertDialog(
                title: Text('WireGuard config - ${server.name}'),
                content: SingleChildScrollView(child: SelectableText(cfg)),
                actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close'))],
              ));
    } catch (e) {
      _showMessage(e.toString());
    }
  }

  void _showMessage(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Available Servers')),
      body: FutureBuilder<List<Server>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
          if (snapshot.hasError) return Center(child: Text('Error: ${snapshot.error}'));
          final servers = snapshot.data ?? [];
          return ListView.builder(
            padding: const EdgeInsets.all(kPadding),
            itemCount: servers.length,
            itemBuilder: (context, index) {
              final s = servers[index];
              return Card(
                margin: const EdgeInsets.symmetric(vertical: 8),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  leading: const CircleAvatar(child: Icon(Icons.cloud, color: Colors.white), backgroundColor: Colors.indigo),
                  title: Text(s.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text('${s.ip}:${s.port}'),
                  trailing: Wrap(spacing: 8, children: [
                    IconButton(
                        tooltip: 'Copy IP',
                        onPressed: () {
                          Clipboard.setData(ClipboardData(text: '${s.ip}:${s.port}'));
                          _showMessage('IP copied to clipboard');
                        },
                        icon: const Icon(Icons.copy)),
                    ElevatedButton(onPressed: () => _requestConfig(s), child: const Text('Get Config')),
                  ]),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
