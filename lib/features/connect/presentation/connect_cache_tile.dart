import 'package:flutter/material.dart';

import '../connect_lan_cache.dart';

class ConnectCacheTile extends StatefulWidget {
  const ConnectCacheTile({super.key});

  @override
  State<ConnectCacheTile> createState() => _ConnectCacheTileState();
}

class _ConnectCacheTileState extends State<ConnectCacheTile> {
  final cache = ConnectLanCache.instance;

  @override
  void initState() {
    super.initState();
    cache.init().then((_) => cache.refreshUsage());
  }

  Future<void> _clear() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear Looper Connect cache?'),
        content: const Text(
          'This removes cached songs from this device. Originals stay on the sharing device.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Clear cache'),
          ),
        ],
      ),
    );
    if (confirmed == true) await cache.clear();
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: cache.usage,
    builder: (context, usage, _) {
      final (count, bytes) = usage ?? (0, 0);
      final mb = (bytes / (1024 * 1024)).toStringAsFixed(1);
      return ListTile(
        leading: const Icon(Icons.devices_rounded),
        title: const Text('Looper Connect cache'),
        subtitle: Text(
          usage == null
              ? 'Checking storage…'
              : "$count ${count == 1 ? 'song' : 'songs'} • $mb MB of 1 GB",
        ),
        trailing: IconButton(
          tooltip: 'Clear Looper Connect cache',
          onPressed: count == 0 ? null : _clear,
          icon: const Icon(Icons.delete_outline_rounded),
        ),
      );
    },
  );
}
