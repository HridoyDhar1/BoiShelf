import 'package:supabase_flutter/supabase_flutter.dart';

/// Optimized Supabase aggregation queries for scalability
class FirestoreAggregationService {
  final SupabaseClient _supabase = Supabase.instance.client;

  /// Get count of records matching query (efficient)
  Future<int> getDocumentCount(
    String table, {
    String? whereField,
    dynamic whereValue,
  }) async {
    try {
      var query = _supabase.from(table).select('id');

      if (whereField != null) {
        query = query.eq(whereField, whereValue);
      }

      final response = await query;
      return (response as List).length;
    } catch (e) {
      print('Error getting document count: $e');
      return 0;
    }
  }

  /// Get top records by field efficiently
  Future<List<Map<String, dynamic>>> getTopDocuments(
    String table, {
    String orderBy = 'created_at',
    bool descending = true,
    int limit = 10,
  }) async {
    try {
      final response = await _supabase
          .from(table)
          .select()
          .order(orderBy, ascending: !descending)
          .limit(limit);

      return List<Map<String, dynamic>>.from(response as List);
    } catch (e) {
      print('Error getting top documents: $e');
      return [];
    }
  }

  /// Batch get multiple records efficiently
  Future<List<Map<String, dynamic>>> batchGetDocuments(
    String table,
    List<String> ids, {
    String idColumn = 'id',
  }) async {
    if (ids.isEmpty) return [];

    try {
      // Supabase allows 'in' filter with multiple values
      final response = await _supabase
          .from(table)
          .select()
          .inFilter(idColumn, ids);

      return List<Map<String, dynamic>>.from(response as List);
    } catch (e) {
      print('Error in batch get: $e');
      return [];
    }
  }

  /// Get records with multiple where conditions
  Future<List<Map<String, dynamic>>> getFilteredDocuments(
    String table, {
    required List<Map<String, dynamic>> filters,
    String orderBy = 'created_at',
    bool descending = true,
    int limit = 50,
  }) async {
    try {
      var query = _supabase.from(table).select();

      // Apply filters
      for (var filter in filters) {
        final field = filter['field'] as String;
        final value = filter['value'];
        final operator = filter['operator'] as String?;

        if (operator == 'in') {
          query = query.inFilter(field, value as List);
        } else if (operator == 'contains') {
          query = query.ilike(field, '%$value%');
        } else if (operator == '<') {
          query = query.lt(field, value);
        } else if (operator == '>') {
          query = query.gt(field, value);
        } else {
          query = query.eq(field, value);
        }
      }

      // Apply ordering and limit
      final response = await query
          .order(orderBy, ascending: !descending)
          .limit(limit);

      return List<Map<String, dynamic>>.from(response as List);
    } catch (e) {
      print('Error getting filtered documents: $e');
      return [];
    }
  }

  /// Search documents by text field
  Future<List<Map<String, dynamic>>> searchDocuments(
    String table,
    String searchField,
    String searchQuery, {
    int limit = 20,
  }) async {
    try {
      final response = await _supabase
          .from(table)
          .select()
          .ilike(searchField, '%$searchQuery%')
          .limit(limit);

      return List<Map<String, dynamic>>.from(response as List);
    } catch (e) {
      print('Error searching documents: $e');
      return [];
    }
  }

  /// Efficient user lookup with stats
  Future<Map<String, dynamic>?> getUserWithStats(String userId) async {
    try {
      final userResponse = await _supabase
          .from('users')
          .select()
          .eq('id', userId)
          .maybeSingle();

      if (userResponse == null) return null;

      final userData = userResponse;

      // Get counts efficiently
      final bookCountResponse = await _supabase
          .from('books')
          .select('id')
          .eq('user_id', userId);

      final pdfCountResponse = await _supabase
          .from('pdfs')
          .select('id')
          .eq('user_id', userId);

      return {
        ...userData,
        'userId': userId,
        'totalBooks': (bookCountResponse as List).length,
        'totalPdfsUploaded': (pdfCountResponse as List).length,
      };
    } catch (e) {
      print('Error getting user with stats: $e');
      return null;
    }
  }
}
