import 'package:flutter/material.dart';

import '../../models/book_model.dart';
import '../../services/book_service.dart';
import '../../services/shopping_service.dart';

const Color primaryOrange = Color(0xFFE76F20);
const Color lightOrange = Color(0xFFFFE9DC);
const Color pageBackground = Color(0xFFF8F7FC);

class WishlistScreen extends StatefulWidget {
  const WishlistScreen({super.key});

  @override
  State<WishlistScreen> createState() =>
      _WishlistScreenState();
}

class _WishlistScreenState extends State<WishlistScreen> {
  final ShoppingService shoppingService =
  ShoppingService();

  final BookService bookService = BookService();

  List<BookModel> wishlistBooks = [];

  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadWishlist();
  }

  Future<void> loadWishlist() async {
    setState(() {
      loading = true;
    });

    try {
      final ids =
      await shoppingService.getWishlistBookIds();

      final books = await bookService.getBooks();

      final result = books
          .where((book) => ids.contains(book.id))
          .toList();

      if (!mounted) return;

      setState(() {
        wishlistBooks = result;
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        loading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to load wishlist'),
        ),
      );
    }
  }

  Future<void> removeBook(BookModel book) async {
    try {
      await shoppingService.removeFromWishlist(
        book.id,
      );

      await loadWishlist();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to remove book'),
        ),
      );
    }
  }

  Future<void> addToCart(BookModel book) async {
    try {
      await shoppingService.addToCart(book.id);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${book.title} added to cart',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to add to cart'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pageBackground,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'My Wishlist',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Color(0xFF20202A),
          ),
        ),
      ),
      body: loading
          ? const Center(
        child: CircularProgressIndicator(
          color: primaryOrange,
        ),
      )
          : RefreshIndicator(
        color: primaryOrange,
        onRefresh: loadWishlist,
        child: wishlistBooks.isEmpty
            ? _buildEmptyWishlist()
            : _buildWishlist(),
      ),
    );
  }

  Widget _buildEmptyWishlist() {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: const [
        SizedBox(height: 150),
        Icon(
          Icons.favorite_border_rounded,
          size: 80,
          color: primaryOrange,
        ),
        SizedBox(height: 18),
        Center(
          child: Text(
            'Your wishlist is empty',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        SizedBox(height: 8),
        Center(
          child: Text(
            'Add your favorite books here.',
            style: TextStyle(
              color: Colors.grey,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildWishlist() {
    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(20),
      itemCount: wishlistBooks.length,
      itemBuilder: (context, index) {
        final book = wishlistBooks[index];

        return _buildWishlistItem(book);
      },
    );
  }

  Widget _buildWishlistItem(BookModel book) {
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

          const SizedBox(width: 13),

          Expanded(
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                Text(
                  book.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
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
                    fontWeight: FontWeight.bold,
                    color: primaryOrange,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 5),

          Column(
            children: [
              IconButton(
                onPressed: () => removeBook(book),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(
                  minWidth: 40,
                  minHeight: 40,
                ),
                icon: const Icon(
                  Icons.favorite,
                  color: primaryOrange,
                ),
              ),

              IconButton(
                onPressed: () => addToCart(book),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(
                  minWidth: 40,
                  minHeight: 40,
                ),
                icon: const Icon(
                  Icons.shopping_bag_outlined,
                  color: Color(0xFF20202A),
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
      height: 90,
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
}