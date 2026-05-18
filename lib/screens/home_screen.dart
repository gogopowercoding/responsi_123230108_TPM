import 'dart:convert';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/meal.dart';
import '../services/api_service.dart';
import 'login_screen.dart';
import 'detail_screen.dart';

class HomeScreen extends StatefulWidget {
  final String username;

  const HomeScreen({super.key, required this.username});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  String _selectedCategory = 'Beef';
  late Future<List<Meal>> _futureMeals;
  List<Meal> _favorites = [];

  final _categories = ['Beef', 'Chicken', 'Pork'];

  @override
  void initState() {
    super.initState();
    _loadMeals();
    _loadFavorites();
  }
  void _loadMeals() {
    setState(() {
      _futureMeals = ApiService.fetchMealsByCategory(_selectedCategory);
    });
  }

  Future<void> _loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final items = prefs.getStringList('favoriteMeals') ?? [];
    setState(() {
      _favorites = items
          .map((s) => Meal.fromJsonMap(json.decode(s) as Map<String, dynamic>))
          .toList();
    });
  }

  Future<void> _toggleFavorite(Meal meal) async {
    final prefs = await SharedPreferences.getInstance();
    final items = prefs.getStringList('favoriteMeals') ?? [];

    final exists = items.any((s) {
      final m = json.decode(s) as Map<String, dynamic>;
      return m['id'] == meal.id;
    });

    if (exists) {
      items.removeWhere((s) {
        final m = json.decode(s) as Map<String, dynamic>;
        return m['id'] == meal.id;
      });
    } else {
      items.add(json.encode(meal.toJson()));
    }

    await prefs.setStringList('favoriteMeals', items);
    await _loadFavorites();
  }

  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isLoggedIn', false);
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  Widget _buildFoodList() {
    return FutureBuilder<List<Meal>>(
      future: _futureMeals,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }

        final meals = snapshot.data ?? [];
        if (meals.isEmpty) {
          return const Center(child: Text('Tidak ada makanan.'));
        }

        return ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: meals.length,
          itemBuilder: (context, index) {
            final meal = meals[index];
            final isFav = _favorites.any((m) => m.id == meal.id);
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: ListTile(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          DetailScreen(id: meal.id, title: meal.name),
                    ),
                  );
                },
                contentPadding: const EdgeInsets.all(12),
                leading: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: CachedNetworkImage(
                    imageUrl: meal.thumb,
                    width: 80,
                    height: 80,
                    fit: BoxFit.cover,
                    placeholder: (c, u) => Container(color: Colors.grey[200]),
                    errorWidget: (c, u, e) => Container(
                      width: 80,
                      height: 80,
                      color: Colors.grey[200],
                    ),
                  ),
                ),
                title: Text(meal.name),
                subtitle: Text(meal.area.isNotEmpty ? meal.area : 'Unknown'),
                trailing: IconButton(
                  icon: Icon(
                    isFav ? Icons.favorite : Icons.favorite_border,
                    color: isFav ? Colors.red : null,
                  ),
                  onPressed: () => _toggleFavorite(meal),
                ),
              ),
            );
          },
        );
      },
    );
  }
  Widget _buildFavorites() {
    if (_favorites.isEmpty) {
      return const Center(child: Text('Belum ada favorit.'));
    }
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: _favorites.length,
      itemBuilder: (context, index) {
        final meal = _favorites[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: ListTile(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => DetailScreen(id: meal.id, title: meal.name),
                ),
              );
            },
            contentPadding: const EdgeInsets.all(12),
            leading: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: CachedNetworkImage(
                imageUrl: meal.thumb,
                width: 80,
                height: 80,
                fit: BoxFit.cover,
                placeholder: (c, u) => Container(color: Colors.grey[200]),
                errorWidget: (c, u, e) => Container(
                  width: 80,
                  height: 80,
                  color: Colors.grey[200],
                  child: const Icon(Icons.broken_image, color: Colors.grey),
                ),
              ),
            ),
            title: Text(meal.name),
            subtitle: Text(meal.area.isNotEmpty ? meal.area : 'Unknown'),
            trailing: IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: () => _toggleFavorite(meal),
            ),
          ),
        );
      },
    );
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Hai, ${widget.username}!'),
        actions: [
          IconButton(onPressed: _logout, icon: const Icon(Icons.logout)),
        ],
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          // Foods
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 12),
              SizedBox(
                height: 48,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  scrollDirection: Axis.horizontal,
                  itemCount: _categories.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final cat = _categories[index];
                    final selected = cat == _selectedCategory;
                    return ChoiceChip(
                      label: Text(cat),
                      selected: selected,
                      onSelected: (v) {
                        if (!v) return;
                        setState(() {
                          _selectedCategory = cat;
                          _loadMeals();
                        });
                      },
                    );
                  },
                ),
              ),
              const SizedBox(height: 8),
              Expanded(child: _buildFoodList()),
            ],
          ),

          // Favorites
          _buildFavorites(),

          // Profile
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Username: ${widget.username}',
                  style: const TextStyle(fontSize: 18),
                ),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: _logout,
                  icon: const Icon(Icons.logout),
                  label: const Text('Logout'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF6C63FF),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (i) => setState(() => _selectedIndex = i),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.restaurant_menu),
            label: 'Makanan',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.favorite), label: 'Favorit'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profil'),
        ],
      ),
    );
  }
}
