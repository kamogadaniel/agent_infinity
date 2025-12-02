import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import 'server_list_screen.dart';
import '../widgets/common.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  @override
  _DashboardScreenState createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  Widget build(BuildContext context) {
    final auth = AuthService.instance;
    final user = auth.currentUser;

    // status label computed inline where needed

    return Scaffold(
      appBar: AppBar(
        title: const Text('Infinity Access'),
        actions: [
          IconButton(
              onPressed: () {
                auth.logout();
                Navigator.pushReplacementNamed(context, '/login');
              },
              icon: const Icon(Icons.logout))
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(kPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Account Status', style: Theme.of(context).textTheme.titleSmall),
                        const SizedBox(height: 6),
                        Row(children: [statusChip(user?.isActive ?? false, user?.isExpired ?? false)]),
                        if (user?.expiresAt != null) ...[
                          const SizedBox(height: 8),
                          Text('Expires: ${user!.expiresAt!.toLocal()}', style: Theme.of(context).textTheme.bodySmall),
                        ]
                      ],
                    ),
                    ElevatedButton.icon(
                      onPressed: () {
                        Navigator.push(context, MaterialPageRoute(builder: (_) => const ServerListScreen()));
                      },
                      icon: const Icon(Icons.dns),
                      label: const Text('Servers'),
                    )
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: const [
                  Text('Info', style: TextStyle(fontWeight: FontWeight.bold)),
                  SizedBox(height: 8),
                  Text('Admin manually activates users for 24 hours. After that period the account is automatically deactivated.'),
                ]),
              ),
            )
          ],
        ),
      ),
    );
  }
}
