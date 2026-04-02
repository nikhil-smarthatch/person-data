import 'package:flutter/material.dart';
import '../utils/helpers.dart';

class TagChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;
  final bool isSelectable;
  final Color? color;

  const TagChip({
    super.key,
    required this.label,
    this.isSelected = false,
    this.onTap,
    this.onDelete,
    this.isSelectable = false,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    
    final chipColor = color ?? Helpers.stringToColor(label);
    final textColor = Helpers.getContrastingTextColor(chipColor);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(right: 8, bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelectable && isSelected 
              ? chipColor 
              : isSelectable 
                  ? (isDark ? Colors.grey[800] : Colors.grey[200])
                  : chipColor.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelectable && isSelected 
                ? chipColor 
                : chipColor.withValues(alpha: 0.3),
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!isSelectable)
              Container(
                width: 8,
                height: 8,
                margin: const EdgeInsets.only(right: 6),
                decoration: BoxDecoration(
                  color: chipColor,
                  shape: BoxShape.circle,
                ),
              ),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: isSelectable && isSelected 
                    ? textColor 
                    : isSelectable 
                        ? (isDark ? Colors.white70 : Colors.black87)
                        : chipColor,
              ),
            ),
            if (onDelete != null) ...[
              const SizedBox(width: 4),
              GestureDetector(
                onTap: onDelete,
                child: Icon(
                  Icons.close,
                  size: 14,
                  color: isSelectable && isSelected 
                      ? textColor 
                      : chipColor,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
