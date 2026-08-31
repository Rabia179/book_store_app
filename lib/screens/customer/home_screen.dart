import 'package:flutter/material.dart';

import '../../models/book_model.dart';
import '../../services/book_service.dart';
import '../../services/shopping_service.dart';

import 'wishlist_screen.dart';
import 'cart_screen.dart';
import 'profile_screen.dart';
import 'book_details_screen.dart';

const Color primaryOrange = Color(0xFFE76F20);
const Color lightOrange = Color(0xFFFFE9DC);
const Color pageBackground = Color(0xFFF8F7FC);

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: currentIndex,
        children: const [
          HomeContent(),
          WishlistScreen(),
          CartScreen(),
          ProfileScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: Colors.white,
        selectedIndex: currentIndex,
        indicatorColor: lightOrange,
        elevation: 3,
        onDestinationSelected: (index) {
          setState(() {
            currentIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(
              Icons.home_rounded,
              color: primaryOrange,
            ),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_border_rounded),
            selectedIcon: Icon(
              Icons.favorite_rounded,
              color: primaryOrange,
            ),
            label: 'Wishlist',
          ),
          NavigationDestination(
            icon: Icon(Icons.shopping_bag_outlined),
            selectedIcon: Icon(
              Icons.shopping_bag_rounded,
              color: primaryOrange,
            ),
            label: 'Cart',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(
              Icons.person_rounded,
              color: primaryOrange,
            ),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

class HomeContent extends StatefulWidget {
  const HomeContent({super.key});

  @override
  State<HomeContent> createState() => _HomeContentState();
}

class _HomeContentState extends State<HomeContent> {
  final BookService bookService = BookService();
  final ShoppingService shoppingService = ShoppingService();

  List<BookModel> books = [];
  List<BookModel> featuredBooks = [];
  List<BookModel> trendingBooks = [];

  Set<int> wishlistIds = {};

  bool loading = true;
  String? errorMessage;

  String searchText = '';
  int selectedCategory = 0;

  final List<String> categories = [
    'All',
    'Fiction',
    'Romance',
    'Mystery',
    'Science',
    'History',
  ];

  @override
  void initState() {
    super.initState();
    loadHomeData();
  }

  // =========================================================
  // LOAD HOME DATA
  // =========================================================

  Future<void> loadHomeData() async {
    setState(() {
      loading = true;
      errorMessage = null;
    });

    try {
      final results = await Future.wait([
        bookService.getBooks(),
        bookService.getFeaturedBooks(),
        bookService.getTrendingBooks(),
        shoppingService.getWishlistBookIds(),
      ]);

      if (!mounted) return;

      setState(() {
        books = results[0] as List<BookModel>;
        featuredBooks = results[1] as List<BookModel>;
        trendingBooks = results[2] as List<BookModel>;
        wishlistIds =
        Set<int>.from(results[3] as List<int>);
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        loading = false;
        errorMessage =
        'Unable to load books. Please try again.';
      });
    }
  }

  // =========================================================
  // FILTER BOOKS
  // =========================================================

  List<BookModel> filterBooks(
      List<BookModel> source,
      ) {
    List<BookModel> result =
    List<BookModel>.from(source);

    if (selectedCategory != 0) {
      final category =
      categories[selectedCategory];

      result = result
          .where(
            (book) =>
        book.category.toLowerCase() ==
            category.toLowerCase(),
      )
          .toList();
    }

    if (searchText.trim().isNotEmpty) {
      final search =
      searchText.trim().toLowerCase();

      result = result.where((book) {
        return book.title
            .toLowerCase()
            .contains(search) ||
            book.author
                .toLowerCase()
                .contains(search) ||
            book.category
                .toLowerCase()
                .contains(search);
      }).toList();
    }

    return result;
  }

  // =========================================================
  // OPEN BOOK DETAILS
  // =========================================================

  void openBookDetails(BookModel book) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BookDetailsScreen(
          book: book,
        ),
      ),
    );
  }

  // =========================================================
  // WISHLIST
  // =========================================================

  Future<void> toggleWishlist(
      BookModel book,
      ) async {
    final isFavorite =
    wishlistIds.contains(book.id);

    try {
      if (isFavorite) {
        await shoppingService.removeFromWishlist(
          book.id,
        );
      } else {
        await shoppingService.addToWishlist(
          book.id,
        );
      }

      if (!mounted) return;

      setState(() {
        if (isFavorite) {
          wishlistIds.remove(book.id);
        } else {
          wishlistIds.add(book.id);
        }
      });

      showMessage(
        isFavorite
            ? 'Removed from wishlist'
            : 'Added to wishlist',
      );
    } catch (e) {
      if (!mounted) return;

      showMessage(
        'Unable to update wishlist',
      );
    }
  }

  // =========================================================
  // ADD TO CART
  // =========================================================

  Future<void> addToCart(
      BookModel book,
      ) async {
    if (book.stock <= 0) {
      showMessage(
        'This book is out of stock',
      );
      return;
    }

    try {
      await shoppingService.addToCart(
        book.id,
      );

      if (!mounted) return;

      showMessage(
        '${book.title} added to cart',
      );
    } catch (e) {
      if (!mounted) return;

      showMessage(
        'Unable to add book to cart',
      );
    }
  }

  // =========================================================
  // MESSAGE
  // =========================================================

  void showMessage(
      String message,
      ) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior:
        SnackBarBehavior.floating,
      ),
    );
  }

  // =========================================================
  // BUILD
  // =========================================================

  @override
  Widget build(BuildContext context) {
    final filteredFeatured =
    filterBooks(featuredBooks);

    final filteredTrending =
    filterBooks(trendingBooks);

    final filteredAll =
    filterBooks(books);

    return Scaffold(
      backgroundColor: pageBackground,
      body: SafeArea(
        child: RefreshIndicator(
          color: primaryOrange,
          onRefresh: loadHomeData,
          child: SingleChildScrollView(
            physics:
            const AlwaysScrollableScrollPhysics(),
            padding:
            const EdgeInsets.fromLTRB(
              20,
              18,
              20,
              30,
            ),
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                // =====================================================
                // HEADER
                // =====================================================

                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment:
                        CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Good morning 👋',
                            style: TextStyle(
                              color: Colors.grey,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 5),
                          const Text(
                            'Book Haven',
                            style: TextStyle(
                              fontSize: 27,
                              fontWeight:
                              FontWeight.bold,
                              color:
                              Color(0xFF20202A),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      height: 46,
                      width: 46,
                      decoration:
                      BoxDecoration(
                        color: Colors.white,
                        borderRadius:
                        BorderRadius.circular(
                          15,
                        ),
                      ),
                      child: const Icon(
                        Icons
                            .notifications_none_rounded,
                        color:
                        Color(0xFF20202A),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 22),

                // =====================================================
                // SEARCH
                // =====================================================

                Container(
                  decoration:
                  BoxDecoration(
                    color: Colors.white,
                    borderRadius:
                    BorderRadius.circular(
                      17,
                    ),
                  ),
                  child: TextField(
                    onChanged: (value) {
                      setState(() {
                        searchText = value;
                      });
                    },
                    decoration:
                    const InputDecoration(
                      hintText:
                      'Search books, authors...',
                      prefixIcon: Icon(
                        Icons.search_rounded,
                        color:
                        primaryOrange,
                      ),
                      border:
                      InputBorder.none,
                      contentPadding:
                      EdgeInsets.symmetric(
                        vertical: 16,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 25),

                // =====================================================
                // PROMOTIONAL BANNER
                // =====================================================

                Container(
                  width: double.infinity,
                  padding:
                  const EdgeInsets.all(22),
                  decoration:
                  BoxDecoration(
                    color: primaryOrange,
                    borderRadius:
                    BorderRadius.circular(
                      24,
                    ),
                  ),
                  child: const Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                          CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Discover your\nnext great read',
                              style: TextStyle(
                                color:
                                Colors.white,
                                fontSize: 22,
                                fontWeight:
                                FontWeight.bold,
                                height: 1.2,
                              ),
                            ),
                            SizedBox(height: 10),
                            Text(
                              'Find books you will love.',
                              style: TextStyle(
                                color:
                                Colors.white70,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        Icons
                            .auto_stories_rounded,
                        color: Colors.white,
                        size: 68,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 28),

                // =====================================================
                // CATEGORIES
                // =====================================================

                const Text(
                  'Categories',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight:
                    FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 14),

                SizedBox(
                  height: 43,
                  child: ListView.builder(
                    scrollDirection:
                    Axis.horizontal,
                    itemCount:
                    categories.length,
                    itemBuilder:
                        (context, index) {
                      final selected =
                          selectedCategory ==
                              index;

                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            selectedCategory =
                                index;
                          });
                        },
                        child: Container(
                          margin:
                          const EdgeInsets
                              .only(
                            right: 10,
                          ),
                          padding:
                          const EdgeInsets
                              .symmetric(
                            horizontal: 18,
                            vertical: 11,
                          ),
                          decoration:
                          BoxDecoration(
                            color: selected
                                ? primaryOrange
                                : Colors.white,
                            borderRadius:
                            BorderRadius
                                .circular(
                              14,
                            ),
                          ),
                          child: Text(
                            categories[index],
                            style: TextStyle(
                              color: selected
                                  ? Colors.white
                                  : Colors.grey
                                  .shade700,
                              fontWeight:
                              FontWeight.w600,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),

                const SizedBox(height: 28),

                // =====================================================
                // LOADING / ERROR / DATA
                // =====================================================

                if (loading)
                  const Center(
                    child: Padding(
                      padding:
                      EdgeInsets.all(40),
                      child:
                      CircularProgressIndicator(
                        color:
                        primaryOrange,
                      ),
                    ),
                  )
                else if (errorMessage != null)
                  ErrorBox(
                    message:
                    errorMessage!,
                    onRetry:
                    loadHomeData,
                  )
                else ...[
                    // =================================================
                    // FEATURED BOOKS
                    // =================================================

                    Row(
                      mainAxisAlignment:
                      MainAxisAlignment
                          .spaceBetween,
                      children: [
                        const Text(
                          'Featured Books',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight:
                            FontWeight.bold,
                          ),
                        ),
                        TextButton(
                          onPressed: () {},
                          child: const Text(
                            'View all',
                            style:
                            TextStyle(
                              color:
                              primaryOrange,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    if (filteredFeatured
                        .isEmpty)
                      const EmptyBooks(
                        message:
                        'No featured books found.',
                      )
                    else
                      SizedBox(
                        height: 300,
                        child:
                        ListView.builder(
                          scrollDirection:
                          Axis.horizontal,
                          itemCount:
                          filteredFeatured
                              .length,
                          itemBuilder:
                              (context, index) {
                            final book =
                            filteredFeatured[
                            index];

                            return BookCard(
                              book: book,
                              isFavorite:
                              wishlistIds
                                  .contains(
                                book.id,
                              ),
                              onFavorite:
                                  () =>
                                  toggleWishlist(
                                    book,
                                  ),
                              onAddToCart:
                                  () =>
                                  addToCart(
                                    book,
                                  ),
                              onTap: () =>
                                  openBookDetails(
                                    book,
                                  ),
                            );
                          },
                        ),
                      ),

                    const SizedBox(height: 28),

                    // =================================================
                    // TRENDING
                    // =================================================

                    const Text(
                      'Trending Now 🔥',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight:
                        FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 14),

                    if (filteredTrending
                        .isEmpty)
                      const EmptyBooks(
                        message:
                        'No trending books found.',
                      )
                    else
                      ListView.builder(
                        shrinkWrap: true,
                        physics:
                        const NeverScrollableScrollPhysics(),
                        itemCount:
                        filteredTrending
                            .length,
                        itemBuilder:
                            (context, index) {
                          final book =
                          filteredTrending[
                          index];

                          return TrendingBook(
                            book: book,
                            isFavorite:
                            wishlistIds
                                .contains(
                              book.id,
                            ),
                            onFavorite:
                                () =>
                                toggleWishlist(
                                  book,
                                ),
                            onAddToCart:
                                () =>
                                addToCart(
                                  book,
                                ),
                            onTap: () =>
                                openBookDetails(
                                  book,
                                ),
                          );
                        },
                      ),

                    // =================================================
                    // ALL BOOKS
                    // =================================================

                    const SizedBox(height: 28),

                    const Text(
                      'All Books',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight:
                        FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 14),

                    if (filteredAll.isEmpty)
                      const EmptyBooks(
                        message:
                        'No books found.',
                      )
                    else
                      ListView.builder(
                        shrinkWrap: true,
                        physics:
                        const NeverScrollableScrollPhysics(),
                        itemCount:
                        filteredAll.length,
                        itemBuilder:
                            (context, index) {
                          final book =
                          filteredAll[index];

                          return TrendingBook(
                            book: book,
                            isFavorite:
                            wishlistIds
                                .contains(
                              book.id,
                            ),
                            onFavorite:
                                () =>
                                toggleWishlist(
                                  book,
                                ),
                            onAddToCart:
                                () =>
                                addToCart(
                                  book,
                                ),
                            onTap: () =>
                                openBookDetails(
                                  book,
                                ),
                          );
                        },
                      ),
                  ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// =====================================================
// BOOK CARD
// =====================================================

class BookCard extends StatelessWidget {
  final BookModel book;
  final bool isFavorite;
  final VoidCallback onFavorite;
  final VoidCallback onAddToCart;
  final VoidCallback onTap;

  const BookCard({
    super.key,
    required this.book,
    required this.isFavorite,
    required this.onFavorite,
    required this.onAddToCart,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius:
      BorderRadius.circular(20),
      child: Container(
        width: 180,
        margin:
        const EdgeInsets.only(right: 15),
        padding:
        const EdgeInsets.all(12),
        decoration:
        BoxDecoration(
          color: Colors.white,
          borderRadius:
          BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment:
          CrossAxisAlignment.start,
          children: [
            // BOOK IMAGE
            Stack(
              children: [
                Container(
                  height: 145,
                  width: double.infinity,
                  decoration:
                  BoxDecoration(
                    color: lightOrange,
                    borderRadius:
                    BorderRadius.circular(
                      15,
                    ),
                  ),
                  child:
                  book.imageUrl.isNotEmpty
                      ? ClipRRect(
                    borderRadius:
                    BorderRadius
                        .circular(
                      15,
                    ),
                    child:
                    Image.network(
                      book.imageUrl,
                      fit: BoxFit
                          .cover,
                      errorBuilder:
                          (_, __, ___) {
                        return const Icon(
                          Icons
                              .menu_book_rounded,
                          size: 58,
                          color:
                          primaryOrange,
                        );
                      },
                    ),
                  )
                      : const Icon(
                    Icons
                        .menu_book_rounded,
                    size: 58,
                    color:
                    primaryOrange,
                  ),
                ),

                // WISHLIST BUTTON
                Positioned(
                  top: 8,
                  right: 8,
                  child: GestureDetector(
                    onTap:
                    onFavorite,
                    child: Container(
                      height: 34,
                      width: 34,
                      decoration:
                      const BoxDecoration(
                        color: Colors.white,
                        shape:
                        BoxShape.circle,
                      ),
                      child: Icon(
                        isFavorite
                            ? Icons.favorite
                            : Icons
                            .favorite_border,
                        color:
                        primaryOrange,
                        size: 19,
                      ),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 11),

            // TITLE
            Text(
              book.title,
              maxLines: 1,
              overflow:
              TextOverflow.ellipsis,
              style:
              const TextStyle(
                fontSize: 15,
                fontWeight:
                FontWeight.bold,
              ),
            ),

            const SizedBox(height: 5),

            // AUTHOR
            Text(
              book.author,
              maxLines: 1,
              overflow:
              TextOverflow.ellipsis,
              style:
              const TextStyle(
                fontSize: 12,
                color: Colors.grey,
              ),
            ),

            const Spacer(),

            // PRICE + CART
            Row(
              children: [
                Expanded(
                  child: Text(
                    '\$${book.price.toStringAsFixed(2)}',
                    style:
                    const TextStyle(
                      fontWeight:
                      FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                ),
                GestureDetector(
                  onTap:
                  onAddToCart,
                  child: Container(
                    height: 33,
                    width: 33,
                    decoration:
                    BoxDecoration(
                      color:
                      primaryOrange,
                      borderRadius:
                      BorderRadius
                          .circular(
                        10,
                      ),
                    ),
                    child: const Icon(
                      Icons.add,
                      color:
                      Colors.white,
                      size: 19,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// =====================================================
// TRENDING BOOK
// =====================================================

class TrendingBook
    extends StatelessWidget {
  final BookModel book;
  final bool isFavorite;
  final VoidCallback onFavorite;
  final VoidCallback onAddToCart;
  final VoidCallback onTap;

  const TrendingBook({
    super.key,
    required this.book,
    required this.isFavorite,
    required this.onFavorite,
    required this.onAddToCart,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius:
      BorderRadius.circular(18),
      child: Container(
        margin:
        const EdgeInsets.only(
          bottom: 12,
        ),
        padding:
        const EdgeInsets.all(12),
        decoration:
        BoxDecoration(
          color: Colors.white,
          borderRadius:
          BorderRadius.circular(18),
        ),
        child: Row(
          children: [
            // BOOK IMAGE
            Container(
              height: 70,
              width: 58,
              decoration:
              BoxDecoration(
                color: lightOrange,
                borderRadius:
                BorderRadius.circular(
                  12,
                ),
              ),
              child:
              book.imageUrl.isNotEmpty
                  ? ClipRRect(
                borderRadius:
                BorderRadius
                    .circular(
                  12,
                ),
                child:
                Image.network(
                  book.imageUrl,
                  fit: BoxFit.cover,
                  errorBuilder:
                      (_, __, ___) {
                    return const Icon(
                      Icons
                          .book_rounded,
                      color:
                      primaryOrange,
                    );
                  },
                ),
              )
                  : const Icon(
                Icons.book_rounded,
                color:
                primaryOrange,
              ),
            ),

            const SizedBox(width: 13),

            // BOOK INFO
            Expanded(
              child: Column(
                crossAxisAlignment:
                CrossAxisAlignment.start,
                children: [
                  Text(
                    book.title,
                    maxLines: 1,
                    overflow:
                    TextOverflow.ellipsis,
                    style:
                    const TextStyle(
                      fontWeight:
                      FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    book.author,
                    maxLines: 1,
                    overflow:
                    TextOverflow.ellipsis,
                    style:
                    const TextStyle(
                      color: Colors.grey,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '\$${book.price.toStringAsFixed(2)}',
                    style:
                    const TextStyle(
                      fontWeight:
                      FontWeight.bold,
                      color:
                      primaryOrange,
                    ),
                  ),
                ],
              ),
            ),

            // ACTIONS
            Column(
              children: [
                IconButton(
                  constraints:
                  const BoxConstraints(),
                  padding:
                  const EdgeInsets.all(
                    5,
                  ),
                  onPressed:
                  onFavorite,
                  icon: Icon(
                    isFavorite
                        ? Icons.favorite
                        : Icons
                        .favorite_border,
                    color:
                    primaryOrange,
                    size: 21,
                  ),
                ),
                GestureDetector(
                  onTap:
                  onAddToCart,
                  child: Container(
                    height: 32,
                    width: 32,
                    decoration:
                    BoxDecoration(
                      color:
                      primaryOrange,
                      borderRadius:
                      BorderRadius
                          .circular(
                        10,
                      ),
                    ),
                    child: const Icon(
                      Icons.add,
                      color:
                      Colors.white,
                      size: 18,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// =====================================================
// EMPTY STATE
// =====================================================

class EmptyBooks
    extends StatelessWidget {
  final String message;

  const EmptyBooks({
    super.key,
    required this.message,
  });

  @override
  Widget build(
      BuildContext context,
      ) {
    return Container(
      width: double.infinity,
      padding:
      const EdgeInsets.all(25),
      decoration:
      BoxDecoration(
        color: Colors.white,
        borderRadius:
        BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          const Icon(
            Icons
                .menu_book_outlined,
            size: 45,
            color:
            primaryOrange,
          ),
          const SizedBox(height: 10),
          Text(
            message,
            textAlign:
            TextAlign.center,
            style:
            const TextStyle(
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }
}

// =====================================================
// ERROR
// =====================================================

class ErrorBox
    extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const ErrorBox({
    super.key,
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(
      BuildContext context,
      ) {
    return Center(
      child: Container(
        width: double.infinity,
        padding:
        const EdgeInsets.all(25),
        decoration:
        BoxDecoration(
          color: Colors.white,
          borderRadius:
          BorderRadius.circular(
            18,
          ),
        ),
        child: Column(
          children: [
            const Icon(
              Icons
                  .cloud_off_rounded,
              size: 50,
              color:
              primaryOrange,
            ),
            const SizedBox(height: 10),
            Text(
              message,
              textAlign:
              TextAlign.center,
              style:
              const TextStyle(
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 15),
            ElevatedButton(
              onPressed:
              onRetry,
              style:
              ElevatedButton.styleFrom(
                backgroundColor:
                primaryOrange,
                foregroundColor:
                Colors.white,
              ),
              child:
              const Text(
                'Retry',
              ),
            ),
          ],
        ),
      ),
    );
  }
}