import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/book_model.dart';

class BookService {
  final SupabaseClient _supabase =
      Supabase.instance.client;

  Future<List<BookModel>> getBooks() async {
    final response = await _supabase
        .from('books')
        .select()
        .order('created_at', ascending: false);

    return (response as List)
        .map(
          (item) => BookModel.fromMap(
        Map<String, dynamic>.from(item),
      ),
    )
        .toList();
  }

  Future<List<BookModel>> getFeaturedBooks() async {
    final response = await _supabase
        .from('books')
        .select()
        .eq('featured', true)
        .order('created_at', ascending: false);

    return (response as List)
        .map(
          (item) => BookModel.fromMap(
        Map<String, dynamic>.from(item),
      ),
    )
        .toList();
  }

  Future<List<BookModel>> getTrendingBooks() async {
    final response = await _supabase
        .from('books')
        .select()
        .eq('trending', true)
        .order('created_at', ascending: false);

    return (response as List)
        .map(
          (item) => BookModel.fromMap(
        Map<String, dynamic>.from(item),
      ),
    )
        .toList();
  }
}