import 'package:flutter/material.dart';
import 'xtream_api.dart';
import 'player_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<dynamic> allLive = [];
  List<dynamic> allMovies = [];
  List<dynamic> allSeries = [];
  List<dynamic> categories = [];
  String selectedCat = "All";
  int tab = 0;
  bool loading = true;
  String search = "";

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final live = await XtreamApi.getLiveStreams();
    final movies = await XtreamApi.getVodStreams();
    final series = await XtreamApi.getSeries();
    final cats = <String>{"All"};
    for (var e in live) {
      if (e['category_id'] != null) cats.add(e['category_id'].toString());
    }
    setState(() {
      allLive = live; allMovies = movies; allSeries = series;
      categories = cats.toList(); loading = false;
    });
  }

  List<dynamic> get filtered {
    List<dynamic> base = tab == 0 ? allLive : tab == 1 ? allMovies : allSeries;
    if (tab == 0 && selectedCat != "All") {
      base = base.where((e) => e['category_id'].toString() == selectedCat).toList();
    }
    if (search.isNotEmpty) {
      base = base.where((e) => (e['name'] ?? "").toString().toLowerCase().contains(search.toLowerCase())).toList();
    }
    return base;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A12),
      body: loading
          ? const Center(child: CircularProgressIndicator(color: Colors.white))
          : Row(
              children: [
                Container(
                  width: 170,
                  color: const Color(0xFF12121E),
                  child: Column(
                    children: [
                      const Padding(
                        padding: EdgeInsets.all(16),
                        child: Text("My Glass TV", style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                      ),
                      _tabButton(0, "Live TV"),
                      _tabButton(1, "Movies"),
                      _tabButton(2, "Series"),
                      const Divider(color: Colors.white12),
                      Expanded(
                        child: ListView.builder(
                          itemCount: categories.length,
                          itemBuilder: (_, i) {
                            final c = categories[i];
                            final selected = c == selectedCat && tab == 0;
                            return InkWell(
                              onTap: () => setState(() { selectedCat = c; tab = 0; }),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                color: selected ? Colors.blue.withOpacity(0.2) : Colors.transparent,
                                child: Text(c, style: TextStyle(color: selected ? Colors.white : Colors.grey)),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(12),
                        child: TextField(
                          onChanged: (v) => setState(() => search = v),
                          style: const TextStyle(color: Colors.white),
                          decoration: InputDecoration(
                            hintText: "Search...",
                            hintStyle: const TextStyle(color: Colors.grey),
                            prefixIcon: const Icon(Icons.search, color: Colors.grey),
                            filled: true,
                            fillColor: const Color(0xFF1A1A28),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                          ),
                        ),
                      ),
                      Expanded(
                        child: GridView.builder(
                          padding: const EdgeInsets.all(12),
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 4, childAspectRatio: 0.75, crossAxisSpacing: 12, mainAxisSpacing: 12),
                          itemCount: filtered.length,
                          itemBuilder: (_, i) {
                            final item = filtered[i];
                            final name = item['name'] ?? "";
                            final icon = item['stream_icon'] ?? item['cover'] ?? "";
                            return InkWell(
                              onTap: () {
                                final id = item['stream_id'].toString();
                                final ext = tab == 0 ? "ts" : (item['container_extension'] ?? "mp4");
                                final url = tab == 1 ? XtreamApi.movieUrl(id, ext) : XtreamApi.streamUrl(id, ext);
                                Navigator.push(context, MaterialPageRoute(builder: (_) => PlayerScreen(url: url, title: name)));
                              },
                              child: Container(
                                decoration: BoxDecoration(color: const Color(0xFF1A1A28), borderRadius: BorderRadius.circular(12)),
                                child: Column(
                                  children: [
                                    Expanded(
                                      child: ClipRRect(
                                        borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                                        child: icon != "" ? Image.network(icon, fit: BoxFit.cover, width: double.infinity, errorBuilder: (_, __, ___) => const Icon(Icons.tv, color: Colors.white, size: 50)) : const Icon(Icons.tv, color: Colors.white, size: 50),
                                      ),
                                    ),
                                    Padding(padding: const EdgeInsets.all(8), child: Text(name, maxLines: 2, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 12))),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  Widget _tabButton(int index, String label) {
    final selected = tab == index;
    return InkWell(
      onTap: () => setState(() => tab = index),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        color: selected ? Colors.blue.withOpacity(0.25) : Colors.transparent,
        child: Text(label, style: TextStyle(color: selected ? Colors.white : Colors.grey, fontWeight: FontWeight.bold)),
      ),
    );
  }
}
