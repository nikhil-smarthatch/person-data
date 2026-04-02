import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../db/database_helper.dart';
import '../models/person.dart';
import '../models/relationship.dart';
import '../models/interaction.dart';
import '../models/group.dart';

class PeopleProvider extends ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper.instance;
  
  List<Person> _people = [];
  List<Relationship> _relationships = [];
  List<Interaction> _interactions = [];
  List<Group> _groups = [];
  
  String _searchQuery = '';
  String? _selectedTag;
  String? _selectedGroupId;
  String? _selectedLocation;
  RelationshipType? _selectedRelationshipType;
  SortOption _sortOption = SortOption.nameAsc;

  // Getters
  List<Person> get people => _filterAndSortPeople();
  List<Person> get allPeople => _people;
  List<Relationship> get relationships => _relationships;
  List<Interaction> get interactions => _interactions;
  List<Group> get groups => _groups;
  
  String get searchQuery => _searchQuery;
  String? get selectedTag => _selectedTag;
  String? get selectedGroupId => _selectedGroupId;
  String? get selectedLocation => _selectedLocation;
  RelationshipType? get selectedRelationshipType => _selectedRelationshipType;
  SortOption get sortOption => _sortOption;

  // Get unique tags from all people
  List<String> get allTags {
    final Set<String> tags = {};
    for (final person in _people) {
      tags.addAll(person.tags);
    }
    return tags.toList()..sort();
  }

  // Get unique locations
  List<String> get allLocations {
    final Set<String> locations = {};
    for (final person in _people) {
      if (person.location != null && person.location!.isNotEmpty) {
        locations.add(person.location!);
      }
    }
    return locations.toList()..sort();
  }

  // Get groups for a person
  List<Group> getGroupsForPerson(String personId) {
    return _groups.where((g) => g.memberIds.contains(personId)).toList();
  }

  // Initialize
  Future<void> loadData() async {
    await Future.wait([
      _loadPeople(),
      _loadRelationships(),
      _loadInteractions(),
      _loadGroups(),
    ]);
    notifyListeners();
  }

  Future<void> _loadPeople() async {
    _people = await _db.getAllPeople();
  }

  Future<void> _loadRelationships() async {
    _relationships = await _db.getAllRelationships();
  }

  Future<void> _loadInteractions() async {
    _interactions = await _db.getAllInteractions();
  }

  Future<void> _loadGroups() async {
    _groups = await _db.getAllGroups();
  }

  // Filter and sort
  List<Person> _filterAndSortPeople() {
    var filtered = _people;

    // Search filter
    if (_searchQuery.isNotEmpty) {
      final query = _searchQuery.toLowerCase();
      filtered = filtered.where((p) {
        return p.name.toLowerCase().contains(query) ||
            (p.company?.toLowerCase().contains(query) ?? false) ||
            (p.role?.toLowerCase().contains(query) ?? false) ||
            p.tags.any((t) => t.toLowerCase().contains(query)) ||
            (p.notes?.toLowerCase().contains(query) ?? false);
      }).toList();
    }

    // Tag filter
    if (_selectedTag != null) {
      filtered = filtered.where((p) => p.tags.contains(_selectedTag)).toList();
    }

    // Group filter
    if (_selectedGroupId != null) {
      final group = _groups.firstWhere((g) => g.id == _selectedGroupId);
      filtered = filtered.where((p) => group.memberIds.contains(p.id)).toList();
    }

    // Location filter
    if (_selectedLocation != null) {
      filtered = filtered.where((p) => p.location == _selectedLocation).toList();
    }

    // Relationship type filter
    if (_selectedRelationshipType != null) {
      final relatedIds = _relationships
          .where((r) => r.type == _selectedRelationshipType)
          .map((r) => r.toPersonId)
          .toSet();
      filtered = filtered.where((p) => relatedIds.contains(p.id)).toList();
    }

    // Sort
    switch (_sortOption) {
      case SortOption.nameAsc:
        filtered.sort((a, b) => a.name.compareTo(b.name));
        break;
      case SortOption.nameDesc:
        filtered.sort((a, b) => b.name.compareTo(a.name));
        break;
      case SortOption.dateAddedNewest:
        filtered.sort((a, b) => b.dateAdded.compareTo(a.dateAdded));
        break;
      case SortOption.dateAddedOldest:
        filtered.sort((a, b) => a.dateAdded.compareTo(b.dateAdded));
        break;
      case SortOption.lastContacted:
        filtered.sort((a, b) {
          if (a.lastContacted == null && b.lastContacted == null) return 0;
          if (a.lastContacted == null) return 1;
          if (b.lastContacted == null) return -1;
          return b.lastContacted!.compareTo(a.lastContacted!);
        });
        break;
      case SortOption.birthdayUpcoming:
        filtered.sort((a, b) {
          if (a.birthday == null && b.birthday == null) return 0;
          if (a.birthday == null) return 1;
          if (b.birthday == null) return -1;
          
          final now = DateTime.now();
          final aNext = DateTime(now.year, a.birthday!.month, a.birthday!.day);
          final bNext = DateTime(now.year, b.birthday!.month, b.birthday!.day);
          
          var aDiff = aNext.difference(now).inDays;
          var bDiff = bNext.difference(now).inDays;
          
          if (aDiff < 0) aDiff += 365;
          if (bDiff < 0) bDiff += 365;
          
          return aDiff.compareTo(bDiff);
        });
        break;
    }

    return filtered;
  }

  // Search and Filter Methods
  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setTagFilter(String? tag) {
    _selectedTag = tag;
    notifyListeners();
  }

  void setGroupFilter(String? groupId) {
    _selectedGroupId = groupId;
    notifyListeners();
  }

  void setLocationFilter(String? location) {
    _selectedLocation = location;
    notifyListeners();
  }

  void setRelationshipTypeFilter(RelationshipType? type) {
    _selectedRelationshipType = type;
    notifyListeners();
  }

  void setSortOption(SortOption option) {
    _sortOption = option;
    notifyListeners();
  }

  void clearFilters() {
    _searchQuery = '';
    _selectedTag = null;
    _selectedGroupId = null;
    _selectedLocation = null;
    _selectedRelationshipType = null;
    _sortOption = SortOption.nameAsc;
    notifyListeners();
  }

  // Person CRUD
  Future<void> addPerson(Person person) async {
    await _db.insertPerson(person);
    await _loadPeople();
    notifyListeners();
  }

  Future<void> updatePerson(Person person) async {
    await _db.updatePerson(person);
    await _loadPeople();
    notifyListeners();
  }

  Future<void> deletePerson(String id) async {
    await _db.deletePerson(id);
    await _loadPeople();
    await _loadRelationships();
    await _loadInteractions();
    notifyListeners();
  }

  Future<Person?> getPerson(String id) async {
    return await _db.getPerson(id);
  }

  // Relationship CRUD
  Future<void> addRelationship({
    required String personAId,
    required String personBId,
    required RelationshipType type,
    String? notes,
  }) async {
    await _db.createBidirectionalRelationship(
      personAId: personAId,
      personBId: personBId,
      type: type,
      notes: notes,
    );
    await _loadRelationships();
    notifyListeners();
  }

  Future<void> deleteRelationship(String personAId, String personBId) async {
    await _db.deleteBidirectionalRelationship(
      personAId: personAId,
      personBId: personBId,
    );
    await _loadRelationships();
    notifyListeners();
  }

  Future<void> updateRelationship({
    required String personAId,
    required String personBId,
    required RelationshipType newType,
    String? notes,
  }) async {
    await _db.updateBidirectionalRelationship(
      personAId: personAId,
      personBId: personBId,
      newType: newType,
      notes: notes,
    );
    await _loadRelationships();
    notifyListeners();
  }

  List<Relationship> getRelationshipsForPerson(String personId) {
    return _relationships.where((r) => r.fromPersonId == personId).toList();
  }

  Relationship? getRelationshipBetween(String personAId, String personBId) {
    try {
      return _relationships.firstWhere(
        (r) => r.fromPersonId == personAId && r.toPersonId == personBId,
      );
    } catch (e) {
      return null;
    }
  }

  // Interaction CRUD
  Future<void> addInteraction(Interaction interaction) async {
    await _db.insertInteraction(interaction);
    await _loadInteractions();
    await _loadPeople(); // To update lastContacted
    notifyListeners();
  }

  Future<void> updateInteraction(Interaction interaction) async {
    await _db.updateInteraction(interaction);
    await _loadInteractions();
    notifyListeners();
  }

  Future<void> deleteInteraction(String id) async {
    await _db.deleteInteraction(id);
    await _loadInteractions();
    notifyListeners();
  }

  List<Interaction> getInteractionsForPerson(String personId) {
    return _interactions.where((i) => i.personId == personId).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  // Group CRUD
  Future<void> addGroup(Group group) async {
    await _db.insertGroup(group);
    await _loadGroups();
    notifyListeners();
  }

  Future<void> updateGroup(Group group) async {
    await _db.updateGroup(group);
    await _loadGroups();
    notifyListeners();
  }

  Future<void> deleteGroup(String id) async {
    await _db.deleteGroup(id);
    await _loadGroups();
    notifyListeners();
  }

  Future<void> addPersonToGroup(String personId, String groupId) async {
    final group = _groups.firstWhere((g) => g.id == groupId);
    if (!group.memberIds.contains(personId)) {
      group.memberIds.add(personId);
      await _db.updateGroup(group);
      await _loadGroups();
      notifyListeners();
    }
  }

  Future<void> removePersonFromGroup(String personId, String groupId) async {
    final group = _groups.firstWhere((g) => g.id == groupId);
    group.memberIds.remove(personId);
    await _db.updateGroup(group);
    await _loadGroups();
    notifyListeners();
  }

  // Import/Export
  Future<void> exportToJson() async {
    final data = await _db.exportAllData();
    final jsonString = const JsonEncoder.withIndent('  ').convert(data);
    
    final directory = await getApplicationDocumentsDirectory();
    final file = File('${directory.path}/peoplemap_export.json');
    await file.writeAsString(jsonString);
    
    await Share.shareXFiles(
      [XFile(file.path)],
      text: 'PeopleMap Export',
    );
  }

  Future<void> importFromJson(String jsonString) async {
    final data = jsonDecode(jsonString) as Map<String, dynamic>;
    await _db.importAllData(data);
    await loadData();
  }

  Future<String> getExportJson() async {
    final data = await _db.exportAllData();
    return const JsonEncoder.withIndent('  ').convert(data);
  }

  // Share person profile
  Future<void> sharePersonProfile(Person person) async {
    final buffer = StringBuffer();
    buffer.writeln('👤 ${person.name}');
    if (person.role != null) buffer.writeln('💼 ${person.role}');
    if (person.company != null) buffer.writeln('🏢 ${person.company}');
    if (person.email != null) buffer.writeln('📧 ${person.email}');
    if (person.phone != null) buffer.writeln('📱 ${person.phone}');
    if (person.location != null) buffer.writeln('📍 ${person.location}');
    if (person.tags.isNotEmpty) buffer.writeln('🏷️ ${person.tags.join(', ')}');
    
    await Share.share(buffer.toString(), subject: '${person.name} - Contact Info');
  }
}

enum SortOption {
  nameAsc,
  nameDesc,
  dateAddedNewest,
  dateAddedOldest,
  lastContacted,
  birthdayUpcoming,
}

extension SortOptionExtension on SortOption {
  String get displayName {
    switch (this) {
      case SortOption.nameAsc:
        return 'Name (A-Z)';
      case SortOption.nameDesc:
        return 'Name (Z-A)';
      case SortOption.dateAddedNewest:
        return 'Date Added (Newest)';
      case SortOption.dateAddedOldest:
        return 'Date Added (Oldest)';
      case SortOption.lastContacted:
        return 'Last Contacted';
      case SortOption.birthdayUpcoming:
        return 'Birthday (Upcoming)';
    }
  }
}
