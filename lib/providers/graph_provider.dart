import 'package:flutter/material.dart';
import 'package:graphview/GraphView.dart';
import '../models/person.dart';
import '../models/relationship.dart';
import 'people_provider.dart';

class GraphProvider extends ChangeNotifier {
  final PeopleProvider _peopleProvider;
  Graph graph = Graph();
  SugiyamaConfiguration builder = SugiyamaConfiguration();
  
  // Map to track which node corresponds to which person
  final Map<String, Node> _personNodeMap = {};
  final Map<Node, String> _nodePersonMap = {};
  
  // Graph settings
  bool _colorByGroup = true;
  double _nodeSize = 60;
  
  GraphProvider(this._peopleProvider) {
    _peopleProvider.addListener(_onDataChanged);
    _buildGraph();
  }

  bool get colorByGroup => _colorByGroup;
  double get nodeSize => _nodeSize;

  void setColorByGroup(bool value) {
    _colorByGroup = value;
    notifyListeners();
  }

  void setNodeSize(double size) {
    _nodeSize = size;
    notifyListeners();
  }

  void _onDataChanged() {
    _buildGraph();
  }

  void _buildGraph() {
    graph = Graph();
    _personNodeMap.clear();
    _nodePersonMap.clear();

    final people = _peopleProvider.allPeople;
    final relationships = _peopleProvider.relationships;

    // Create nodes for all people
    for (final person in people) {
      final node = Node.Id(person.id);
      graph.addNode(node);
      _personNodeMap[person.id] = node;
      _nodePersonMap[node] = person.id;
    }

    // Create edges for relationships (only add once to avoid duplicates in visualization)
    final addedEdges = <String>{};
    for (final rel in relationships) {
      final key1 = '${rel.fromPersonId}-${rel.toPersonId}';
      final key2 = '${rel.toPersonId}-${rel.fromPersonId}';
      
      if (!addedEdges.contains(key1) && !addedEdges.contains(key2)) {
        final fromNode = _personNodeMap[rel.fromPersonId];
        final toNode = _personNodeMap[rel.toPersonId];
        
        if (fromNode != null && toNode != null) {
          graph.addEdge(fromNode, toNode, paint: _getEdgePaint(rel.type));
          addedEdges.add(key1);
        }
      }
    }

    notifyListeners();
  }

  Paint _getEdgePaint(RelationshipType type) {
    return Paint()
      ..color = _getRelationshipColor(type)
      ..strokeWidth = 2;
  }

  Color _getRelationshipColor(RelationshipType type) {
    switch (type) {
      case RelationshipType.friend:
        return Colors.blue;
      case RelationshipType.family:
        return Colors.red;
      case RelationshipType.colleague:
        return Colors.orange;
      case RelationshipType.mentor:
        return Colors.purple;
      case RelationshipType.client:
        return Colors.green;
      case RelationshipType.boss:
        return Colors.deepOrange;
      case RelationshipType.partner:
        return Colors.pink;
      case RelationshipType.acquaintance:
        return Colors.grey;
      case RelationshipType.other:
        return Colors.teal;
    }
  }

  Person? getPersonForNode(Node node) {
    final personId = _nodePersonMap[node];
    if (personId != null) {
      return _peopleProvider.allPeople.firstWhere((p) => p.id == personId);
    }
    return null;
  }

  Color getNodeColor(Person person) {
    if (_colorByGroup) {
      final groups = _peopleProvider.getGroupsForPerson(person.id);
      if (groups.isNotEmpty) {
        return groups.first.color;
      }
    }
    
    // Default color based on first tag or teal
    if (person.tags.isNotEmpty) {
      return _getColorFromString(person.tags.first);
    }
    return const Color(0xFF1D9E75);
  }

  Color _getColorFromString(String str) {
    final hash = str.hashCode;
    return Color(hash & 0xFFFFFFFF).withValues(alpha: 1.0);
  }

  List<Map<String, dynamic>> get graphLegend {
    return [
      {'label': 'Friend', 'color': Colors.blue},
      {'label': 'Family', 'color': Colors.red},
      {'label': 'Colleague', 'color': Colors.orange},
      {'label': 'Mentor', 'color': Colors.purple},
      {'label': 'Client', 'color': Colors.green},
      {'label': 'Boss', 'color': Colors.deepOrange},
      {'label': 'Partner', 'color': Colors.pink},
      {'label': 'Acquaintance', 'color': Colors.grey},
      {'label': 'Other', 'color': Colors.teal},
    ];
  }

  @override
  void dispose() {
    _peopleProvider.removeListener(_onDataChanged);
    super.dispose();
  }
}
