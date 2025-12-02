class Server {
  final String name;
  final String ip;
  final int port;

  Server({required this.name, required this.ip, required this.port});

  factory Server.fromJson(Map<String, dynamic> json) {
    return Server(
      name: json['name'] ?? '',
      ip: json['ip'] ?? '',
      port: json['port'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'ip': ip,
        'port': port,
      };
}
