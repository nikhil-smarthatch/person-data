import 'package:flutter/material.dart';
import '../models/interaction.dart';
import '../models/person.dart';
import '../utils/colors.dart';
import '../utils/helpers.dart';

class InteractionTile extends StatelessWidget {
  final Interaction interaction;
  final Person? person;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;
  final bool showPerson;

  const InteractionTile({
    super.key,
    required this.interaction,
    this.person,
    this.onTap,
    this.onDelete,
    this.showPerson = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final iconData = _getIconForType(interaction.type);
    final iconColor = _getColorForType(interaction.type);

    return Card(
      elevation: 1,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  iconData,
                  color: iconColor,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            interaction.type.displayName,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Text(
                          Helpers.formatRelativeDate(interaction.date),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: isDark ? Colors.grey[500] : Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                    if (showPerson && person != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        'with ${person!.name}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                    if (interaction.notes != null && interaction.notes!.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        interaction.notes!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: isDark ? Colors.grey[400] : Colors.grey[600],
                        ),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    const SizedBox(height: 4),
                    Text(
                      Helpers.formatDateTime(interaction.date),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: isDark ? Colors.grey[500] : Colors.grey[600],
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              if (onDelete != null)
                IconButton(
                  onPressed: onDelete,
                  icon: const Icon(Icons.delete_outline, size: 18),
                  color: Colors.grey,
                ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _getIconForType(InteractionType type) {
    switch (type) {
      case InteractionType.call:
        return Icons.phone;
      case InteractionType.meeting:
        return Icons.event;
      case InteractionType.email:
        return Icons.email;
      case InteractionType.message:
        return Icons.message;
      case InteractionType.other:
        return Icons.notes;
    }
  }

  Color _getColorForType(InteractionType type) {
    switch (type) {
      case InteractionType.call:
        return AppColors.primary;
      case InteractionType.meeting:
        return AppColors.mentor;
      case InteractionType.email:
        return AppColors.friend;
      case InteractionType.message:
        return AppColors.success;
      case InteractionType.other:
        return AppColors.acquaintance;
    }
  }
}
