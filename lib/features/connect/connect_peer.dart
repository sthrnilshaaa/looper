class ConnectPeer {
  const ConnectPeer({
    required this.deviceId,
    required this.name,
    required this.platform,
    required this.host,
    required this.port,
    required this.publicKeyBase64,
  });

  final String deviceId;
  final String name;
  final String platform;
  final String host;
  final int port;
  final String publicKeyBase64;

  @override
  bool operator ==(Object other) =>
      other is ConnectPeer && other.deviceId == deviceId;

  @override
  int get hashCode => deviceId.hashCode;
}
