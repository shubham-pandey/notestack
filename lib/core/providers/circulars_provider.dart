import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:notestack/core/models/circular.dart';
import 'package:notestack/shared/services/supabase_service.dart';

/// Provider for Supabase service
final supabaseServiceProvider = Provider<SupabaseService>((ref) {
  return SupabaseService();
});

/// State class for circulars
class CircularsState {
  final List<Circular> allCirculars;
  final List<Circular> filteredCirculars;
  final bool isLoading;
  final bool isSyncing;
  final String? error;
  final String searchQuery;

  CircularsState({
    this.allCirculars = const [],
    this.filteredCirculars = const [],
    this.isLoading = false,
    this.isSyncing = false,
    this.error,
    this.searchQuery = '',
  });

  CircularsState copyWith({
    List<Circular>? allCirculars,
    List<Circular>? filteredCirculars,
    bool? isLoading,
    bool? isSyncing,
    String? error,
    String? searchQuery,
  }) {
    return CircularsState(
      allCirculars: allCirculars ?? this.allCirculars,
      filteredCirculars: filteredCirculars ?? this.filteredCirculars,
      isLoading: isLoading ?? this.isLoading,
      isSyncing: isSyncing ?? this.isSyncing,
      error: error,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }
}

/// Circulars notifier
class CircularsNotifier extends StateNotifier<CircularsState> {
  final SupabaseService _supabaseService;

  CircularsNotifier(this._supabaseService) : super(CircularsState()) {
    loadCirculars();
  }

  Future<void> loadCirculars() async {
    state = state.copyWith(isLoading: true);
    try {
      final circulars = await _supabaseService.fetchCirculars();
      state = state.copyWith(
        allCirculars: circulars,
        filteredCirculars: circulars,
        isLoading: false,
        error: null,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  void searchCirculars(String query) {
    state = state.copyWith(searchQuery: query);
    if (query.isEmpty) {
      state = state.copyWith(filteredCirculars: state.allCirculars);
    } else {
      final filtered = state.allCirculars.where((circular) {
        return circular.title.toLowerCase().contains(query.toLowerCase()) ||
            circular.description.toLowerCase().contains(query.toLowerCase());
      }).toList();
      state = state.copyWith(filteredCirculars: filtered);
    }
  }

  Future<void> refreshCirculars() async {
    state = state.copyWith(isSyncing: true);
    try {
      await loadCirculars();
      state = state.copyWith(isSyncing: false);
    } catch (e) {
      state = state.copyWith(isSyncing: false, error: e.toString());
    }
  }

  void updateCirculars(List<Circular> newCirculars) {
    // Merge with existing, avoiding duplicates
    final Map<int, Circular> circularMap = {
      for (var c in state.allCirculars) c.id: c
    };
    for (var c in newCirculars) {
      circularMap[c.id] = c;
    }
    final allCirculars = circularMap.values.toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    
    state = state.copyWith(
      allCirculars: allCirculars,
      filteredCirculars: state.searchQuery.isEmpty
          ? allCirculars
          : allCirculars.where((c) {
              return c.title.toLowerCase().contains(state.searchQuery.toLowerCase()) ||
                  c.description.toLowerCase().contains(state.searchQuery.toLowerCase());
            }).toList(),
    );
  }
}

/// Provider for circulars state
final circularsProvider = StateNotifierProvider<CircularsNotifier, CircularsState>((ref) {
  final supabaseService = ref.watch(supabaseServiceProvider);
  return CircularsNotifier(supabaseService);
});
