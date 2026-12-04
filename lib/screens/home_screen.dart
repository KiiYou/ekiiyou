import 'package:flutter/material.dart';

import '../models/vocabulary_word.dart';
import '../state/vocabulary_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/add_edit_word_sheet.dart';
import '../widgets/word_list_tile.dart';
import 'daily_review_screen.dart';
import 'word_details_screen.dart';

class HomeScreen extends StatelessWidget {
  final VocabularyController controller;
  final VoidCallback onNavigateToMyWords;
  final VoidCallback? onNavigateToSettings;

  const HomeScreen({
    super.key,
    required this.controller,
    required this.onNavigateToMyWords,
    this.onNavigateToSettings,
  });

  Future<void> _openAddWord(BuildContext context) async {
    final result = await AddEditWordSheet.show(context, controller: controller);
    if (result == null || !context.mounted) return;

    if (result.wasDuplicateOpened && result.word.id != null) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => WordDetailsScreen(
            controller: controller,
            wordId: result.word.id!,
            initialWord: result.word,
          ),
        ),
      );
      return;
    }

    final strings = controller.strings;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          strings.wordAddedToast(
            result.word.word,
            result.word.informationStatus,
            isOffline: controller.isOffline,
          ),
        ),
      ),
    );
  }

  void _openDailyReview(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => DailyReviewScreen(controller: controller),
      ),
    );
  }

  void _openWordDetails(BuildContext context, VocabularyWord word) {
    if (word.id == null) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => WordDetailsScreen(
          controller: controller,
          wordId: word.id!,
          initialWord: word,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = controller.strings;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final reviewedToday = controller.reviewedTodayCount;
    final dailyTarget = controller.settings.dailyReviewTarget;
    final progressRatio = dailyTarget > 0
        ? (reviewedToday / dailyTarget).clamp(0.0, 1.0)
        : 0.0;
    final totalWords = controller.totalWordsCount;
    final dueWords = controller.dueWordsCount;
    final recentWords = controller.recentWords;

    final String reviewButtonText;
    if (reviewedToday == 0) {
      reviewButtonText = strings.startReview;
    } else if (reviewedToday < dailyTarget) {
      reviewButtonText = strings.continueReview;
    } else {
      reviewButtonText = strings.reviewMoreWords;
    }

    return RefreshIndicator(
      onRefresh: controller.refreshWords,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          // 1. Greeting header
          Text(
            strings.greeting(DateTime.now().hour),
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            strings.homeSubtitle,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 18),

          // 2. Today's review hero card
          _TodayReviewCard(
            title: strings.todayReviewTitle,
            progressText: strings.reviewProgressText(
              reviewedToday,
              dailyTarget,
            ),
            dueLabel: dueWords > 0 ? strings.dueWordsBadge(dueWords) : null,
            progress: progressRatio,
            buttonLabel: totalWords == 0
                ? strings.addNewWord
                : reviewButtonText,
            buttonIcon: totalWords == 0
                ? Icons.add_rounded
                : Icons.play_arrow_rounded,
            onPressed: totalWords == 0
                ? () => _openAddWord(context)
                : () => _openDailyReview(context),
            buttonKey: const Key('home_start_review_button'),
          ),

          const SizedBox(height: 12),

          // 3. Quick stats
          Row(
            children: [
              Expanded(
                child: _MiniStatCard(
                  icon: Icons.collections_bookmark_rounded,
                  label: strings.savedWordsShort,
                  value: '$totalWords',
                  onTap: onNavigateToMyWords,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _MiniStatCard(
                  icon: Icons.pending_actions_rounded,
                  label: strings.dueWordsShort,
                  value: '$dueWords',
                  tint: dueWords > 0
                      ? AppTheme.accentAmber
                      : colorScheme.onSurfaceVariant,
                  onTap: totalWords == 0
                      ? () => _openAddWord(context)
                      : () => _openDailyReview(context),
                ),
              ),
            ],
          ),

          if (controller.pendingWordsCount > 0) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: AppTheme.accentAmber.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.cloud_sync_rounded,
                    size: 16,
                    color: Color(0xFFB45309),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${controller.pendingWordsCount} ${strings.pendingSyncWords}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFFB45309),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 12),

          // 4. Prominent add-word action
          _GradientActionButton(
            key: const Key('home_add_word_button'),
            label: strings.addNewWord,
            icon: Icons.add_rounded,
            onPressed: () => _openAddWord(context),
          ),

          const SizedBox(height: 26),

          // 5. Recently added words
          Row(
            children: [
              Expanded(
                child: Text(
                  strings.recentlyAddedWords,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.2,
                  ),
                ),
              ),
              if (totalWords > 0)
                TextButton(
                  onPressed: onNavigateToMyWords,
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    minimumSize: const Size(0, 32),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Text(strings.viewAll),
                ),
            ],
          ),
          const SizedBox(height: 8),

          if (recentWords.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(26),
                child: Column(
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: colorScheme.primary.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.menu_book_rounded,
                        size: 28,
                        color: colorScheme.primary,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      strings.noWordsYetTitle,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      strings.noWordsYetSubtitle,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            ...recentWords.map(
              (word) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: WordListTile(
                  word: word,
                  strings: strings,
                  isEnriching: controller.isEnriching(word.id),
                  onTap: () => _openWordDetails(context, word),
                  onPlayAudio: () => controller.playPronunciation(word),
                ),
              ),
            ),

          const SizedBox(height: 14),

          // 6. Floating bubble & home widgets shortcut
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: AppTheme.brandPurple.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.bubble_chart_rounded,
                          color: AppTheme.brandPurple,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              strings.smartFloatingAndWidgetsSection,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              strings.floatingBubbleSubtitle,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                                height: 1.4,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.tonalIcon(
                          onPressed: () async {
                            final ok = await controller.showFloatingPopupNow();
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  ok
                                      ? strings.floatingPopupShownToast
                                      : strings.overlayPermissionNeededMessage,
                                ),
                              ),
                            );
                          },
                          style: FilledButton.styleFrom(
                            minimumSize: const Size(0, 44),
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                          ),
                          icon: const Icon(Icons.chat_bubble_rounded, size: 17),
                          label: Text(
                            strings.testFloatingPopupNow,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                      if (onNavigateToSettings != null) ...[
                        const SizedBox(width: 8),
                        OutlinedButton.icon(
                          onPressed: onNavigateToSettings,
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(0, 44),
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                          ),
                          icon: const Icon(Icons.widgets_rounded, size: 17),
                          label: Text(
                            strings.pinWidgetButton,
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Hero card that shows today's review progress in a circular ring.
class _TodayReviewCard extends StatelessWidget {
  final String title;
  final String progressText;
  final String? dueLabel;
  final double progress;
  final String buttonLabel;
  final IconData buttonIcon;
  final VoidCallback onPressed;
  final Key? buttonKey;

  const _TodayReviewCard({
    required this.title,
    required this.progressText,
    required this.dueLabel,
    required this.progress,
    required this.buttonLabel,
    required this.buttonIcon,
    required this.onPressed,
    this.buttonKey,
  });

  @override
  Widget build(BuildContext context) {
    final percent = (progress * 100).round();

    return Container(
      decoration: BoxDecoration(
        gradient: AppTheme.brandGradient,
        borderRadius: BorderRadius.circular(24),
        boxShadow: AppTheme.brandGlow(),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _ProgressRing(value: progress, label: '$percent%'),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.style_rounded,
                          color: Colors.white,
                          size: 18,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            title,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 15.5,
                              fontWeight: FontWeight.w700,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      progressText,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.92),
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        height: 1.35,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (dueLabel != null) ...[
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          dueLabel!,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            key: buttonKey,
            onPressed: onPressed,
            style: FilledButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: AppTheme.primaryColor,
              minimumSize: const Size.fromHeight(50),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            icon: Icon(buttonIcon, size: 20),
            label: Text(
              buttonLabel,
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 15.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgressRing extends StatelessWidget {
  final double value;
  final String label;

  const _ProgressRing({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 68,
      height: 68,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: 68,
            height: 68,
            child: CircularProgressIndicator(
              value: value,
              strokeWidth: 6,
              strokeCap: StrokeCap.round,
              backgroundColor: Colors.white.withValues(alpha: 0.22),
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
            ),
          ),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniStatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? tint;
  final VoidCallback onTap;

  const _MiniStatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
    this.tint,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final accent = tint ?? colorScheme.primary;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 19, color: accent),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      value,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        height: 1.1,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      label,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Full-width brand-gradient action button (the primary "add word" entry point).
class _GradientActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onPressed;

  const _GradientActionButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 54,
      decoration: BoxDecoration(
        gradient: AppTheme.brandGradient,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppTheme.brandGlow(opacity: 0.2),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onPressed,
          child: Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, color: Colors.white, size: 20),
                const SizedBox(width: 8),
                Text(
                  label,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.1,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
