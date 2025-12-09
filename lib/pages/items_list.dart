import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/items.dart';
import 'item_details.dart';

class ItemsListPage extends StatefulWidget {
  const ItemsListPage({super.key});

  @override
  State<ItemsListPage> createState() => _ItemsListPageState();
}

class _ItemsListPageState extends State<ItemsListPage> {
  late Future<List<Item>> _itemsFuture;
  List<Item> _allItems = [];
  List<Item>? _filteredItems;
  bool _isFiltering = false;

  @override
  void initState() {
    super.initState();
    _itemsFuture = _loadItems();
  }

  Future<List<Item>> _loadItems() async {
    try {
      // Simulate delay
      await Future.delayed(const Duration(seconds: 1));

      final jsonStr = await rootBundle.loadString('assets/data/items.json');
      final List<dynamic> jsonData = json.decode(jsonStr);
      final items = jsonData.map((e) => Item.fromJson(e)).toList();
      _allItems = items;
      return items;
    } catch (e) {
      // print to debug
      debugPrint('Error loading items: $e');
      // rethrow or return empty list
      throw Exception('Failed to load items: $e');
    }
  }

  Future<void> _reload() async {
    setState(() {
      _itemsFuture = _loadItems();
      _isFiltering = false;
      _filteredItems = null;
    });
    await _itemsFuture;
  }

  void _filterItems(String query) {
    final q = query.toLowerCase();
    final filtered = _allItems.where((item) {
      return item.title.toLowerCase().contains(q) ||
          item.description.toLowerCase().contains(q);
    }).toList();

    setState(() {
      _filteredItems = filtered;
      _isFiltering = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Items List'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _reload,
          ),
        ],
      ),
      body: FutureBuilder<List<Item>>(
        future: _itemsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            // show a circular progress indicator while loading
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            // show error message + retry button
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Error: ${snapshot.error}'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _reload,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          } else if (snapshot.hasData) {
            final items = snapshot.data!;
            final displayItems = _isFiltering && _filteredItems != null
                ? _filteredItems!
                : items;

            return Column(
              children: [
                // Search box
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: TextField(
                    decoration: const InputDecoration(
                      labelText: 'Search items',
                      prefixIcon: Icon(Icons.search),
                      border: OutlineInputBorder(),
                    ),
                    onChanged: _filterItems,
                  ),
                ),

                // The list inside RefreshIndicator
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: _reload,
                    child: ListView.builder(
                      physics: const AlwaysScrollableScrollPhysics(),
                      itemCount: displayItems.length,
                      itemBuilder: (context, index) {
                        final item = displayItems[index];
                        return ListTile(
                          leading: Hero(
                            tag: 'item-hero-${item.id}',
                            child: item.image.isNotEmpty
                                ? Image.asset(item.image, width: 50, height: 50, fit: BoxFit.cover)
                                : const Icon(Icons.image),
                          ),
                          title: Text(item.title),
                          subtitle: Text(item.description),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => ItemDetailsPage(item: item),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                ),
              ],
            );
          } else {
            // no data case
            return const Center(child: Text('No items found.'));
          }
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _reload,
        child: const Icon(Icons.refresh),
      ),
    );
  }
}
