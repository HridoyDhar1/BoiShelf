import 'package:supabase_flutter/supabase_flutter.dart';

/// Generic pagination service for scalable list loading with Supabase
class PaginationService<T> {
  final SupabaseClient _supabase = Supabase.instance.client;
  final String tablePath;
  final T Function(Map<String, dynamic>) converter;
  final Map<String, dynamic>? filters;
  final String? orderBy;
  final bool descending;
  final int pageSize;

  // Pagination state
  int _offset = 0;
  List<T> _items = [];
  bool _hasMore = true;
  bool _isLoading = false;

  PaginationService({
    required this.tablePath,
    required this.converter,
    this.filters,
    this.orderBy,
    this.descending = true,
    this.pageSize = 20,
  });

  List<T> get items => _items;
  bool get hasMore => _hasMore;
  bool get isLoading => _isLoading;
  int get offset => _offset;

  /// Load next page of data
  Future<List<T>> loadNextPage() async {
    if (_isLoading || !_hasMore) return [];

    try {
      _isLoading = true;

      // Build Supabase query
      dynamic query = _supabase.from(tablePath).select();

      // Apply filters if provided
      if (filters != null) {
        filters!.forEach((key, value) {
          query = query.eq(key, value);
        });
      }

      // Apply ordering
      if (orderBy != null) {
        query = query.order(orderBy!, ascending: !descending);
      }

      // Apply pagination
      query = query.range(_offset, _offset + pageSize - 1);

      // Execute query
      final List<dynamic> responseData = await query;
      final List<Map<String, dynamic>> data = responseData
          .cast<Map<String, dynamic>>();

      // Convert and add to items
      final newItems = data.map((item) => converter(item)).toList();
      _items.addAll(newItems);

      // Check if there are more items
      _hasMore = newItems.length >= pageSize;
      _offset += pageSize;

      _isLoading = false;
      return newItems;
    } catch (e) {
      print('Error loading next page: $e');
      _isLoading = false;
      _hasMore = false;
      return [];
    }
  }

  /// Reset pagination
  void reset() {
    _items = [];
    _offset = 0;
    _hasMore = true;
    _isLoading = false;
  }

  /// Reload all data from beginning
  Future<List<T>> reload() async {
    reset();
    return loadNextPage();
  }

  /// Get all items loaded so far
  List<T> getAll() => _items;

  /// Get item at index
  T? getItemAt(int index) {
    if (index >= 0 && index < _items.length) {
      return _items[index];
    }
    return null;
  }

  /// Get count of items loaded
  int get itemCount => _items.length;
}

/// Abstract filter constraint for pagination
abstract class PaginationFilter {
  /// Apply this filter to the Supabase query
  dynamic apply(query);
}

/// Equality filter
class EqualityFilter extends PaginationFilter {
  final String field;
  final dynamic value;

  EqualityFilter({required this.field, required this.value});

  @override
  dynamic apply(query) {
    return query.eq(field, value);
  }
}

/// Less than filter
class LessThanFilter extends PaginationFilter {
  final String field;
  final dynamic value;

  LessThanFilter({required this.field, required this.value});

  @override
  dynamic apply(query) {
    return query.lt(field, value);
  }
}

/// Greater than filter
class GreaterThanFilter extends PaginationFilter {
  final String field;
  final dynamic value;

  GreaterThanFilter({required this.field, required this.value});

  @override
  dynamic apply(query) {
    return query.gt(field, value);
  }
}

/// Contains filter (for text search)
class ContainsFilter extends PaginationFilter {
  final String field;
  final String value;

  ContainsFilter({required this.field, required this.value});

  @override
  dynamic apply(query) {
    return query.ilike(field, '%$value%');
  }
}

/// In filter
class InFilter extends PaginationFilter {
  final String field;
  final List<dynamic> values;

  InFilter({required this.field, required this.values});

  @override
  dynamic apply(query) {
    return query.inFilter(field, values);
  }
}
