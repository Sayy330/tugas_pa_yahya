import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../services/football_api.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _api = FootballApi(
    '4f6cbe8466f244ac977ad8ba2137c8f8',
  ); // GANTI DENGAN API KEY MU
  final List<Player> _players = [];

  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetchPlayers();
  }

  Future<void> _fetchPlayers() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final data = await _api.fetchPlayers(teamId: 65); // Manchester City
      setState(() => _players.addAll(data));
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _logout() async {
    await FirebaseAuth.instance.signOut();
    if (!mounted) return;
    Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Soccer Players",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            tooltip: "Logout",
            onPressed: _logout,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),

      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(child: Text("Error: $_error"))
          : RefreshIndicator(
              onRefresh: _fetchPlayers,
              child: ListView.separated(
                itemCount: _players.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (_, index) {
                  final p = _players[index];
                  return _buildPlayerTile(p);
                },
              ),
            ),
    );
  }

  Widget _buildPlayerTile(Player p) {
    return ListTile(
      leading: CircleAvatar(
        radius: 26,
        child: const Icon(Icons.person, size: 30),
      ),
      title: Text(p.name, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text("${p.position ?? '-'} • ${p.nationality}"),
    );
  }
}
