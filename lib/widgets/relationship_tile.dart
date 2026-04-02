import 'package:flutter/material.dart';
import '../models/relationship.dart';
import '../models/person.dart';
import '../utils/colors.dart';
import 'avatar_widget.dart';

class RelationshipTile extends StatelessWidget {
  final Relationship relationship;
  final Person relatedPerson;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;

  const RelationshipTile({
    super.key,
    required this.relationship,
    required this.relatedPerson,
    this.onTap,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final relationshipColor = _getRelationshipColor(relationship.type);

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
            children: [
              AvatarWidget(
                person: relatedPerson,
                radius: 24,
                heroTag: 'relationship_avatar_${relatedPerson.id}',
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      relatedPerson.name,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: relationshipColor.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        relationship.type.displayName,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: relationshipColor,
                        ),
                      ),
                    ),
                    if (relationship.notes != null && relationship.notes!.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        relationship.notes!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: isDark ? Colors.grey[400] : Colors.grey[600],
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
              if (onDelete != null)
                IconButton(
                  onPressed: onDelete,
                  icon: const Icon(Icons.close, size: 18),
                  color: Colors.grey,
                )
              else
                Icon(
                  Icons.chevron_right,
                  color: isDark ? Colors.grey[600] : Colors.grey[400],
                ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getRelationshipColor(RelationshipType type) {
    switch (type) {
      case RelationshipType.friend:
        return AppColors.friend;
      case RelationshipType.family:
        return AppColors.family;
      case RelationshipType.colleague:
        return AppColors.colleague;
      case RelationshipType.mentor:
        return AppColors.mentor;
      case RelationshipType.client:
        return AppColors.client;
      case RelationshipType.boss:
        return AppColors.boss;
      case RelationshipType.partner:
        return AppColors.partner;
      case RelationshipType.acquaintance:
        return AppColors.acquaintance;
      case RelationshipType.other:
        return AppColors.other;
    }
  }
}
