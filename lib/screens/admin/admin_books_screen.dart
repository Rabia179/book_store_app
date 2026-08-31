import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const Color primaryOrange = Color(0xFFE76F20);
const Color lightOrange = Color(0xFFFFE9DC);
const Color pageBackground = Color(0xFFF8F7FC);

class AdminBooksScreen extends StatefulWidget {
  const AdminBooksScreen({super.key});

  @override
  State<AdminBooksScreen> createState() =>
      _AdminBooksScreenState();
}

class _AdminBooksScreenState extends State<AdminBooksScreen> {
  final supabase = Supabase.instance.client;

  bool loading = true;
  List<Map<String, dynamic>> books = [];

  @override
  void initState() {
    super.initState();
    loadBooks();
  }

  // =========================================================
  // LOAD BOOKS
  // =========================================================

  Future<void> loadBooks() async {
    setState(() {
      loading = true;
    });

    try {
      final response = await supabase
          .from('books')
          .select()
          .order('created_at', ascending: false);

      if (!mounted) return;

      setState(() {
        books = List<Map<String, dynamic>>.from(response);
        loading = false;
      });
    } on PostgrestException catch (e) {
      debugPrint('BOOK LOAD ERROR: ${e.message}');

      if (!mounted) return;

      setState(() {
        loading = false;
      });

      showMessage('Unable to load books: ${e.message}');
    } catch (e) {
      debugPrint('BOOK LOAD ERROR: $e');

      if (!mounted) return;

      setState(() {
        loading = false;
      });

      showMessage('Unable to load books');
    }
  }

  // =========================================================
  // ADD BOOK
  // =========================================================

  void openAddBook() {
    _openBookForm();
  }

  // =========================================================
  // EDIT BOOK
  // =========================================================

  void openEditBook(Map<String, dynamic> book) {
    _openBookForm(book: book);
  }

  // =========================================================
  // BOOK FORM
  // =========================================================

