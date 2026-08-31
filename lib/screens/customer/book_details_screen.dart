import 'package:flutter/material.dart';

import '../../models/book_model.dart';
import '../../services/shopping_service.dart';

const Color primaryOrange = Color(0xFFE76F20);
const Color lightOrange = Color(0xFFFFE9DC);
const Color pageBackground = Color(0xFFF8F7FC);

class BookDetailsScreen extends StatefulWidget {
  final BookModel book;

  const BookDetailsScreen({
    super.key,
    required this.book,
  });

  @override
  State<BookDetailsScreen> createState() =>
      _BookDetailsScreenState();
}

class _BookDetailsScreenState
    extends State<BookDetailsScreen> {
  final ShoppingService shoppingService =
  ShoppingService();

  bool addingToCart = false;

  Future<void> addToCart() async {
    if (widget.book.stock <= 0) {
      showMessage('This book is out of stock');
      return;
    }

    setState(() {
      addingToCart = true;
    });

    try {
      await shoppingService.addToCart(
        widget.book.id,
      );

      if (!mounted) return;

      showMessage(
        '${widget.book.title} added to cart',
      );
    } catch (e) {
      if (!mounted) return;

      showMessage(
        'Unable to add book to cart',
      );
    } finally {
      if (mounted) {
        setState(() {
          addingToCart = false;
        });
      }
    }
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final book = widget.book;

    return Scaffold(
      backgroundColor: pageBackground,
      appBar: AppBar(
        backgroundColor: pageBackground,
        elevation: 0,
        leading: IconButton(
          onPressed: () {
            Navigator.pop(context);
          },
          icon: const Icon(
            Icons.arrow_back_rounded,
            color: Color(0xFF20202A),
          ),
        ),
        title: const Text(
          'Book Details',
          style: TextStyle(
            color: Color(0xFF20202A),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          20,
          10,
          20,
          30,
        ),
        child: Column(
          crossAxisAlignment:
          CrossAxisAlignment.start,
          children: [
            // BOOK IMAGE
            Container(
              width: double.infinity,
              height: 330,
              decoration: BoxDecoration(
                color: lightOrange,
                borderRadius:
                BorderRadius.circular(25),
              ),
              child: book.imageUrl.isNotEmpty
                  ? ClipRRect(
                borderRadius:
                BorderRadius.circular(25),
                child: Image.network(
                  book.imageUrl,
                  fit: BoxFit.cover,
                  errorBuilder:
                      (_, __, ___) {
                    return const Icon(
                      Icons.menu_book_rounded,
                      size: 90,
                      color: primaryOrange,
                    );
                  },
                ),
              )
                  : const Icon(
                Icons.menu_book_rounded,
                size: 90,
                color: primaryOrange,
              ),
            ),

            const SizedBox(height: 24),

            // CATEGORY
            if (book.category.isNotEmpty)
              Container(
                padding:
                const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: lightOrange,
                  borderRadius:
                  BorderRadius.circular(10),
                ),
                child: Text(
                  book.category,
                  style: const TextStyle(
                    color: primaryOrange,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ),

            const SizedBox(height: 12),

            // TITLE
            Text(
              book.title,
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: Color(0xFF20202A),
              ),
            ),

            const SizedBox(height: 7),

            // AUTHOR
            Text(
              'by ${book.author}',
              style: const TextStyle(
                fontSize: 15,
                color: Colors.grey,
              ),
            ),

            const SizedBox(height: 20),

            // PRICE + STOCK
            Row(
              children: [
                Expanded(
                  child: Text(
                    '\$${book.price.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                      color: primaryOrange,
                    ),
                  ),
                ),
                Container(
                  padding:
                  const EdgeInsets.symmetric(
                    horizontal: 13,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: book.stock > 0
                        ? Colors.green.shade50
                        : Colors.red.shade50,
                    borderRadius:
                    BorderRadius.circular(10),
                  ),
                  child: Text(
                    book.stock > 0
                        ? 'In Stock: ${book.stock}'
                        : 'Out of Stock',
                    style: TextStyle(
                      color: book.stock > 0
                          ? Colors.green
                          : Colors.red,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 25),

            // DESCRIPTION
            const Text(
              'About this book',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            Text(
              book.description.isNotEmpty
                  ? book.description
                  : 'No description available for this book.',
              style: const TextStyle(
                color: Colors.grey,
                fontSize: 14,
                height: 1.6,
              ),
            ),

            const SizedBox(height: 30),

            // ADD TO CART
            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton.icon(
                onPressed:
                addingToCart || book.stock <= 0
                    ? null
                    : addToCart,
                icon: addingToCart
                    ? const SizedBox(
                  height: 21,
                  width: 21,
                  child:
                  CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2.5,
                  ),
                )
                    : const Icon(
                  Icons.shopping_bag_outlined,
                ),
                label: Text(
                  book.stock <= 0
                      ? 'Out of Stock'
                      : addingToCart
                      ? 'Adding...'
                      : 'Add to Cart',
                ),
                style:
                ElevatedButton.styleFrom(
                  backgroundColor: primaryOrange,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor:
                  Colors.grey.shade400,
                  elevation: 0,
                  shape:
                  RoundedRectangleBorder(
                    borderRadius:
                    BorderRadius.circular(16),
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