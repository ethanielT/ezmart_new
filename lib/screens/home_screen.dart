import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/category.dart';
import '../models/product.dart';
import '../widgets/product_card.dart';
import '../screens/cart_screen.dart';
import '../providers/cart_provider.dart';
import 'product_detail_screen.dart';
import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String searchQuery = "";
  String selectedCategory = "";
  bool isLoading = true;

  List<Product> _products = [];
  List<Product> _filtered = [];

  final List<Category> categories = [
    Category(name: 'Fruits', image: 'assets/categories/fruits.png'),
    Category(name: 'Vegetables', image: 'assets/categories/vegetables.png'),
    Category(name: 'Beverages', image: 'assets/categories/beverages.png'),
    Category(name: 'Snacks', image: 'assets/categories/snacks.png'),
    Category(name: 'Perishables', image: 'assets/categories/perishables.png'),
    Category(name: 'Frozen', image: 'assets/categories/frozen.png'),
  ];

  @override
  void initState() {
    super.initState();
    loadProducts();
  }

  Future<void> loadProducts() async {
    setState(() => isLoading = true);
    try {
      final String response = await rootBundle.loadString('assets/data/products.json');
      final List<dynamic> data = json.decode(response);
      final products = data.map((item) => Product.fromJson(item)).toList();

      setState(() {
        _products = products;
        _filtered = products;
        isLoading = false;
      });
    } catch (e) {
      debugPrint("Error loading products.json: $e");
      setState(() => isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text("Failed to load products.")));
      }
    }
  }

  void search(String query) {
    setState(() {
      searchQuery = query.toLowerCase();
      _filtered = _products
          .where((p) => p.name.toLowerCase().contains(searchQuery))
          .toList();
    });
  }

  void filterByCategory(String category) {
    setState(() {
      if (selectedCategory == category) {
        // Deselect if tapped again
        selectedCategory = "";
        _filtered = _products; // Show all products again
      } else {
        // Select and filter
        selectedCategory = category;
        _filtered = _products.where((p) => p.category == category).toList();
      }
    });
  }



  @override
  Widget build(BuildContext context) {
    final cartProvider = context.watch<CartProvider>(); // <-- use watch
    final cartItems = cartProvider.items;
    final totalCost = cartProvider.totalCost;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 2,
        centerTitle: true,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              'assets/images/logo.png', // make sure this matches your assets path
              height: 32,
            ),
            const SizedBox(width: 8),
            const Text(
              "EZ Mart",
              style: TextStyle(
                color: Colors.green,
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
          ],
        ),
        iconTheme: const IconThemeData(color: Colors.green),
      ),

      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.all(8),
            child: TextField(
              onChanged: search,
              decoration: InputDecoration(
                hintText: 'Search products...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: const BorderSide(
                    color: Color(0xFFE9E9E9), // grey border
                    width: 1,
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: const BorderSide(
                    color: Color(0xFFE9E9E9),
                    width: 1,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: const BorderSide(
                    color: Colors.green, // optional: green when focused
                    width: 1.5,
                  ),
                ),
              ),
            ),
          ),

          // Cart summary window
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 5,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    flex: 4,
                    child: GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const CartScreen()),
                        );
                      },
                      child: Stack(
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: const [
                                  Icon(Icons.shopping_cart, color: Colors.green),
                                  SizedBox(width: 6),
                                  Text(
                                    "Your Cart",
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              const Text("Total", style: TextStyle(color: Colors.grey)),
                              Text(
                                "RM ${totalCost.toStringAsFixed(2)}",
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green,
                                ),
                              ),
                            ],
                          ),

                          // Decorative open link icon (no separate tap)
                          const Positioned(
                            bottom: 0,
                            right: 0,
                            child: Icon(
                              Icons.open_in_new,
                              size: 18,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Faint vertical divider
                  Container(
                    width: 1,
                    height: 60,
                    color: Colors.grey.shade300,
                    margin: const EdgeInsets.symmetric(horizontal: 8),
                  ),

                  Expanded(
                    flex: 6,
                    child: SizedBox(
                      height: 80,
                      child: cartItems.isEmpty
                          ? const Center(
                        child: Text(
                          "No items yet",
                          style: TextStyle(color: Colors.grey),
                        ),
                      )
                          : PageView.builder(
                        controller: PageController(viewportFraction: 0.8),
                        itemCount: cartItems.length,
                        itemBuilder: (context, index) {
                          final item = cartItems[index];
                          return GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => ProductDetailScreen(product: item.product),
                                ),
                              );
                            },
                            child: Container(
                              margin: const EdgeInsets.symmetric(horizontal: 6),
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                color: Colors.grey[100],
                              ),
                              child: Row(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: Image.asset(
                                      item.product.image,
                                      width: 40,
                                      height: 40,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          item.product.name,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 12,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        Text(
                                          "RM ${item.product.price.toStringAsFixed(2)} × ${item.quantity}",
                                          style: const TextStyle(
                                            color: Colors.green,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),


          // 🏷 Categories
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: const Text(
              "Categories",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),

          SizedBox(
            height: 100,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: categories.length,
              itemBuilder: (context, index) {
                final cat = categories[index];
                final isSelected = cat.name == selectedCategory;
                return GestureDetector(
                    onTap: () {
                      if (selectedCategory == cat.name) {
                        // Deselect if tapping the same category
                        setState(() {
                          selectedCategory = "";
                          _filtered = _products; // show all again
                        });
                      } else {
                        filterByCategory(cat.name);
                      }
                    },
                  child: Container(
                    width: 80,
                    margin: const EdgeInsets.symmetric(horizontal: 8),
                    child: Column(
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          width: 60,
                          height: 60,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isSelected ? Colors.green : Colors.grey,
                              width: 2,
                            ),
                            image: DecorationImage(
                              image: AssetImage(cat.image),
                              fit: BoxFit.cover,
                            ),
                            boxShadow: isSelected
                                ? [
                              BoxShadow(
                                color: Colors.green.withOpacity(0.4),
                                blurRadius: 6,
                                spreadRadius: 1,
                              )
                            ]
                                : [],
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          cat.name,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: isSelected ? Colors.green : Colors.black,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          // 🧺 Product grid
          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator())
                : _filtered.isEmpty
                ? const Center(
              child: Text(
                "No products found.",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey,
                ),
              ),
            )
                : GridView.builder(
              itemCount: _filtered.length,
              gridDelegate:
              const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.75,
              ),
              itemBuilder: (context, index) =>
                  ProductCard(product: _filtered[index]),
            ),
          ),
        ],
      ),
    );
  }
}