  void _openBookForm({
    Map<String, dynamic>? book,
  }) {
    final titleController = TextEditingController(
      text: book?['title']?.toString() ?? '',
    );

    final authorController = TextEditingController(
      text: book?['author']?.toString() ?? '',
    );

    final priceController = TextEditingController(
      text: book?['price']?.toString() ?? '',
    );

    final descriptionController = TextEditingController(
      text: book?['description']?.toString() ?? '',
    );

    final imageController = TextEditingController(
      text: book?['image_url']?.toString() ?? '',
    );

    final categoryController = TextEditingController(
      text: book?['category']?.toString() ?? '',
    );

    final stockController = TextEditingController(
      text: book?['stock']?.toString() ?? '0',
    );

    final isEditing = book != null;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(25),
        ),
      ),
      builder: (context) {
        bool saving = false;

        return StatefulBuilder(
          builder: (context, setModalState) {
            return SafeArea(
              child: Padding(
                padding: EdgeInsets.only(
                  left: 20,
                  right: 20,
                  top: 24,
                  bottom:
                  MediaQuery.of(context).viewInsets.bottom +
                      20,
                ),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,
                    children: [
                      Text(
                        isEditing
                            ? 'Edit Book'
                            : 'Add New Book',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 20),

                      _buildFormField(
                        controller: titleController,
                        label: 'Book Title',
                        icon: Icons.menu_book_outlined,
                      ),

                      const SizedBox(height: 13),

                      _buildFormField(
                        controller: authorController,
                        label: 'Author',
                        icon: Icons.person_outline,
                      ),

                      const SizedBox(height: 13),

                      _buildFormField(
                        controller: categoryController,
                        label: 'Category',
                        icon: Icons.category_outlined,
                      ),

                      const SizedBox(height: 13),

                      _buildFormField(
                        controller: priceController,
                        label: 'Price',
                        icon: Icons.attach_money_rounded,
                        keyboardType:
                        const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                      ),

                      const SizedBox(height: 13),

                      _buildFormField(
                        controller: stockController,
                        label: 'Stock',
                        icon: Icons.inventory_2_outlined,
                        keyboardType: TextInputType.number,
                      ),

                      const SizedBox(height: 13),

                      _buildFormField(
                        controller: imageController,
                        label: 'Image URL',
                        icon: Icons.image_outlined,
                      ),

                      const SizedBox(height: 13),

                      _buildFormField(
                        controller: descriptionController,
                        label: 'Description',
                        icon: Icons.description_outlined,
                        maxLines: 4,
                      ),

                      const SizedBox(height: 22),

                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          onPressed: saving
                              ? null
                              : () async {
                            final title =
                            titleController.text.trim();

                            final author =
                            authorController.text.trim();

                            final category =
                            categoryController.text.trim();

                            final price = double.tryParse(
                              priceController.text.trim(),
                            );

                            final stock = int.tryParse(
                              stockController.text.trim(),
                            );

                            final imageUrl =
                            imageController.text.trim();

                            final description =
                            descriptionController.text.trim();

                            if (title.isEmpty ||
                                author.isEmpty) {
                              showMessage(
                                'Please enter title and author',
                              );
                              return;
                            }

                            if (price == null) {
                              showMessage(
                                'Please enter a valid price',
                              );
                              return;
                            }

                            if (stock == null) {
                              showMessage(
                                'Please enter a valid stock',
                              );
                              return;
                            }

                            setModalState(() {
                              saving = true;
                            });

                            try {
                              if (isEditing) {
                                await supabase
                                    .from('books')
                                    .update({
                                  'title': title,
                                  'author': author,
                                  'category': category,
                                  'price': price,
                                  'stock': stock,
                                  'image_url': imageUrl,
                                  'description': description,
                                }).eq(
                                  'id',
                                  book['id'],
                                );

                                if (!mounted) return;

                                Navigator.pop(context);

                                showMessage(
                                  'Book updated successfully',
                                );
                              } else {
                                await supabase
                                    .from('books')
                                    .insert({
                                  'title': title,
                                  'author': author,
                                  'category': category,
                                  'price': price,
                                  'stock': stock,
                                  'image_url': imageUrl,
                                  'description': description,
                                });

                                if (!mounted) return;

                                Navigator.pop(context);

                                showMessage(
                                  'Book added successfully',
                                );
                              }

                              await loadBooks();
                            } on PostgrestException catch (e) {
                              debugPrint(
                                'BOOK SAVE ERROR: ${e.message}',
                              );

                              if (!mounted) return;

                              setModalState(() {
                                saving = false;
                              });

                              showMessage(
                                'Supabase Error: ${e.message}',
                              );
                            } catch (e) {
                              debugPrint(
                                'BOOK SAVE ERROR: $e',
                              );

                              if (!mounted) return;

                              setModalState(() {
                                saving = false;
                              });

                              showMessage(
                                'Unable to save book',
                              );
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryOrange,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius:
                              BorderRadius.circular(15),
                            ),
                          ),
                          child: saving
                              ? const SizedBox(
                            height: 22,
                            width: 22,
                            child:
                            CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2.5,
                            ),
                          )
                              : Text(
                            isEditing
                                ? 'Save Changes'
                                : 'Add Book',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  // =========================================================
  // DELETE BOOK
  // =========================================================

  Future<void> deleteBook(
      Map<String, dynamic> book,
      ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text(
            'Delete Book?',
            style: TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(
            'Are you sure you want to delete '
                '"${book['title']}"?',
          ),
          actions: [
            TextButton(
              onPressed: () =>
                  Navigator.pop(context, false),
              child: const Text(
                'Cancel',
                style: TextStyle(
                  color: Colors.grey,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () =>
                  Navigator.pop(context, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryOrange,
                foregroundColor: Colors.white,
                elevation: 0,
              ),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;

    try {
      await supabase
          .from('books')
          .delete()
          .eq('id', book['id']);

      if (!mounted) return;

      showMessage('Book deleted successfully');

      await loadBooks();
    } on PostgrestException catch (e) {
      debugPrint(
        'BOOK DELETE ERROR: ${e.message}',
      );

      if (!mounted) return;

      showMessage(
        'Unable to delete book: ${e.message}',
      );
    } catch (e) {
      if (!mounted) return;

      showMessage('Unable to delete book');
    }
  }

  // =========================================================
  // FORM FIELD
  // =========================================================

  Widget _buildFormField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(
          icon,
          color: primaryOrange,
        ),
        filled: true,
        fillColor: pageBackground,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(
            color: primaryOrange,
            width: 1.2,
          ),
        ),
      ),
    );
  }

  // =========================================================
  // BOOK CARD
  // =========================================================

  Widget _buildBookCard(
      Map<String, dynamic> book,
      ) {
    final title =
        book['title']?.toString() ?? 'Untitled';

    final author =
        book['author']?.toString() ?? 'Unknown Author';

    final category =
        book['category']?.toString() ?? '';

    final imageUrl =
        book['image_url']?.toString() ?? '';

    final price =
        book['price']?.toString() ?? '0';

    final stock =
        book['stock']?.toString() ?? '0';

    return Container(
      margin: const EdgeInsets.only(
        bottom: 14,
      ),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          _buildBookImage(imageUrl),

          const SizedBox(width: 13),

          Expanded(
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  author,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 12,
                  ),
                ),

                const SizedBox(height: 7),

                if (category.isNotEmpty)
                  Text(
                    category,
                    style: const TextStyle(
                      color: primaryOrange,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                const SizedBox(height: 6),

                Row(
                  children: [
                    Text(
                      '\$$price',
                      style: const TextStyle(
                        color: primaryOrange,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'Stock: $stock',
                      style: const TextStyle(
                        color: Colors.grey,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(width: 8),

          Column(
            children: [
              IconButton(
                tooltip: 'Edit',
                onPressed: () =>
                    openEditBook(book),
                icon: const Icon(
                  Icons.edit_outlined,
                  color: primaryOrange,
                  size: 21,
                ),
              ),
              IconButton(
                tooltip: 'Delete',
                onPressed: () =>
                    deleteBook(book),
                icon: const Icon(
                  Icons.delete_outline_rounded,
                  color: Colors.redAccent,
                  size: 21,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBookImage(
      String imageUrl,
      ) {
    if (imageUrl.isEmpty) {
      return Container(
        height: 82,
        width: 60,
        decoration: BoxDecoration(
          color: lightOrange,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(
          Icons.menu_book_rounded,
          color: primaryOrange,
          size: 30,
        ),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Image.network(
        imageUrl,
        height: 82,
        width: 60,
        fit: BoxFit.cover,
        errorBuilder:
            (context, error, stackTrace) {
          return Container(
            height: 82,
            width: 60,
            color: lightOrange,
            child: const Icon(
              Icons.broken_image_outlined,
              color: primaryOrange,
            ),
          );
        },
      ),
    );
  }

  // =========================================================
  // MESSAGE
  // =========================================================

  void showMessage(
      String message,
      ) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // =========================================================
  // BUILD
  // =========================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pageBackground,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'Manage Books',
          style: TextStyle(
            color: Color(0xFF20202A),
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            onPressed: loadBooks,
            icon: const Icon(
              Icons.refresh_rounded,
              color: primaryOrange,
            ),
          ),
          const SizedBox(width: 5),
        ],
      ),
      floatingActionButton:
      FloatingActionButton.extended(
        onPressed: openAddBook,
        backgroundColor: primaryOrange,
        foregroundColor: Colors.white,
        icon: const Icon(
          Icons.add_rounded,
        ),
        label: const Text(
          'Add Book',
          style: TextStyle(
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
          : books.isEmpty
          ? _buildEmptyState()
          : RefreshIndicator(
        color: primaryOrange,
        onRefresh: loadBooks,
        child: ListView.builder(
          padding:
          const EdgeInsets.fromLTRB(
            20,
            10,
            20,
            100,
          ),
          itemCount: books.length,
          itemBuilder:
              (context, index) {
            return _buildBookCard(
              books[index],
            );
          },
        ),
      ),
    );
  }

  // =========================================================
  // EMPTY STATE
  // =========================================================

  Widget _buildEmptyState() {
    return RefreshIndicator(
      color: primaryOrange,
      onRefresh: loadBooks,
      child: ListView(
        physics:
        const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(
            height:
            MediaQuery.of(context).size.height *
                0.28,
          ),
          Center(
            child: Column(
              children: [
                Container(
                  height: 85,
                  width: 85,
                  decoration:
                  const BoxDecoration(
                    color: lightOrange,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.menu_book_rounded,
                    color: primaryOrange,
                    size: 42,
                  ),
                ),
                const SizedBox(height: 18),
                const Text(
                  'No Books Found',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 7),
                const Text(
                  'Add your first book to the store.',
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed: openAddBook,
                  icon: const Icon(
                    Icons.add,
                  ),
                  label: const Text(
                    'Add Book',
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryOrange,
                    foregroundColor: Colors.white,
                    elevation: 0,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}