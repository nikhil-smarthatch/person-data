import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/person.dart';
import '../models/relationship.dart';
import '../models/interaction.dart';
import '../models/group.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('peoplemap.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE people (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        photoPath TEXT,
        role TEXT,
        company TEXT,
        email TEXT,
        phone TEXT,
        location TEXT,
        birthday TEXT,
        tags TEXT,
        notes TEXT,
        customFields TEXT,
        dateAdded TEXT NOT NULL,
        lastContacted TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE relationships (
        id TEXT PRIMARY KEY,
        fromPersonId TEXT NOT NULL,
        toPersonId TEXT NOT NULL,
        type TEXT NOT NULL,
        notes TEXT,
        createdAt TEXT NOT NULL,
        FOREIGN KEY (fromPersonId) REFERENCES people (id) ON DELETE CASCADE,
        FOREIGN KEY (toPersonId) REFERENCES people (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE INDEX idx_relationships_from ON relationships(fromPersonId)
    ''');
    await db.execute('''
      CREATE INDEX idx_relationships_to ON relationships(toPersonId)
    ''');

    await db.execute('''
      CREATE TABLE interactions (
        id TEXT PRIMARY KEY,
        personId TEXT NOT NULL,
        type TEXT NOT NULL,
        notes TEXT,
        date TEXT NOT NULL,
        FOREIGN KEY (personId) REFERENCES people (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE INDEX idx_interactions_person ON interactions(personId)
    ''');
    await db.execute('''
      CREATE INDEX idx_interactions_date ON interactions(date)
    ''');

    await db.execute('''
      CREATE TABLE groups_table (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        color INTEGER NOT NULL,
        memberIds TEXT
      )
    ''');
  }

  // Person CRUD Operations
  Future<String> insertPerson(Person person) async {
    final db = await database;
    await db.insert('people', person.toMap());
    return person.id;
  }

  Future<List<Person>> getAllPeople() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('people');
    return List.generate(maps.length, (i) => Person.fromMap(maps[i]));
  }

  Future<Person?> getPerson(String id) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'people',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) {
      return Person.fromMap(maps.first);
    }
    return null;
  }

  Future<void> updatePerson(Person person) async {
    final db = await database;
    await db.update(
      'people',
      person.toMap(),
      where: 'id = ?',
      whereArgs: [person.id],
    );
  }

  Future<void> deletePerson(String id) async {
    final db = await database;
    await db.delete(
      'people',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> updateLastContacted(String personId, DateTime date) async {
    final db = await database;
    await db.update(
      'people',
      {'lastContacted': date.toIso8601String()},
      where: 'id = ?',
      whereArgs: [personId],
    );
  }

  // Search and Filter
  Future<List<Person>> searchPeople(String query) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.rawQuery('''
      SELECT * FROM people 
      WHERE name LIKE ? 
         OR company LIKE ? 
         OR role LIKE ? 
         OR tags LIKE ? 
         OR notes LIKE ?
    ''', ['%$query%', '%$query%', '%$query%', '%$query%', '%$query%']);
    return List.generate(maps.length, (i) => Person.fromMap(maps[i]));
  }

  Future<List<Person>> filterByTag(String tag) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.rawQuery('''
      SELECT * FROM people WHERE tags LIKE ?
    ''', ['%$tag%']);
    return List.generate(maps.length, (i) => Person.fromMap(maps[i]));
  }

  Future<List<Person>> filterByLocation(String location) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'people',
      where: 'location LIKE ?',
      whereArgs: ['%$location%'],
    );
    return List.generate(maps.length, (i) => Person.fromMap(maps[i]));
  }

  // Relationship CRUD with Bidirectional Logic
  Future<void> createBidirectionalRelationship({
    required String personAId,
    required String personBId,
    required RelationshipType type,
    String? notes,
  }) async {
    final db = await database;
    final now = DateTime.now();
    final id1 = DateTime.now().millisecondsSinceEpoch.toString();
    final id2 = '${DateTime.now().millisecondsSinceEpoch + 1}';

    await db.transaction((txn) async {
      // A -> B
      await txn.insert('relationships', {
        'id': id1,
        'fromPersonId': personAId,
        'toPersonId': personBId,
        'type': type.storageValue,
        'notes': notes,
        'createdAt': now.toIso8601String(),
      });

      // B -> A (with same type)
      await txn.insert('relationships', {
        'id': id2,
        'fromPersonId': personBId,
        'toPersonId': personAId,
        'type': type.storageValue,
        'notes': notes,
        'createdAt': now.toIso8601String(),
      });
    });
  }

  Future<void> deleteBidirectionalRelationship({
    required String personAId,
    required String personBId,
  }) async {
    final db = await database;
    await db.delete(
      'relationships',
      where: '(fromPersonId = ? AND toPersonId = ?) OR (fromPersonId = ? AND toPersonId = ?)',
      whereArgs: [personAId, personBId, personBId, personAId],
    );
  }

  Future<void> updateBidirectionalRelationship({
    required String personAId,
    required String personBId,
    required RelationshipType newType,
    String? notes,
  }) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.update(
        'relationships',
        {'type': newType.storageValue, 'notes': notes},
        where: '(fromPersonId = ? AND toPersonId = ?) OR (fromPersonId = ? AND toPersonId = ?)',
        whereArgs: [personAId, personBId, personBId, personAId],
      );
    });
  }

  Future<List<Relationship>> getRelationshipsForPerson(String personId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'relationships',
      where: 'fromPersonId = ?',
      whereArgs: [personId],
    );
    return List.generate(maps.length, (i) => Relationship.fromMap(maps[i]));
  }

  Future<List<Relationship>> getAllRelationships() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('relationships');
    return List.generate(maps.length, (i) => Relationship.fromMap(maps[i]));
  }

  Future<Relationship?> getRelationshipBetween(String personAId, String personBId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'relationships',
      where: 'fromPersonId = ? AND toPersonId = ?',
      whereArgs: [personAId, personBId],
    );
    if (maps.isNotEmpty) {
      return Relationship.fromMap(maps.first);
    }
    return null;
  }

  // Interaction CRUD
  Future<String> insertInteraction(Interaction interaction) async {
    final db = await database;
    await db.insert('interactions', interaction.toMap());
    
    // Update last contacted
    await updateLastContacted(interaction.personId, interaction.date);
    
    return interaction.id;
  }

  Future<List<Interaction>> getInteractionsForPerson(String personId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'interactions',
      where: 'personId = ?',
      whereArgs: [personId],
      orderBy: 'date DESC',
    );
    return List.generate(maps.length, (i) => Interaction.fromMap(maps[i]));
  }

  Future<List<Interaction>> getAllInteractions() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'interactions',
      orderBy: 'date DESC',
    );
    return List.generate(maps.length, (i) => Interaction.fromMap(maps[i]));
  }

  Future<void> updateInteraction(Interaction interaction) async {
    final db = await database;
    await db.update(
      'interactions',
      interaction.toMap(),
      where: 'id = ?',
      whereArgs: [interaction.id],
    );
  }

  Future<void> deleteInteraction(String id) async {
    final db = await database;
    await db.delete(
      'interactions',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Group CRUD
  Future<String> insertGroup(Group group) async {
    final db = await database;
    await db.insert('groups_table', group.toMap());
    return group.id;
  }

  Future<List<Group>> getAllGroups() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('groups_table');
    return List.generate(maps.length, (i) => Group.fromMap(maps[i]));
  }

  Future<Group?> getGroup(String id) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'groups_table',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) {
      return Group.fromMap(maps.first);
    }
    return null;
  }

  Future<void> updateGroup(Group group) async {
    final db = await database;
    await db.update(
      'groups_table',
      group.toMap(),
      where: 'id = ?',
      whereArgs: [group.id],
    );
  }

  Future<void> deleteGroup(String id) async {
    final db = await database;
    await db.delete(
      'groups_table',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> addPersonToGroup(String personId, String groupId) async {
    final db = await database;
    final group = await getGroup(groupId);
    if (group != null) {
      final updatedMemberIds = [...group.memberIds, personId];
      await db.update(
        'groups_table',
        {'memberIds': updatedMemberIds.toString()},
        where: 'id = ?',
        whereArgs: [groupId],
      );
    }
  }

  Future<void> removePersonFromGroup(String personId, String groupId) async {
    final db = await database;
    final group = await getGroup(groupId);
    if (group != null) {
      final updatedMemberIds = group.memberIds.where((id) => id != personId).toList();
      await db.update(
        'groups_table',
        {'memberIds': updatedMemberIds.toString()},
        where: 'id = ?',
        whereArgs: [groupId],
      );
    }
  }

  // Import/Export
  Future<Map<String, dynamic>> exportAllData() async {
    final people = await getAllPeople();
    final relationships = await getAllRelationships();
    final interactions = await getAllInteractions();
    final groups = await getAllGroups();

    return {
      'people': people.map((p) => p.toMap()).toList(),
      'relationships': relationships.map((r) => r.toMap()).toList(),
      'interactions': interactions.map((i) => i.toMap()).toList(),
      'groups': groups.map((g) => g.toMap()).toList(),
      'exportDate': DateTime.now().toIso8601String(),
      'version': '1.0',
    };
  }

  Future<void> importAllData(Map<String, dynamic> data) async {
    final db = await database;
    
    await db.transaction((txn) async {
      // Clear existing data
      await txn.delete('people');
      await txn.delete('relationships');
      await txn.delete('interactions');
      await txn.delete('groups_table');

      // Import people
      final peopleList = data['people'] as List<dynamic>?;
      if (peopleList != null) {
        for (final personMap in peopleList) {
          await txn.insert('people', personMap as Map<String, dynamic>);
        }
      }

      // Import relationships
      final relationshipsList = data['relationships'] as List<dynamic>?;
      if (relationshipsList != null) {
        for (final relMap in relationshipsList) {
          await txn.insert('relationships', relMap as Map<String, dynamic>);
        }
      }

      // Import interactions
      final interactionsList = data['interactions'] as List<dynamic>?;
      if (interactionsList != null) {
        for (final intMap in interactionsList) {
          await txn.insert('interactions', intMap as Map<String, dynamic>);
        }
      }

      // Import groups
      final groupsList = data['groups'] as List<dynamic>?;
      if (groupsList != null) {
        for (final groupMap in groupsList) {
          await txn.insert('groups_table', groupMap as Map<String, dynamic>);
        }
      }
    });
  }

  // Close database
  Future<void> close() async {
    final db = await database;
    await db.close();
    _database = null;
  }
}
