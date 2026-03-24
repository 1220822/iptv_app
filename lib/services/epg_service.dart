import 'package:http/http.dart' as http;
import 'package:xml/xml.dart';

class EpgProgram {
  final String title;
  final DateTime start;
  final DateTime stop;
  final String? description;

  EpgProgram({
    required this.title,
    required this.start,
    required this.stop,
    this.description,
  });
}

class EpgService {
  final Map<String, List<EpgProgram>> _cache = {};

  Future<void> fetchEpg(String epgUrl) async {
    if (epgUrl.isEmpty) return;
    try {
      final response = await http.get(Uri.parse(epgUrl));
      if (response.statusCode == 200) {
        final document = XmlDocument.parse(response.body);
        final programs = document.findAllElements('programme');

        for (var element in programs) {
          final channelId = element.getAttribute('channel');
          if (channelId == null) continue;

          final title = element.findElements('title').first.innerText;
          final startStr = element.getAttribute('start')!;
          final stopStr = element.getAttribute('stop')!;
          final desc = element.findElements('desc').firstOrNull?.innerText;

          final program = EpgProgram(
            title: title,
            start: _parseEpgDate(startStr),
            stop: _parseEpgDate(stopStr),
            description: desc,
          );

          _cache.putIfAbsent(channelId, () => []).add(program);
        }
      }
    } catch (e) {
      print('EPG fetching error: $e');
    }
  }

  DateTime _parseEpgDate(String dateStr) {
    // Format usually: 20231027120000 +0000
    final year = int.parse(dateStr.substring(0, 4));
    final month = int.parse(dateStr.substring(4, 6));
    final day = int.parse(dateStr.substring(6, 8));
    final hour = int.parse(dateStr.substring(8, 10));
    final minute = int.parse(dateStr.substring(10, 12));
    final second = int.parse(dateStr.substring(12, 14));
    return DateTime(year, month, day, hour, minute, second);
  }

  EpgProgram? getCurrentProgram(String channelName) {
    // This is a simplification. Real EPG usually matches by channel ID from the M3U/API
    // For now we'll just return null or implement a better matcher if the user provides mapping.
    return null;
  }
}
