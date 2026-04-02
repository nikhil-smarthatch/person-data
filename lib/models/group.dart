import 'dart:convert';
import 'package:flutter/material.dart';

class Group {
  final String id;
  String name;
  Color color;
  List<String> memberIds;

  Group({
    required this.id,
    required this.name,
    required this.color,
    this.memberIds = const [],
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'color': color.toARGB32(),
      'memberIds': jsonEncode(memberIds),
    };
  }

  factory Group.fromMap(Map<String, dynamic> map) {
    return Group(
      id: map['id'] as String,
      name: map['name'] as String,
      color: Color(map['color'] as int),
      memberIds: map['memberIds'] != null 
          ? List<String>.from(jsonDecode(map['memberIds'] as String)) 
          : [],
    );
  }

  Group copyWith({
    String? id,
    String? name,
    Color? color,
    List<String>? memberIds,
  }) {
    return Group(
      id: id ?? this.id,
      name: name ?? this.name,
      color: color ?? this.color,
      memberIds: memberIds ?? this.memberIds,
    );
  }

  @override
  String toString() {
    return 'Group(id: $id, name: $name, members: ${memberIds.length})';
  }
}
