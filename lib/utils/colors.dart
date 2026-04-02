import 'package:flutter/material.dart';

class AppColors {
  // Primary Color (Deep Teal)
  static const Color primary = Color(0xFF1D9E75);
  static const Color primaryLight = Color(0xFF4DB896);
  static const Color primaryDark = Color(0xFF147A5A);
  
  // Background Colors
  static const Color backgroundLight = Color(0xFFF8FAFB);
  static const Color backgroundDark = Color(0xFF121212);
  static const Color surfaceLight = Colors.white;
  static const Color surfaceDark = Color(0xFF1E1E1E);
  
  // Text Colors
  static const Color textPrimaryLight = Color(0xFF1A1A1A);
  static const Color textSecondaryLight = Color(0xFF6B7280);
  static const Color textPrimaryDark = Color(0xFFF3F4F6);
  static const Color textSecondaryDark = Color(0xFF9CA3AF);
  
  // Accent Colors for Relationship Types
  static const Color friend = Color(0xFF3B82F6);
  static const Color family = Color(0xFFEF4444);
  static const Color colleague = Color(0xFFF59E0B);
  static const Color mentor = Color(0xFF8B5CF6);
  static const Color client = Color(0xFF10B981);
  static const Color boss = Color(0xFFF97316);
  static const Color partner = Color(0xFFEC4899);
  static const Color acquaintance = Color(0xFF6B7280);
  static const Color other = Color(0xFF14B8A6);
  
  // Status Colors
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);
  static const Color info = Color(0xFF3B82F6);
  
  // Group Colors
  static const List<Color> groupColors = [
    Color(0xFF1D9E75), // Teal
    Color(0xFF3B82F6), // Blue
    Color(0xFF8B5CF6), // Purple
    Color(0xFFEC4899), // Pink
    Color(0xFFEF4444), // Red
    Color(0xFFF59E0B), // Orange
    Color(0xFF10B981), // Green
    Color(0xFF06B6D4), // Cyan
    Color(0xFF6366F1), // Indigo
    Color(0xFF84CC16), // Lime
  ];
  
  static Color getRelationshipColor(String type) {
    switch (type.toLowerCase()) {
      case 'friend':
        return friend;
      case 'family':
        return family;
      case 'colleague':
        return colleague;
      case 'mentor':
        return mentor;
      case 'client':
        return client;
      case 'boss':
        return boss;
      case 'partner':
        return partner;
      case 'acquaintance':
        return acquaintance;
      default:
        return other;
    }
  }
  
  static Color getGroupColor(int index) {
    return groupColors[index % groupColors.length];
  }
}
