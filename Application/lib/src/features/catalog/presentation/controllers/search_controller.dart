import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/providers.dart';
import '../../domain/catalog_state_models.dart';

final searchControllerProvider =
    NotifierProvider.autoDispose<SearchController, SearchState>(
      SearchController.new,
    );

class SearchController extends AutoDisposeNotifier<SearchState> {
  var _disposed = false;

  @override
  SearchState build() {
    ref.onDispose(() {
      _disposed = true;
    });
    _loadRecents();
    _loadSuggestions();
    return const SearchState();
  }

  Future<void> _loadRecents() async {
    final recents = await ref
        .read(catalogRepositoryProvider)
        .getRecentSearches();
    if (!_disposed) {
      state = state.copyWith(recentSearches: recents);
    }
  }

  Future<void> _loadSuggestions() async {
    final suggestions = await ref
        .read(catalogRepositoryProvider)
        .getSearchSuggestions('');
    if (!_disposed) {
      state = state.copyWith(suggestions: suggestions);
    }
  }

  Future<void> updateQuery(String query) async {
    state = state.copyWith(query: query, isLoading: true);
    final suggestions = await ref
        .read(catalogRepositoryProvider)
        .getSearchSuggestions(query);
    if (!_disposed) {
      state = state.copyWith(isLoading: false, suggestions: suggestions);
    }
  }

  Future<void> saveSearch(String query) async {
    await ref.read(catalogRepositoryProvider).saveSearchQuery(query);
    await _loadRecents();
  }
}
