import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'item_form_screen.dart';
import 'history_screen.dart';
import 'login_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  List<dynamic> _items = [];
  bool _loading = true;
  String? _error;

  // 🔍 Search + Sorting
  TextEditingController _searchController = TextEditingController();
  String _searchQuery = "";
  String _sortBy = "name";

  @override
  void initState() {
    super.initState();
    _fetchItems();
  }

  Future<void> _fetchItems() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final items = await ApiService.getItems();
      setState(() {
        _items = items;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  Future<void> _logout(BuildContext context) async {
    await ApiService.logout();
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  Widget _buildItemsPage() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(child: Text("Error: $_error"));
    }

    if (_items.isEmpty) {
      return const Center(child: Text("No items found"));
    }

    final colors = [
      [Colors.blue.shade400, Colors.blue.shade700],
      [Colors.pink.shade400, Colors.pink.shade700],
      [Colors.purple.shade400, Colors.deepPurple.shade700],
      [Colors.red.shade400, Colors.red.shade700],
      [Colors.teal.shade400, Colors.teal.shade700],
      [Colors.orange.shade400, Colors.deepOrange.shade700],
      [Colors.green.shade400, Colors.green.shade700],
    ];

    // 🔍 Apply search
    final filteredItems = _items.where((item) {
      final name = (item['name'] ?? "").toLowerCase();
      final category = (item['category'] ?? "").toLowerCase();
      return name.contains(_searchQuery) || category.contains(_searchQuery);
    }).toList();

    // ↕️ Apply sorting
    filteredItems.sort((a, b) {
      if (_sortBy == "price") {
        return (a['price'] as int).compareTo(b['price'] as int);
      } else if (_sortBy == "quantity") {
        return (a['quantity'] as int).compareTo(b['quantity'] as int);
      }
      return (a['name'] ?? "").compareTo(b['name'] ?? "");
    });

    return SafeArea(
      child: Column(
        children: [
          // Dashboard header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF6DD5FA), Color(0xFF2980B9)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: const Text(
              "📊 Dashboard",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),

          // 🔍 Search bar + Sorting dropdown
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    onChanged: (value) {
                      setState(() => _searchQuery = value.toLowerCase());
                    },
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.search),
                      hintText: "Search items...",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                DropdownButton<String>(
                  value: _sortBy,
                  items: const [
                    DropdownMenuItem(
                        value: "name", child: Text("Sort by Name")),
                    DropdownMenuItem(
                        value: "price", child: Text("Sort by Price")),
                    DropdownMenuItem(
                        value: "quantity", child: Text("Sort by Quantity")),
                  ],
                  onChanged: (value) {
                    setState(() => _sortBy = value!);
                  },
                ),
              ],
            ),
          ),

          // Grid of items with Pull-to-Refresh
          Expanded(
            child: RefreshIndicator(
              onRefresh: _fetchItems,
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: GridView.builder(
                  gridDelegate:
                      const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 200,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    childAspectRatio: 0.85,
                  ),
                  itemCount: filteredItems.length,
                  itemBuilder: (context, index) {
                    final item = filteredItems[index];
                    final gradientColors =
                        colors[index % colors.length];

                    return InkWell(
                      onTap: () {
                        // 📋 Show details popup
                        showDialog(
                          context: context,
                          builder: (_) => AlertDialog(
                            title: Text(item['name']),
                            content: Text(
                              "Category: ${item['category']}\n"
                              "Quantity: ${item['quantity']}\n"
                              "Price: ₹${item['price']}",
                            ),
                            actions: [
                              TextButton(
                                child: const Text("Close"),
                                onPressed: () =>
                                    Navigator.pop(context),
                              ),
                            ],
                          ),
                        );
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOut,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          gradient: LinearGradient(
                            colors: gradientColors,
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          boxShadow: const [
                            BoxShadow(
                              color: Colors.black26,
                              blurRadius: 6,
                              offset: Offset(2, 2),
                            ),
                          ],
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(10),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item['name'] ?? 'Unnamed',
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 6),
                              _buildDetailRow(
                                  "Category", item['category']),
                              _buildDetailRow("Quantity",
                                  item['quantity'].toString()),
                              _buildDetailRow("Price", "₹${item['price']}"),
                              const Spacer(),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.edit,
                                        size: 18, color: Colors.white),
                                    onPressed: () async {
                                      await Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) =>
                                              ItemFormScreen(item: item),
                                        ),
                                      );
                                      _fetchItems();
                                    },
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete,
                                        size: 18, color: Colors.white),
                                    onPressed: () async {
                                      await ApiService.deleteItem(
                                          item['_id']);
                                      _fetchItems();
                                    },
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 3),
      child: Text(
        "$label: $value",
        style: const TextStyle(
          fontSize: 11,
          color: Colors.white70,
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      Scaffold(
        body: _buildItemsPage(),
        floatingActionButton: FloatingActionButton(
          backgroundColor: Colors.green,
          onPressed: () async {
            await Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ItemFormScreen()),
            );
            _fetchItems();
          },
          child: const Icon(Icons.add, color: Colors.white),
        ),
      ),
      const HistoryScreen(),
      Center(
        child: ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.redAccent,
            padding:
                const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12)),
          ),
          onPressed: () => _logout(context),
          icon: const Icon(Icons.logout, color: Colors.white),
          label: const Text("Logout",
              style: TextStyle(color: Colors.white, fontSize: 16)),
        ),
      ),
    ];

    return Scaffold(
      body: pages[_currentIndex],
      backgroundColor: Colors.grey[100],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() => _currentIndex = index);
        },
        selectedItemColor: Colors.green,
        unselectedItemColor: Colors.black,
        backgroundColor: Colors.white,
        elevation: 10,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.inventory),
            label: "Items",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.history),
            label: "History",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.logout),
            label: "Logout",
          ),
        ],
      ),
    );
  }
}
