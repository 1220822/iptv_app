import 'package:flutter/material.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';
import '../models/iptv_models.dart';
import '../services/iptv_service.dart';

class PlayerScreen extends StatefulWidget {
  final IptvService iptvService;
  final IptvChannel channel;

  const PlayerScreen({super.key, required this.iptvService, required this.channel});

  @override
  State<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends State<PlayerScreen> {
  late final Player player = Player(
    configuration: const PlayerConfiguration(
      bufferSize: 32 * 1024 * 1024, // 32MB buffer para FHD fluido
    ),
  );
  late final VideoController controller = VideoController(player);
  bool _hasError = false;
  String? _errorMessage;
  bool _isBuffering = true;

  @override
  void initState() {
    super.initState();
    _setupListeners();
    _startPlayback();
  }

  void _setupListeners() {
    player.stream.error.listen((error) {
      final errorStr = error.toString().toLowerCase();
      if (errorStr.contains('seek') || errorStr.contains('property')) return;
      if (mounted) {
        setState(() {
          _hasError = true;
          _errorMessage = error.toString();
        });
      }
    });

    player.stream.buffering.listen((buffering) {
      if (mounted) setState(() => _isBuffering = buffering);
    });

    player.stream.playing.listen((playing) {
      if (playing && mounted) setState(() => _hasError = false);
    });
  }

  void _startPlayback() {
    final url = widget.iptvService.buildStreamUrl(widget.channel.streamId!);
    if (mounted) {
      setState(() {
        _hasError = false;
        _isBuffering = true;
      });
    }
    player.open(
      Media(
        url,
        httpHeaders: {
          'User-Agent': 'VLC/3.0.18 LibVLC/3.0.18',
          'Accept': '*/*',
          'Connection': 'keep-alive',
        },
      ),
    );
  }

  @override
  void dispose() {
    player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Center(
            child: Video(
              controller: controller,
              controls: NoVideoControls,
            ),
          ),
          if (_isBuffering && !_hasError)
            const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(color: Colors.white70),
                  SizedBox(height: 16),
                  Text('Estabilizando FHD...', style: TextStyle(color: Colors.white70)),
                ],
              ),
            ),
          if (_hasError)
            Container(
              color: Colors.black87,
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline, color: Colors.red, size: 80),
                    const SizedBox(height: 16),
                    const Text(
                      'Erro de reprodução',
                      style: TextStyle(color: Colors.white, fontSize: 24),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _errorMessage ?? 'Verifique a sua ligação',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.grey, fontSize: 13),
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: _startPlayback,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blueAccent,
                        padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                      ),
                      child: const Text('Tentar novamente'),
                    ),
                  ],
                ),
              ),
            ),
          Positioned(
            top: 40,
            left: 20,
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.white, size: 30),
                  onPressed: () => Navigator.pop(context),
                ),
                const SizedBox(width: 10),
                Text(
                  widget.channel.name,
                  style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
