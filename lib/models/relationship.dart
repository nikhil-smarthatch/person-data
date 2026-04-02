enum RelationshipType {
  friend,
  family,
  colleague,
  mentor,
  client,
  boss,
  partner,
  acquaintance,
  other,
}

extension RelationshipTypeExtension on RelationshipType {
  String get displayName {
    switch (this) {
      case RelationshipType.friend:
        return 'Friend';
      case RelationshipType.family:
        return 'Family';
      case RelationshipType.colleague:
        return 'Colleague';
      case RelationshipType.mentor:
        return 'Mentor';
      case RelationshipType.client:
        return 'Client';
      case RelationshipType.boss:
        return 'Boss';
      case RelationshipType.partner:
        return 'Partner';
      case RelationshipType.acquaintance:
        return 'Acquaintance';
      case RelationshipType.other:
        return 'Other';
    }
  }

  String get storageValue {
    return name;
  }

  static RelationshipType fromString(String value) {
    return RelationshipType.values.firstWhere(
      (type) => type.name == value,
      orElse: () => RelationshipType.other,
    );
  }
}

class Relationship {
  final String id;
  final String fromPersonId;
  final String toPersonId;
  final RelationshipType type;
  String? notes;
  final DateTime createdAt;

  Relationship({
    required this.id,
    required this.fromPersonId,
    required this.toPersonId,
    required this.type,
    this.notes,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'fromPersonId': fromPersonId,
      'toPersonId': toPersonId,
      'type': type.storageValue,
      'notes': notes,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Relationship.fromMap(Map<String, dynamic> map) {
    return Relationship(
      id: map['id'] as String,
      fromPersonId: map['fromPersonId'] as String,
      toPersonId: map['toPersonId'] as String,
      type: RelationshipTypeExtension.fromString(map['type'] as String),
      notes: map['notes'] as String?,
      createdAt: DateTime.parse(map['createdAt'] as String),
    );
  }

  Relationship copyWith({
    String? id,
    String? fromPersonId,
    String? toPersonId,
    RelationshipType? type,
    String? notes,
    DateTime? createdAt,
  }) {
    return Relationship(
      id: id ?? this.id,
      fromPersonId: fromPersonId ?? this.fromPersonId,
      toPersonId: toPersonId ?? this.toPersonId,
      type: type ?? this.type,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  String toString() {
    return 'Relationship(from: $fromPersonId, to: $toPersonId, type: ${type.displayName})';
  }
}
