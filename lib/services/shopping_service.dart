import 'package:supabase_flutter/supabase_flutter.dart';

class ShoppingService {
  final SupabaseClient _supabase = Supabase.instance.client;

  String get userId {
    final user = _supabase.auth.currentUser;

    if (user == null) {
      throw Exception('User is not logged in');
    }

    return user.id;
  }

  // =========================
  // WISHLIST
  // =========================

  Future<void> addToWishlist(int bookId) async {
    await _supabase.from('wishlists').upsert(
      {
        'user_id': userId,
        'book_id': bookId,
      },
      onConflict: 'user_id,book_id',
    );
  }

  Future<void> removeFromWishlist(int bookId) async {
    await _supabase
        .from('wishlists')
        .delete()
        .eq('user_id', userId)
        .eq('book_id', bookId);
  }

  Future<List<int>> getWishlistBookIds() async {
    final response = await _supabase
        .from('wishlists')
        .select('book_id')
        .eq('user_id', userId);

    return (response as List)
        .map((item) => (item['book_id'] as num).toInt())
        .toList();
  }

  // =========================
  // CART
  // =========================

  Future<void> addToCart(int bookId) async {
    final existing = await _supabase
        .from('cart_items')
        .select('id, quantity')
        .eq('user_id', userId)
        .eq('book_id', bookId)
        .maybeSingle();

    if (existing == null) {
      await _supabase.from('cart_items').insert({
        'user_id': userId,
        'book_id': bookId,
        'quantity': 1,
      });
    } else {
      final quantity =
      (existing['quantity'] as num).toInt();

      await _supabase
          .from('cart_items')
          .update({
        'quantity': quantity + 1,
      })
          .eq('id', existing['id']);
    }
  }

  Future<void> updateCartQuantity(
      int bookId,
      int quantity,
      ) async {
    if (quantity <= 0) {
      await removeFromCart(bookId);
      return;
    }

    await _supabase
        .from('cart_items')
        .update({
      'quantity': quantity,
    })
        .eq('user_id', userId)
        .eq('book_id', bookId);
  }

  Future<void> removeFromCart(int bookId) async {
    await _supabase
        .from('cart_items')
        .delete()
        .eq('user_id', userId)
        .eq('book_id', bookId);
  }

  Future<List<Map<String, dynamic>>> getCartItems() async {
    final response = await _supabase
        .from('cart_items')
        .select('id, quantity, book_id, books(*)')
        .eq('user_id', userId)
        .order('created_at', ascending: false);

    return List<Map<String, dynamic>>.from(response);
  }
}