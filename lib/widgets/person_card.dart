import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import '../models/person.dart';
import '../utils/colors.dart';
import '../utils/helpers.dart';
import 'avatar_widget.dart';
import 'tag_chip.dart';

class PersonCard extends StatelessWidget {
  final Person person;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;
  final VoidCallback? onEdit;
  final bool showTags;
  final bool slidable;

  const PersonCard({
    super.key,
    required this.person,
    this.onTap,
    this.onDelete,
    this.onEdit,
    this.showTags = true,
    this.slidable = true,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    Widget card = Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              AvatarWidget(
                person: person,
                radius: 28,
                heroTag: 'person_avatar_${person.id}',
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      person.name,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    if (person.role != null || person.company != null)
                      Text(
                        '${person.role ?? ''}${person.role != null && person.company != null ? ' at ' : ''}${person.company ?? ''}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: isDark ? Colors.grey[400] : Colors.grey[600],
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    if (showTags && person.tags.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Wrap(
                        children: person.tags.take(3).map((tag) {
                          return TagChip(label: tag);
                        }).toList(),
                      ),
                    ],
                    if (person.hasBirthdaySoon) ...[
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Icon(
                            Icons.cake,
                            size: 14,
                            color: AppColors.warning,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Birthday in ${Helpers.daysUntilBirthday(person.birthday)} days',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.warning,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right,
                color: isDark ? Colors.grey[600] : Colors.grey[400],
              ),
            ],
          ),
        ),
      ),
    );

    if (slidable && (onDelete != null || onEdit != null)) {
      return Slidable(
        key: ValueKey(person.id),
        endActionPane: ActionPane(
          motion: const ScrollMotion(),
          extentRatio: onDelete != null && onEdit != null ? 0.4 : 0.2,
          children: [
            if (onEdit != null)
              SlidableAction(
                onPressed: (_) => onEdit!(),
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                icon: Icons.edit,
                label: 'Edit',
                borderRadius: const BorderRadius.horizontal(
                  left: Radius.circular(12),
                ),
              ),
            if (onDelete != null)
              SlidableAction(
                onPressed: (_) => onDelete!(),
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                icon: Icons.delete,
                label: 'Delete',
                borderRadius: const BorderRadius.horizontal(
                  right: Radius.circular(12),
                ),
              ),
          ],
        ),
        child: card,
      );
    }

    return card;
  }
}
