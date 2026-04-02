import 'package:flutter/material.dart';
import 'package:graphview/GraphView.dart';
import 'package:provider/provider.dart';
import '../providers/graph_provider.dart';
import '../models/person.dart';
import '../widgets/graph_node.dart';
import 'profile_screen.dart';

class GraphScreen extends StatefulWidget {
  const GraphScreen({super.key});

  @override
  State<GraphScreen> createState() => _GraphScreenState();
}

class _GraphScreenState extends State<GraphScreen> {
  final TransformationController _transformationController =
      TransformationController();
  Node? _selectedNode;

  @override
  void dispose() {
    _transformationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Relationship Graph'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              _transformationController.value = Matrix4.identity();
            },
          ),
          IconButton(
            icon: const Icon(Icons.legend_toggle),
            onPressed: () => _showLegend(context),
          ),
        ],
      ),
      body: Consumer<GraphProvider>(
        builder: (context, graphProvider, child) {
          if (graphProvider.graph.nodeCount() == 0) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.hub_outlined,
                    size: 64,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No people to visualize yet.\nAdd some contacts first!',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            );
          }

          return Stack(
            children: [
              InteractiveViewer(
                transformationController: _transformationController,
                boundaryMargin: const EdgeInsets.all(100),
                minScale: 0.5,
                maxScale: 3.0,
                child: GraphView(
                  graph: graphProvider.graph,
                  algorithm: FruchtermanReingoldAlgorithm(FruchtermanReingoldConfiguration()),
                  paint: Paint()
                    ..color = Colors.green
                    ..strokeWidth = 1
                    ..style = PaintingStyle.stroke,
                  builder: (Node node) {
                    final person = graphProvider.getPersonForNode(node);
                    if (person == null) return const SizedBox.shrink();

                    return GraphNodeWidget(
                      node: node,
                      person: person,
                      isSelected: _selectedNode == node,
                      onTap: () => _onNodeTap(node, person),
                    );
                  },
                ),
              ),
              Positioned(
                bottom: 16,
                left: 16,
                child: _buildZoomControls(),
              ),
              if (_selectedNode != null)
                Positioned(
                  bottom: 16,
                  right: 16,
                  child: _buildSelectedNodeCard(graphProvider),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildZoomControls() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 4,
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              _transformationController.value *=
                  Matrix4.diagonal3Values(1.2, 1.2, 1);
            },
          ),
          const Divider(height: 1),
          IconButton(
            icon: const Icon(Icons.remove),
            onPressed: () {
              _transformationController.value *=
                  Matrix4.diagonal3Values(0.8, 0.8, 1);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSelectedNodeCard(GraphProvider provider) {
    final person = provider.getPersonForNode(_selectedNode!);
    if (person == null) return const SizedBox.shrink();

    return Card(
      elevation: 4,
      child: Container(
        width: 200,
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              person.name,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            if (person.role != null) ...[
              const SizedBox(height: 4),
              Text(
                person.role!,
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 14,
                ),
              ),
            ],
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            ProfileScreen(personId: person.id),
                      ),
                    );
                  },
                  child: const Text('Open Profile'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _onNodeTap(Node node, Person person) {
    setState(() {
      _selectedNode = _selectedNode == node ? null : node;
    });
  }

  void _showLegend(BuildContext context) {
    final provider = context.read<GraphProvider>();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Relationship Types'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: provider.graphLegend.map((item) {
            return ListTile(
              leading: Container(
                width: 20,
                height: 4,
                color: item['color'] as Color,
              ),
              title: Text(item['label'] as String),
            );
          }).toList(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}
