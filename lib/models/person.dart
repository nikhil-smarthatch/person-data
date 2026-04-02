import 'dart:convert';

class Person {
  final String id;
  String name;
  String? photoPath;
  String? role;
  String? company;
  String? email;
  String? phone;
  String? location;
  DateTime? birthday;
  List<String> tags;
  String? notes;
  Map<String, dynamic> customFields;
  final DateTime dateAdded;
  DateTime? lastContacted;

  Person({
    required this.id,
    required this.name,
    this.photoPath,
    this.role,
    this.company,
    this.email,
    this.phone,
    this.location,
    this.birthday,
    this.tags = const [],
    this.notes,
    this.customFields = const {},
    required this.dateAdded,
    this.lastContacted,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'photoPath': photoPath,
      'role': role,
      'company': company,
      'email': email,
      'phone': phone,
      'location': location,
      'birthday': birthday?.toIso8601String(),
      'tags': jsonEncode(tags),
      'notes': notes,
      'customFields': jsonEncode(customFields),
      'dateAdded': dateAdded.toIso8601String(),
      'lastContacted': lastContacted?.toIso8601String(),
    };
  }

  factory Person.fromMap(Map<String, dynamic> map) {
    return Person(
      id: map['id'] as String,
      name: map['name'] as String,
      photoPath: map['photoPath'] as String?,
      role: map['role'] as String?,
      company: map['company'] as String?,
      email: map['email'] as String?,
      phone: map['phone'] as String?,
      location: map['location'] as String?,
      birthday: map['birthday'] != null 
          ? DateTime.parse(map['birthday'] as String) 
          : null,
      tags: map['tags'] != null 
          ? List<String>.from(jsonDecode(map['tags'] as String)) 
          : [],
      notes: map['notes'] as String?,
      customFields: map['customFields'] != null 
          ? Map<String, dynamic>.from(jsonDecode(map['customFields'] as String)) 
          : {},
      dateAdded: DateTime.parse(map['dateAdded'] as String),
      lastContacted: map['lastContacted'] != null 
          ? DateTime.parse(map['lastContacted'] as String) 
          : null,
    );
  }

  Person copyWith({
    String? id,
    String? name,
    String? photoPath,
    String? role,
    String? company,
    String? email,
    String? phone,
    String? location,
    DateTime? birthday,
    List<String>? tags,
    String? notes,
    Map<String, dynamic>? customFields,
    DateTime? dateAdded,
    DateTime? lastContacted,
  }) {
    return Person(
      id: id ?? this.id,
      name: name ?? this.name,
      photoPath: photoPath ?? this.photoPath,
      role: role ?? this.role,
      company: company ?? this.company,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      location: location ?? this.location,
      birthday: birthday ?? this.birthday,
      tags: tags ?? this.tags,
      notes: notes ?? this.notes,
      customFields: customFields ?? this.customFields,
      dateAdded: dateAdded ?? this.dateAdded,
      lastContacted: lastContacted ?? this.lastContacted,
    );
  }

  String get initials {
    final nameParts = name.trim().split(' ');
    if (nameParts.length >= 2) {
      return '${nameParts.first[0]}${nameParts.last[0]}'.toUpperCase();
    }
    return name.isNotEmpty ? name[0].toUpperCase() : '?';
  }

  int? get age {
    if (birthday == null) return null;
    final now = DateTime.now();
    int age = now.year - birthday!.year;
    if (now.month < birthday!.month || 
        (now.month == birthday!.month && now.day < birthday!.day)) {
      age--;
    }
    return age;
  }

  bool get hasBirthdaySoon {
    if (birthday == null) return false;
    final now = DateTime.now();
    final thisYearBirthday = DateTime(now.year, birthday!.month, birthday!.day);
    final daysUntil = thisYearBirthday.difference(now).inDays;
    return daysUntil >= 0 && daysUntil <= 30;
  }

  @override
  String toString() {
    return 'Person(id: $id, name: $name, role: $role, company: $company)';
  }
}
