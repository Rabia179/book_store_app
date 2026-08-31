import 'package:flutter/material.dart';

import '../../models/book_model.dart';
import '../../services/shopping_service.dart';
import 'checkout_screen.dart';

const Color primaryOrange = Color(0xFFE76F20);
const Color lightOrange = Color(0xFFFFE9DC);
const Color pageBackground = Color(0xFFF8F7FC);

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final ShoppingService shoppingService = ShoppingService();

  List<Map<String, dynamic>> cartItems = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadCart();
  }

  Future<void> loadCart() async {
    try {
      setState(() {
        loading = true;
      });

      final items = await shoppingService.getCartItems();

      if (!mounted) return;

      setState(() {
        cartItems = items;
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        loading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to load cart'),
        ),
      );
    }
  }

  BookModel? getBook(Map<String, dynamic> item) {
    final data = item['books'];

    if (data == null) {
      return null;
    }

    return BookModel.fromMap(
      Map<String, dynamic>.from(data),
    );
  }

  double get total {
    double value = 0;

    for (final item in cartItems) {
      final book = getBook(item);

      if (book == null) {
        continue;
      }

      final quantity =
          (item['quantity'] as num?)?.toInt() ?? 1;

      value += book.price * quantity;
    }

    return value;
  }

  Future<void> increaseQuantity(
      Map<String, dynamic> item,
      ) async {
    final book = getBook(item);

    if (book == null) return;

    final currentQuantity =
        (item['quantity'] as num?)?.toInt() ?? 1;

    try {
      await shoppingService.updateCartQuantity(
        book.id,
        currentQuantity + 1,
      );

      await loadCart();
    } catch (e) {
      showMessage('Unable to update quantity');
    }
  }

  Future<void> decreaseQuantity(
      Map<String, dynamic> item,
      ) async {
    final book = getBook(item);

    if (book == null) return;

    final currentQuantity =
        (item['quantity'] as num?)?.toInt() ?? 1;

    try {
      if (currentQuantity <= 1) {
        await shoppingService.removeFromCart(book.id);
      } else {
        await shoppingService.updateCartQuantity(
          book.id,
          currentQuantity - 1,
        );
      }

      await loadCart();
    } catch (e) {
      showMessage('Unable to update quantity');
    }
  }

  Future<void> removeItem(
      Map<String, dynamic> item,
      ) async {
    final book = getBook(item);

    if (book == null) return;

    try {
      await shoppingService.removeFromCart(book.id);
      await loadCart();
    } catch (e) {
      showMessage('Unable to remove book');
    }
  }

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void openCheckout() {
    if (cartItems.isEmpty) {
      showMessage('Your cart is empty');
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CheckoutScreen(
          cartItems: cartItems,
        ),
      ),
    ).then((_) {
      if (mounted) {
        loadCart();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pageBackground,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'My Cart',
          style: TextStyle(
            color: Color(0xFF20202A),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: loading
          ? const Center(
        child: CircularProgressIndicator(
          color: primaryOrange,
        ),
      )
          : cartItems.isEmpty
          ? _buildEmptyCart()
          : _buildCart(),
    );
  }

  Widget _buildEmptyCart() {
    return RefreshIndicator(
      color: primaryOrange,
      onRefresh: loadCart,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: const [
          SizedBox(height: 150),
          Icon(
            Icons.shopping_bag_outlined,
            size: 75,
            color: primaryOrange,
          ),
          SizedBox(height: 18),
          Center(
            child: Text(
              'Your cart is empty',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          SizedBox(height: 8),
          Center(
            child: Text(
              'Add books to your cart to continue.',
              style: TextStyle(
                color: Colors.grey,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCart() {
    return Column(
      children: [
        Expanded(
          child: RefreshIndicator(
            color: primaryOrange,
            onRefresh: loadCart,
            child: ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: cartItems.length,
              itemBuilder: (context, index) {
                final item = cartItems[index];
                final book = getBook(item);

                if (book == null) {
                  return const SizedBox.shrink();
                }

                final quantity =
                    (item['quantity'] as num?)?.toInt() ?? 1;

                return _buildCartItem(
                  item,
                  book,
                  quantity,
                );
              },
            ),
          ),
        ),
        _buildBottomTotal(),
      ],
    );
  }

  Widget _buildCartItem(
      Map<String, dynamic> item,
      BookModel book,
      int quantity,
      ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          _buildBookImage(book),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  book.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  book.author,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  '\$${book.price.toStringAsFixed(2)}',
                  style: const TextStyle(
                    color: primaryOrange,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 5),
          Column(
            children: [
              IconButton(
                onPressed: () => removeItem(item),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(
                  minWidth: 35,
                  minHeight: 35,
                ),
                icon: const Icon(
                  Icons.delete_outline,
                  color: Colors.grey,
                  size: 21,
                ),
              ),
              Container(
                height: 38,
                decoration: BoxDecoration(
                  color: lightOrange,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      onPressed: () => decreaseQuantity(item),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(
                        minWidth: 32,
                        minHeight: 38,
                      ),
                      icon: const Icon(
                        Icons.remove,
                        size: 16,
                        color: primaryOrange,
                      ),
                    ),
                    Text(
                      '$quantity',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      onPressed: () => increaseQuantity(item),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(
                        minWidth: 32,
                        minHeight: 38,
                      ),
                      icon: const Icon(
                        Icons.add,
                        size: 16,
                        color: primaryOrange,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBookImage(BookModel book) {
    return Container(
      height: 92,
      width: 70,
      decoration: BoxDecoration(
        color: lightOrange,
        borderRadius: BorderRadius.circular(13),
      ),
      child: book.imageUrl.isEmpty
          ? const Icon(
        Icons.menu_book_rounded,
        color: primaryOrange,
        size: 38,
      )
          : ClipRRect(
        borderRadius: BorderRadius.circular(13),
        child: Image.network(
          book.imageUrl,
          fit: BoxFit.cover,
          errorBuilder: (
              context,
              error,
              stackTrace,
              ) {
            return const Icon(
              Icons.menu_book_rounded,
              color: primaryOrange,
              size: 38,
            );
          },
        ),
      ),
    );
  }

  Widget _buildBottomTotal() {
    return Container(
      padding: const EdgeInsets.fromLTRB(
        20,
        18,
        20,
        18,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(25),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          children: [
            Row(
              mainAxisAlignment:
              MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Total',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '\$${total.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                    color: primaryOrange,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: openCheckout,
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryOrange,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                child: const Text(
                  'Proceed to Checkout',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}