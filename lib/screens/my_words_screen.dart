import 'package:flutter/material.dart';

import '../models/app_settings.dart';
import '../models/vocabulary_word.dart';
import '../l10n/app_strings.dart';
import '../state/vocabulary_controller.dart';
import '../widgets/add_edit_word_sheet.dart';
import '../widgets/brand_floating_add_button.dart';
import '../widgets/word_list_tile.dart';
import 'word_details_screen.dart';

class MyWordsScreen extends StatefulWidget {
  final VocabularyController controller;

  const MyWordsScreen({super.key, required this.controller});

  @override
  State<MyWordsScreen> createState() => _MyWordsScreenState();
}

class _MyWordsScreenState extends State<MyWordsScreen> {
  late final TextEditingController _searchCtrl;

  @override
  void initState() {
    super.initState();
    _searchCtrl = TextEditingController(text: widget.controller.searchQuery);
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _openAddWord() async {
    final result = await AddEditWordSheet.show(
      context,
      controller: widget.controller,
    );
    if (result == null || !mounted) return;

    if (result.wasDuplicateOpened && result.word.id != null) {
      _openWordDetails(result.word);
      return;
    }

    final strings = widget.controller.strings;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          strings.wordAddedToast(
            result.word.word,
            result.word.informationStatus,
            isOffline: widget.controller.isOffline,
          ),
        ),
      ),
    );
  }

  void _openWordDetails(VocabularyWord word) {
    if (word.id == null) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => WordDetailsScreen(
          controller: widget.controller,
          wordId: word.id!,
          initialWord: word,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = widget.controller.strings;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final words = widget.controller.filteredWords;
    final currentSort = widget.controller.sortOrder;
    final isSearching = widget.controller.searchQuery.trim().isNotEmpty;

    return Scaffold(
      floatingActionButton: BrandFloatingAddButton(
        key: const Key('my_words_fab_add'),
        onPressed: _openAddWord,
        label: strings.addNewWord,
      ),
      body: Column(
        children: [
          // Search bar + sort header
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  key: const Key('vocabulary_search_field'),
                  controller: _searchCtrl,
                  textInputAction: TextInputAction.search,
                  onChanged: (value) => widget.controller.setSearchQuery(value),
                  decoration: InputDecoration(
                    hintText: strings.searchHint,
                    hintMaxLines: 1,
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _searchCtrl.text.isNotEmpty
                        ? IconButton(
                            onPressed: () {
                              _searchCtrl.clear();
                              widget.controller.setSearchQuery('');
                            },
                            icon: const Icon(Icons.clear_rounded),
                          )
                        : null,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Text(
                      strings.wordsCountLabel(words.length),
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Spacer(),
                    _SortMenu(
                      current: currentSort,
                      strings: strings,
                      onSelected: widget.controller.setSortOrder,
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Word list or empty state
          Expanded(
            child: words.isEmpty
                ? _EmptyWordsView(
                    isSearching: isSearching,
                    strings: strings,
                    onAddWord: _openAddWord,
                  )
                : RefreshIndicator(
                    onRefresh: widget.controller.refreshWords,
                    child: ListView.separated(
                      padding: const EdgeInsets.fromLTRB(20, 6, 20, 100),
                      itemCount: words.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final word = words[index];
                        return WordListTile(
                          word: word,
                          strings: strings,
                          isEnriching: widget.controller.isEnriching(word.id),
                          onTap: () => _openWordDetails(word),
                          onPlayAudio: () =>
                              widget.controller.playPronunciation(word),
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _EmptyWordsView extends StatelessWidget {
  final bool isSearching;
  final AppStrings strings;
  final VoidCallback onAddWord;

  const _EmptyWordsView({
    required this.isSearching,
    required this.strings,
    required this.onAddWord,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                color: colorScheme.primary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                isSearching
                    ? Icons.search_off_rounded
                    : Icons.menu_book_rounded,
                size: 34,
                color: colorScheme.primary,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              isSearching ? strings.noSearchResults : strings.noWordsYetTitle,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            if (!isSearching) ...[
              const SizedBox(height: 6),
              Text(
                strings.noWordsYetSubtitle,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 18),
              FilledButton.icon(
                onPressed: onAddWord,
                icon: const Icon(Icons.add_rounded, size: 20),
                label: Text(strings.addNewWord),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SortMenu extends StatelessWidget {
  final SortOrder current;
  final AppStrings strings;
  final ValueChanged<SortOrder> onSelected;

  const _SortMenu({
    required this.current,
    required this.strings,
    required this.onSelected,
  });

  String _labelFor(SortOrder order) {
    switch (order) {
      case SortOrder.newest:
        return strings.sortNewest;
      case SortOrder.oldest:
        return strings.sortOldest;
      case SortOrder.alphabetical:
        return strings.sortAlphabetical;
    }
  }

  IconData _iconFor(SortOrder order) {
    switch (order) {
      case SortOrder.newest:
        return Icons.schedule_rounded;
      case SortOrder.oldest:
        return Icons.history_rounded;
      case SortOrder.alphabetical:
        return Icons.sort_by_alpha_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return PopupMenuButton<SortOrder>(
      onSelected: onSelected,
      position: PopupMenuPosition.under,
      tooltip: '',
      color: Theme.of(context).cardTheme.color,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      itemBuilder: (context) => [
        for (final order in SortOrder.values)
          PopupMenuItem<SortOrder>(
            value: order,
            height: 44,
            child: Row(
              children: [
                Icon(
                  order == current
                      ? Icons.check_circle_rounded
                      : _iconFor(order),
                  size: 18,
                  color: order == current
                      ? colorScheme.primary
                      : colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 10),
                Text(
                  _labelFor(order),
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: order == current
                        ? FontWeight.w800
                        : FontWeight.w600,
                    color: order == current ? colorScheme.primary : null,
                  ),
                ),
              ],
            ),
          ),
      ],
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: colorScheme.primary.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.swap_vert_rounded, size: 16, color: colorScheme.primary),
            const SizedBox(width: 6),
            Text(
              _labelFor(current),
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: colorScheme.primary,
              ),
            ),
            Icon(
              Icons.arrow_drop_down_rounded,
              size: 20,
              color: colorScheme.primary,
            ),
          ],
        ),
      ),
    );
  }
}
