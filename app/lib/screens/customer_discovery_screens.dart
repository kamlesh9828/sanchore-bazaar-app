import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../services/cart_service.dart';
import '../services/favorites_service.dart';

/// Native customer discovery: global product search, category filters and wishlist.
class CustomerProductSearchScreen extends StatefulWidget {
  final VoidCallback onLogin;
  final void Function(String shopId, String shopName) onOpenShop;

  const CustomerProductSearchScreen({
    super.key,
    required this.onLogin,
    required this.onOpenShop,
  });

  @override
  State<CustomerProductSearchScreen> createState() =>
      _CustomerProductSearchScreenState();
}

class _CustomerProductSearchScreenState
    extends State<CustomerProductSearchScreen> {
  final _search = TextEditingController();
  String _category = 'सभी';
  String _filterMode = 'all';
  String _sortMode = 'default';
  final Map<String, String> _shopNames = {};

  @override
  void initState() {
    super.initState();
    _loadShopNames();
  }

  Future<void> _loadShopNames() async {
    try {
      final snap = await FirebaseFirestore.instance
          .collection('shops')
          .where('approved', isEqualTo: true)
          .where('active', isEqualTo: true)
          .get();
      if (!mounted) return;
      setState(() {
        for (final shop in snap.docs) {
          _shopNames[shop.id] = (shop.data()['name'] ?? 'दुकान').toString();
        }
      });
    } catch (_) {
      // Product browsing remains available if shop names cannot be loaded.
    }
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _toggleFavorite(String productId, bool isFavorite) async {
    if (FirebaseAuth.instance.currentUser == null) {
      widget.onLogin();
      return;
    }
    try {
      if (isFavorite) {
        await FavoritesService().removeFavoriteProduct(productId);
      } else {
        await FavoritesService().addFavoriteProduct(productId);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Wishlist अपडेट नहीं हुई: $e')),
        );
      }
    }
  }

  Future<void> _addToCart(QueryDocumentSnapshot<Map<String, dynamic>> doc) async {
    if (FirebaseAuth.instance.currentUser == null) {
      widget.onLogin();
      return;
    }
    final p = doc.data();
    try {
      await CartService().addItem(
        productId: doc.id,
        shopId: (p['shopId'] ?? '').toString(),
        name: (p['name'] ?? 'सामान').toString(),
        price: (p['price'] as num?)?.toDouble() ?? 0,
        quantity: 1,
        unit: (p['unit'] ?? 'नग').toString(),
        imageUrl: p['imageUrl']?.toString(),
        productEmoji: p['productEmoji']?.toString(),
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('सामान कार्ट में जोड़ दिया गया।')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: const Text('सामान खोजें'),
          actions: [
            IconButton(
              tooltip: 'मेरी Wishlist',
              icon: const Icon(Icons.favorite_border),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => CustomerWishlistScreen(
                    onLogin: widget.onLogin,
                    onOpenShop: widget.onOpenShop,
                  ),
                ),
              ),
            ),
          ],
        ),
        body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: FirebaseFirestore.instance
              .collection('products')
              .where('active', isEqualTo: true)
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return const Center(child: Text('सामान लोड नहीं हो सका।'));
            }
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            final all = snapshot.data!.docs.where((d) {
              final p = d.data();
              final shopId = (p['shopId'] ?? '').toString();
              return shopId.isNotEmpty && p['active'] == true;
            }).toList();
            final categories = <String>{
              'सभी',
              ...all.map((d) => (d.data()['category'] ?? '').toString().trim())
                  .where((c) => c.isNotEmpty),
            }.toList();
            final query = _search.text.trim().toLowerCase();
            final products = all.where((d) {
              final p = d.data();
              final name = (p['name'] ?? '').toString().toLowerCase();
              final category = (p['category'] ?? '').toString();
              final shop = (p['shopName'] ?? p['storeName'] ?? _shopNames[(p['shopId'] ?? '').toString()] ?? '').toString().toLowerCase();
              final matchesQuery = query.isEmpty ||
                  name.contains(query) ||
                  category.toLowerCase().contains(query) ||
                  shop.contains(query);
              final matchesCategory =
                  _category == 'सभी' || category == _category;
              final price = (p['price'] as num?)?.toDouble() ?? 0;
              final rating = (p['rating'] as num?)?.toDouble() ?? 0;
              final minutes = int.tryParse((p['time'] ?? '20').toString()) ?? 20;
              final matchesFilter = switch (_filterMode) {
                'express' => minutes <= 15,
                'bestseller' => p['isBestseller'] == true,
                'budget' => price <= 50,
                'rating' => rating >= 4.6,
                _ => true,
              };
              return matchesQuery && matchesCategory && matchesFilter;
            }).toList()
              ..sort((a, b) {
                final ap = (a.data()['price'] as num?)?.toDouble() ?? 0;
                final bp = (b.data()['price'] as num?)?.toDouble() ?? 0;
                final ar = (a.data()['rating'] as num?)?.toDouble() ?? 0;
                final br = (b.data()['rating'] as num?)?.toDouble() ?? 0;
                switch (_sortMode) {
                  case 'price-low': return ap.compareTo(bp);
                  case 'price-high': return bp.compareTo(ap);
                  case 'rating': return br.compareTo(ar);
                  default: return (a.data()['name'] ?? '').toString().compareTo((b.data()['name'] ?? '').toString());
                }
              });

            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
                  child: TextField(
                    controller: _search,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      hintText: 'प्रोडक्ट या दुकान खोजें…',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _search.text.isEmpty
                          ? null
                          : IconButton(
                              onPressed: () {
                                _search.clear();
                                setState(() {});
                              },
                              icon: const Icon(Icons.close),
                            ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),
                SizedBox(
                  height: 48,
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    scrollDirection: Axis.horizontal,
                    itemCount: categories.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 7),
                    itemBuilder: (context, i) {
                      final value = categories[i];
                      return ChoiceChip(
                        label: Text(value),
                        selected: _category == value,
                        onSelected: (_) => setState(() => _category = value),
                      );
                    },
                  ),
                ),
                SizedBox(
                  height: 48,
                  child: ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    scrollDirection: Axis.horizontal,
                    children: [
                      for (final item in const [
                        ('all', 'सभी सामान'),
                        ('express', '15 मिनट'),
                        ('bestseller', 'बेस्टसेलर'),
                        ('budget', '₹50 तक'),
                        ('rating', 'रेटिंग 4.6+'),
                      ])
                        Padding(
                          padding: const EdgeInsets.only(right: 7),
                          child: ChoiceChip(
                            label: Text(item.$2),
                            selected: _filterMode == item.$1,
                            onSelected: (_) => setState(() => _filterMode = item.$1),
                          ),
                        ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 0, 14, 6),
                  child: Row(
                    children: [
                      Expanded(child: Text('${products.length} सामान उपलब्ध')),
                      DropdownButton<String>(
                        value: _sortMode,
                        underline: const SizedBox.shrink(),
                        items: const [
                          DropdownMenuItem(value: 'default', child: Text('नाम')),
                          DropdownMenuItem(value: 'price-low', child: Text('कम कीमत')),
                          DropdownMenuItem(value: 'price-high', child: Text('ज्यादा कीमत')),
                          DropdownMenuItem(value: 'rating', child: Text('रेटिंग')),
                        ],
                        onChanged: (v) => setState(() => _sortMode = v ?? 'default'),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: products.isEmpty
                      ? const Center(child: Text('कोई सामान नहीं मिला।'))
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(10, 6, 10, 18),
                          itemCount: products.length,
                          itemBuilder: (context, i) {
                            final doc = products[i];
                            final p = doc.data();
                            final shopId = (p['shopId'] ?? '').toString();
                            final shopName =
                                (p['shopName'] ?? p['storeName'] ?? _shopNames[shopId] ?? 'दुकान')
                                    .toString();
                            final stock =
                                (p['stock'] as num?)?.toInt() ?? 0;
                            return Card(
                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: const Color(0xFFE8F4EE),
                                  child: Text(
                                    (p['productEmoji'] ?? '🛍️').toString(),
                                    style: const TextStyle(fontSize: 22),
                                  ),
                                ),
                                title: Text(
                                  (p['name'] ?? 'सामान').toString(),
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w800),
                                ),
                                subtitle: Text(
                                  '₹${p['price'] ?? 0} / ${p['unit'] ?? 'नग'}'
                                  ' • ${p['category'] ?? 'अन्य'}'
                                  ' • $shopName'
                                  ' • ${stock > 0 ? 'स्टॉक उपलब्ध' : 'स्टॉक समाप्त'}',
                                ),
                                isThreeLine: true,
                                onTap: () => widget.onOpenShop(shopId, shopName),
                                trailing: Wrap(
                                  spacing: 0,
                                  children: [
                                    StreamBuilder<
                                        QuerySnapshot<Map<String, dynamic>>>(
                                      stream: FirebaseAuth.instance.currentUser ==
                                              null
                                          ? null
                                          : FirebaseFirestore.instance
                                              .collection('users')
                                              .doc(FirebaseAuth
                                                  .instance.currentUser!.uid)
                                              .collection('favorites')
                                              .where('itemId',
                                                  isEqualTo: doc.id)
                                              .snapshots(),
                                      builder: (context, favSnap) {
                                        final favorite =
                                            favSnap.data?.docs.isNotEmpty ??
                                                false;
                                        return IconButton(
                                          tooltip: 'Wishlist',
                                          onPressed: () => _toggleFavorite(
                                              doc.id, favorite),
                                          icon: Icon(
                                            favorite
                                                ? Icons.favorite
                                                : Icons.favorite_border,
                                            color: favorite
                                                ? Colors.red
                                                : null,
                                          ),
                                        );
                                      },
                                    ),
                                    IconButton(
                                      tooltip: 'कार्ट में जोड़ें',
                                      onPressed: stock > 0
                                          ? () => _addToCart(doc)
                                          : null,
                                      icon: const Icon(
                                          Icons.add_shopping_cart),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            );
          },
        ),
      );
}

class CustomerWishlistScreen extends StatelessWidget {
  final VoidCallback onLogin;
  final void Function(String shopId, String shopName) onOpenShop;

  const CustomerWishlistScreen({
    super.key,
    required this.onLogin,
    required this.onOpenShop,
  });

  @override
  Widget build(BuildContext context) {
    if (FirebaseAuth.instance.currentUser == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('मेरी Wishlist')),
        body: Center(
          child: FilledButton.icon(
            onPressed: onLogin,
            icon: const Icon(Icons.login),
            label: const Text('Wishlist देखने के लिए लॉगिन करें'),
          ),
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(title: const Text('मेरी Wishlist')),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FavoritesService().watchFavorites(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Wishlist लोड नहीं हो सकी।'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final favorites = snapshot.data!.docs
              .where((d) => d.data()['type'] == 'product')
              .toList();
          if (favorites.isEmpty) {
            return const Center(child: Text('आपकी Wishlist खाली है।'));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(10),
            itemCount: favorites.length,
            itemBuilder: (context, i) {
              final favorite = favorites[i];
              final productId =
                  (favorite.data()['itemId'] ?? '').toString();
              return FutureBuilder<
                  DocumentSnapshot<Map<String, dynamic>>>(
                future: FirebaseFirestore.instance
                    .collection('products')
                    .doc(productId)
                    .get(),
                builder: (context, productSnap) {
                  if (!productSnap.hasData) {
                    return const Card(
                      child: LinearProgressIndicator(),
                    );
                  }
                  final product = productSnap.data!;
                  if (!product.exists ||
                      product.data()?['active'] != true) {
                    return Card(
                      child: ListTile(
                        title: const Text('यह सामान अब उपलब्ध नहीं है।'),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () => FavoritesService()
                              .removeFavoriteProduct(productId),
                        ),
                      ),
                    );
                  }
                  final p = product.data()!;
                  final shopId = (p['shopId'] ?? '').toString();
                  final shopName =
                      (p['shopName'] ?? p['storeName'] ?? 'दुकान')
                          .toString();
                  return Card(
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: const Color(0xFFE8F4EE),
                        child: Text((p['productEmoji'] ?? '🛍️').toString()),
                      ),
                      title: Text((p['name'] ?? 'सामान').toString()),
                      subtitle: Text(
                          '₹${p['price'] ?? 0} / ${p['unit'] ?? 'नग'}'),
                      onTap: () => onOpenShop(shopId, shopName),
                      trailing: Wrap(
                        spacing: 0,
                        children: [
                          IconButton(
                            tooltip: 'हटाएँ',
                            icon: const Icon(Icons.favorite,
                                color: Colors.red),
                            onPressed: () => FavoritesService()
                                .removeFavoriteProduct(productId),
                          ),
                          IconButton(
                            tooltip: 'कार्ट में जोड़ें',
                            icon: const Icon(Icons.add_shopping_cart),
                            onPressed: () async {
                              try {
                                await CartService().addItem(
                                  productId: productId,
                                  shopId: shopId,
                                  name: (p['name'] ?? 'सामान').toString(),
                                  price: (p['price'] as num?)?.toDouble() ?? 0,
                                  quantity: 1,
                                  unit: (p['unit'] ?? 'नग').toString(),
                                  imageUrl: p['imageUrl']?.toString(),
                                  productEmoji:
                                      p['productEmoji']?.toString(),
                                );
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                        content: Text('कार्ट में जोड़ दिया।')),
                                  );
                                }
                              } catch (e) {
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text('$e')),
                                  );
                                }
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
