import 'package:flutter/material.dart';
import '../models/iptv_models.dart';
import '../services/iptv_service.dart';
import '../services/epg_service.dart';
import 'player_screen.dart';

class HomeScreen extends StatefulWidget {
  final IptvService iptvService;
  final String epgUrl;

  const HomeScreen({super.key, required this.iptvService, required this.epgUrl});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<IptvCategory> _categories = [];
  List<IptvChannel> _channels = [];
  IptvCategory? _selectedCategory;
  bool _isLoading = true;
  final EpgService _epgService = EpgService();

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final categories = await widget.iptvService.getCategories();
    if (categories.isNotEmpty) {
      // Sort categories: PT first, then alphabetically
      categories.sort((a, b) {
        final nameA = a.name.toUpperCase();
        final nameB = b.name.toUpperCase();
        final isPTA = nameA.startsWith('PT');
        final isPTB = nameB.startsWith('PT');

        if (isPTA && !isPTB) return -1;
        if (!isPTA && isPTB) return 1;
        return nameA.compareTo(nameB);
      });

      final channels = await widget.iptvService.getChannels(categories.first.id);
      setState(() {
        _categories = categories;
        _selectedCategory = categories.first;
        _channels = channels;
      });
    }
    await _epgService.fetchEpg(widget.epgUrl);
    setState(() => _isLoading = false);
  }

  Future<void> _onCategorySelected(IptvCategory category) async {
    setState(() => _selectedCategory = category);
    final channels = await widget.iptvService.getChannels(category.id);
    setState(() => _channels = channels);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_selectedCategory?.name ?? 'IPTV Channels')),
      drawer: Drawer(
        child: ListView.builder(
          itemCount: _categories.length,
          itemBuilder: (context, index) {
            final cat = _categories[index];
            return ListTile(
              title: Text(cat.name),
              selected: _selectedCategory?.id == cat.id,
              onTap: () {
                _onCategorySelected(cat);
                Navigator.pop(context);
              },
            );
          },
        ),
      ),
      body: _isLoading 
          ? const Center(child: CircularProgressIndicator())
          : GridView.builder(
              padding: const EdgeInsets.all(8),
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 250,
                childAspectRatio: 1.5,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
              ),
              itemCount: _channels.length,
              itemBuilder: (context, index) {
                final channel = _channels[index];
                return Focus(
                  onFocusChange: (focused) {
                    setState(() {}); // Rebuild for outline effect if needed
                  },
                  child: Builder(
                    builder: (context) {
                      final hasFocus = Focus.of(context).hasFocus;
                      return InkWell(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => PlayerScreen(
                                iptvService: widget.iptvService, 
                                channel: channel,
                              ),
                            ),
                          );
                        },
                        child: Card(
                          color: hasFocus ? Colors.blue.withOpacity(0.3) : null,
                          shape: RoundedRectangleBorder(
                            side: BorderSide(color: hasFocus ? Colors.blue : Colors.transparent, width: 2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              if (channel.logo != null && channel.logo!.isNotEmpty)
                                Expanded(child: Image.network(channel.logo!, errorBuilder: (_, __, ___) => const Icon(Icons.tv))),
                              if (channel.logo == null || channel.logo!.isEmpty)
                                const Expanded(child: Icon(Icons.tv, size: 50)),
                              Text(channel.name, textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis),
                            ],
                          ),
                        ),
                      );
                    }
                  ),
                );
              },
            ),
    );
  }
}
