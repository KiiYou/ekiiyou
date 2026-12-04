import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../models/vocabulary_word.dart';
import '../theme/app_theme.dart';

class WordListTile extends StatelessWidget {
  final VocabularyWord word;
  final AppStrings strings;
  final VoidCallback onTap;
  final VoidCallback onPlayAudio;
  final bool isEnriching;

  const WordListTile({
    super.key,
    required this.word,
    required this.strings,
    required this.onTap,
    required this.onPlayAudio,
    this.isEnriching = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final hasArabic =
        word.arabicMeaning != null && word.arabicMeaning!.trim().isNotEmpty;
    final hasPhonetic =
        word.phonetic != null && word.phonetic!.trim().isNotEmpty;
    final hasPartOfSpeech =
        word.partOfSpeech != null && word.partOfSpeech!.trim().isNotEmpty;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(12, 12, 14, 12),
          child: Row(
            children: [
              // Pronunciation button
              Material(
                color: colorScheme.primary.withValues(alpha: 0.1),
                shape: const CircleBorder(),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: onPlayAudio,
                  child: Tooltip(
                    message: strings.listenPronunciation,
                    child: SizedBox(
                      width: 40,
                      height: 40,
                      child: Icon(
                        Icons.volume_up_rounded,
                        size: 20,
                        color: colorScheme.primary,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Line 1: English word + phonetic + part of speech
                    Row(
                      children: [
                        Flexible(
                          flex: 5,
                          child: LtrText(
                            word.word,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              fontSize: 17,
                              letterSpacing: -0.2,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (hasPhonetic) ...[
                          const SizedBox(width: 8),
                          Flexible(
                            flex: 4,
                            child: LtrText(
                              word.phonetic!,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                                fontSize: 11.5,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                        if (hasPartOfSpeech) ...[
                          const SizedBox(width: 8),
                          _PartOfSpeechChip(label: word.partOfSpeech!),
                        ],
                      ],
                    ),
                    const SizedBox(height: 5),
                    // Line 2: Arabic meaning (RTL) or English definition
                    if (hasArabic)
                      RtlText(
                        word.arabicMeaning!,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w600,
                          color: colorScheme.onSurface.withValues(alpha: 0.86),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      )
                    else if (word.englishDefinition != null &&
                        word.englishDefinition!.trim().isNotEmpty)
                      LtrText(
                        word.englishDefinition!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                          height: 1.3,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      )
                    else
                      _StatusBadge(
                        status: word.informationStatus,
                        strings: strings,
                        isEnriching: isEnriching,
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: colorScheme.onSurfaceVariant.withValues(alpha: 0.45),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PartOfSpeechChip extends StatelessWidget {
  final String label;

  const _PartOfSpeechChip({required this.label});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: colorScheme.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
          color: colorScheme.primary,
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final InformationStatus status;
  final AppStrings strings;
  final bool isEnriching;

  const _StatusBadge({
    required this.status,
    required this.strings,
    this.isEnriching = false,
  });

  @override
  Widget build(BuildContext context) {
    if (isEnriching) {
      final primary = Theme.of(context).colorScheme.primary;
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 12,
            height: 12,
            child: CircularProgressIndicator(strokeWidth: 1.8, color: primary),
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              strings.statusEnriching,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: primary,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      );
    }

    final isPending = status == InformationStatus.pending;
    final color = isPending ? AppTheme.accentAmber : Colors.grey;
    final label = isPending ? strings.statusPending : strings.statusUnavailable;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          isPending ? Icons.cloud_sync_outlined : Icons.info_outline_rounded,
          size: 14,
          color: color,
        ),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: color,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
