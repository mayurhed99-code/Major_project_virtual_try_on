import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/utils/debouncer.dart';
import '../controllers/search_controller.dart';
import '../../domain/catalog_state_models.dart';

class SearchPage extends ConsumerStatefulWidget {
  const SearchPage({super.key});

  @override
  ConsumerState<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends ConsumerState<SearchPage> {
  final _controller = TextEditingController();
  final _debouncer = Debouncer(delay: const Duration(milliseconds: 400));

  @override
  void dispose() {
    _controller.dispose();
    _debouncer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(searchControllerProvider);

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface.withValues(alpha: 0.5),
      appBar: AppBar(
        title: Text(
          'Search',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
        children: [
          // Modern Search Bar
          Container(
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 12,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: TextField(
              controller: _controller,
              textInputAction: TextInputAction.search,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.w500,
              ),
              decoration: InputDecoration(
                hintText: 'Search for brands, styles & more...',
                hintStyle: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w400,
                ),
                prefixIcon: Container(
                  padding: const EdgeInsets.all(12),
                  child: Icon(
                    Icons.search_rounded,
                    color: Theme.of(context).colorScheme.primary,
                    size: 24,
                  ),
                ),
                suffixIcon: _controller.text.isEmpty
                    ? Container(
                        padding: const EdgeInsets.all(12),
                        child: Icon(
                          Icons.mic_rounded,
                          color: Theme.of(context).colorScheme.primary,
                          size: 24,
                        ),
                      )
                    : IconButton(
                        onPressed: () {
                          _controller.clear();
                          ref
                              .read(searchControllerProvider.notifier)
                              .updateQuery('');
                          setState(() {});
                        },
                        icon: Icon(
                          Icons.close_rounded,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 16,
                ),
              ),
              onChanged: (value) {
                setState(() {});
                _debouncer.run(
                  () => ref
                      .read(searchControllerProvider.notifier)
                      .updateQuery(value),
                );
              },
              onSubmitted: _submitSearch,
            ),
          ),
          const SizedBox(height: 24),
          if (_controller.text.trim().isEmpty) ...[
            _SearchSection(
              title: 'Recent searches',
              subtitle: 'Quick ways back into the catalog',
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: state.recentSearches
                    .map(
                      (item) => _SearchChip(
                        label: item,
                        onTap: () => _submitSearch(item),
                      ),
                    )
                    .toList(),
              ),
            ),
            const SizedBox(height: 24),
            _SearchSection(
              title: 'Trending searches',
              subtitle: 'Shaped by marketplace demand and your own history',
              child: Column(
                children: state.suggestions
                    .take(5)
                    .map(
                      (suggestion) => _TrendingSuggestionTile(
                        suggestion: suggestion,
                        onTap: () => _submitSearch(suggestion.label),
                      ),
                    )
                    .toList(),
              ),
            ),
          ] else ...[
            _SearchSection(
              title: 'Suggested for "${_controller.text.trim()}"',
              subtitle: state.isLoading
                  ? 'Looking up relevant terms...'
                  : 'Fuzzy search is enabled for small typos',
              child: state.suggestions.isEmpty && !state.isLoading
                  ? const ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text('No suggestions yet'),
                    )
                  : Column(
                      children: state.suggestions
                          .map(
                            (suggestion) => ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: Icon(
                                suggestion.source == 'Trending'
                                    ? Icons.trending_up_rounded
                                    : Icons.north_west_rounded,
                              ),
                              title: _SuggestionLabel(
                                label: suggestion.label,
                                highlight: suggestion.highlight,
                              ),
                              subtitle: Text(suggestion.source),
                              onTap: () => _submitSearch(suggestion.label),
                            ),
                          )
                          .toList(),
                    ),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _submitSearch(String value) async {
    final query = value.trim();
    if (query.isEmpty) {
      return;
    }
    await ref.read(searchControllerProvider.notifier).saveSearch(query);
    if (!mounted) {
      return;
    }
    context.push('/listing?search=${Uri.encodeComponent(query)}');
  }
}

class _SearchSection extends StatelessWidget {
  const _SearchSection({
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
              color: const Color(0xFF212121),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }
}

class _SearchChip extends StatelessWidget {
  const _SearchChip({
    required this.label,
    required this.onTap,
  });

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceVariant.withValues(alpha: 0.3),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: theme.colorScheme.outline.withValues(alpha: 0.2),
          ),
        ),
        child: Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: theme.colorScheme.onSurface,
          ),
        ),
      ),
    );
  }
}

class _TrendingSuggestionTile extends StatelessWidget {
  const _TrendingSuggestionTile({
    required this.suggestion,
    required this.onTap,
  });

  final SearchSuggestion suggestion;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.1),
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFA500).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.trending_up_rounded,
                    color: const Color(0xFFFFA500),
                    size: 20,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        suggestion.label,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        suggestion.source,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 16,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SuggestionLabel extends StatelessWidget {
  const _SuggestionLabel({required this.label, this.highlight});

  final String label;
  final String? highlight;

  @override
  Widget build(BuildContext context) {
    final query = highlight?.trim();
    if (query == null || query.isEmpty) {
      return Text(label);
    }
    final lowerLabel = label.toLowerCase();
    final lowerQuery = query.toLowerCase();
    final index = lowerLabel.indexOf(lowerQuery);
    if (index == -1) {
      return Text(label);
    }
    return RichText(
      text: TextSpan(
        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
          color: Theme.of(context).colorScheme.onSurface,
        ),
        children: [
          TextSpan(text: label.substring(0, index)),
          TextSpan(
            text: label.substring(index, index + query.length),
            style: TextStyle(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.w800,
            ),
          ),
          TextSpan(text: label.substring(index + query.length)),
        ],
      ),
    );
  }
}
