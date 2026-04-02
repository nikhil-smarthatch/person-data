import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/person.dart';
import '../models/relationship.dart';
import '../models/interaction.dart';
import '../providers/people_provider.dart';
import '../utils/colors.dart';
import '../utils/helpers.dart';
import '../widgets/avatar_widget.dart';
import '../widgets/tag_chip.dart';
import '../widgets/relationship_tile.dart';
import '../widgets/interaction_tile.dart';
import 'add_edit_person_screen.dart';

class ProfileScreen extends StatelessWidget {
  final String personId;

  const ProfileScreen({super.key, required this.personId});

  @override
  Widget build(BuildContext context) {
    return Consumer<PeopleProvider>(
      builder: (context, provider, child) {
        final person = provider.allPeople.firstWhere((p) => p.id == personId);
        final relationships = provider.getRelationshipsForPerson(personId);
        final interactions = provider.getInteractionsForPerson(personId);
        final groups = provider.getGroupsForPerson(personId);

        return Scaffold(
          body: CustomScrollView(
            slivers: [
              _buildAppBar(context, person, provider),
              SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(context, person),
                    _buildQuickActions(context, person),
                    _buildInfoSection(context, person),
                    if (groups.isNotEmpty) _buildGroupsSection(context, groups),
                    _buildRelationshipsSection(context, person, relationships, provider),
                    _buildInteractionsSection(context, person, interactions, provider),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton(
            onPressed: () => _addInteraction(context, person),
            child: const Icon(Icons.add_comment),
          ),
        );
      },
    );
  }

  Widget _buildAppBar(BuildContext context, Person person, PeopleProvider provider) {
    return SliverAppBar(
      expandedHeight: 200,
      pinned: true,
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                AppColors.primary.withValues(alpha: 0.3),
                Theme.of(context).scaffoldBackgroundColor,
              ],
            ),
          ),
          child: Center(
            child: AvatarWidget(
              person: person,
              radius: 60,
              heroTag: 'person_avatar_${person.id}',
            ),
          ),
        ),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.edit),
          onPressed: () => _editPerson(context, person),
        ),
        IconButton(
          icon: const Icon(Icons.share),
          onPressed: () => _shareProfile(context, person, provider),
        ),
        IconButton(
          icon: const Icon(Icons.delete),
          onPressed: () => _deletePerson(context, person, provider),
        ),
      ],
    );
  }

  Widget _buildHeader(BuildContext context, Person person) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Text(
            person.name,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
            textAlign: TextAlign.center,
          ),
          if (person.role != null || person.company != null) ...[
            const SizedBox(height: 4),
            Text(
              '${person.role ?? ''}${person.role != null && person.company != null ? ' at ' : ''}${person.company ?? ''}',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Colors.grey[600],
                  ),
              textAlign: TextAlign.center,
            ),
          ],
          if (person.tags.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              children: person.tags.map((tag) => TagChip(label: tag)).toList(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context, Person person) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          if (person.phone != null)
            _buildActionButton(
              context,
              Icons.phone,
              'Call',
              () => _launchPhone(person.phone!),
            ),
          if (person.email != null)
            _buildActionButton(
              context,
              Icons.email,
              'Email',
              () => _launchEmail(person.email!),
            ),
          _buildActionButton(
            context,
            Icons.message,
            'Message',
            () {},
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(
    BuildContext context,
    IconData icon,
    String label,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(
            backgroundColor: AppColors.primary.withValues(alpha: 0.1),
            child: Icon(icon, color: AppColors.primary),
          ),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildInfoSection(BuildContext context, Person person) {
    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Contact Info',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),
            if (person.email != null)
              _buildInfoRow(Icons.email, 'Email', person.email!),
            if (person.phone != null)
              _buildInfoRow(Icons.phone, 'Phone', person.phone!),
            if (person.location != null)
              _buildInfoRow(Icons.location_on, 'Location', person.location!),
            if (person.birthday != null) ...[
              _buildInfoRow(
                Icons.cake,
                'Birthday',
                '${Helpers.formatBirthday(person.birthday)}${person.age != null ? ' (${person.age} years)' : ''}',
              ),
              if (person.hasBirthdaySoon)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.warning.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '🎂 Birthday in ${Helpers.daysUntilBirthday(person.birthday)} days',
                      style: const TextStyle(
                        color: AppColors.warning,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
            ],
            if (person.notes != null && person.notes!.isNotEmpty) ...[
              const Divider(height: 24),
              Text(
                'Notes',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 4),
              Text(person.notes!),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.grey),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
                Text(value),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGroupsSection(BuildContext context, List<dynamic> groups) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Groups',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: groups.map((group) {
              return Chip(
                avatar: CircleAvatar(
                  backgroundColor: group.color,
                  radius: 8,
                ),
                label: Text(group.name),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildRelationshipsSection(
    BuildContext context,
    Person person,
    List<Relationship> relationships,
    PeopleProvider provider,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Relationships',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              TextButton.icon(
                onPressed: () => _addRelationship(context, person, provider),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Add'),
              ),
            ],
          ),
          if (relationships.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Text(
                'No relationships yet.\nAdd connections to other people!',
                style: TextStyle(color: Colors.grey[600]),
              ),
            )
          else
            ...relationships.map((rel) {
              final relatedPerson = provider.allPeople.firstWhere(
                (p) => p.id == rel.toPersonId,
              );
              return RelationshipTile(
                relationship: rel,
                relatedPerson: relatedPerson,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        ProfileScreen(personId: relatedPerson.id),
                  ),
                ),
                onDelete: () => _deleteRelationship(context, person, rel, provider),
              );
            }),
        ],
      ),
    );
  }

  Widget _buildInteractionsSection(
    BuildContext context,
    Person person,
    List<Interaction> interactions,
    PeopleProvider provider,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Interactions',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 8),
          if (interactions.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Text(
                'No interactions recorded yet.\nTap the + button to add one!',
                style: TextStyle(color: Colors.grey[600]),
              ),
            )
          else
            ...interactions.take(5).map((interaction) => InteractionTile(
                  interaction: interaction,
                  onDelete: () => _deleteInteraction(context, interaction, provider),
                )),
          if (interactions.length > 5)
            Center(
              child: TextButton(
                onPressed: () {},
                child: Text('View all ${interactions.length} interactions'),
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _launchPhone(String phone) async {
    final uri = Uri.parse('tel:$phone');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  Future<void> _launchEmail(String email) async {
    final uri = Uri.parse('mailto:$email');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  void _editPerson(BuildContext context, Person person) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddEditPersonScreen(person: person),
      ),
    );
  }

  void _shareProfile(BuildContext context, Person person, PeopleProvider provider) async {
    await provider.sharePersonProfile(person);
  }

  Future<void> _deletePerson(BuildContext context, Person person, PeopleProvider provider) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Person'),
        content: Text('Are you sure you want to delete ${person.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      await provider.deletePerson(person.id);
      if (context.mounted) {
        Navigator.pop(context);
      }
    }
  }

  void _addRelationship(BuildContext context, Person person, PeopleProvider provider) {
    final otherPeople = provider.allPeople.where((p) => p.id != person.id).toList();
    if (otherPeople.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add more people first to create relationships')),
      );
      return;
    }

    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Add Relationship',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            Text(
              'Select a person and relationship type',
              style: TextStyle(color: Colors.grey[600]),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView.builder(
                itemCount: otherPeople.length,
                itemBuilder: (context, index) {
                  final other = otherPeople[index];
                  return ListTile(
                    leading: AvatarWidget(person: other, radius: 20),
                    title: Text(other.name),
                    subtitle: Text(other.role ?? ''),
                    onTap: () => _selectRelationshipType(context, person, other, provider),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _selectRelationshipType(
    BuildContext context,
    Person person,
    Person other,
    PeopleProvider provider,
  ) {
    Navigator.pop(context);
    
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Select Relationship Type',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            ...RelationshipType.values.map((type) => ListTile(
                  title: Text(type.displayName),
                  onTap: () {
                    provider.addRelationship(
                      personAId: person.id,
                      personBId: other.id,
                      type: type,
                    );
                    Navigator.pop(context);
                  },
                )),
          ],
        ),
      ),
    );
  }

  Future<void> _deleteRelationship(
    BuildContext context,
    Person person,
    Relationship relationship,
    PeopleProvider provider,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Relationship'),
        content: const Text('Remove this relationship?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await provider.deleteRelationship(person.id, relationship.toPersonId);
    }
  }

  void _addInteraction(BuildContext context, Person person) {
    showModalBottomSheet(
      context: context,
      builder: (context) => _AddInteractionSheet(personId: person.id),
    );
  }

  Future<void> _deleteInteraction(
    BuildContext context,
    Interaction interaction,
    PeopleProvider provider,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Interaction'),
        content: const Text('Remove this interaction record?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await provider.deleteInteraction(interaction.id);
    }
  }
}

class _AddInteractionSheet extends StatefulWidget {
  final String personId;

  const _AddInteractionSheet({required this.personId});

  @override
  State<_AddInteractionSheet> createState() => _AddInteractionSheetState();
}

class _AddInteractionSheetState extends State<_AddInteractionSheet> {
  InteractionType _selectedType = InteractionType.call;
  final _notesController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
        left: 16,
        right: 16,
        top: 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Log Interaction',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          Text(
            'Type',
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: InteractionType.values.map((type) {
              final isSelected = _selectedType == type;
              return ChoiceChip(
                label: Text(type.displayName),
                selected: isSelected,
                onSelected: (_) {
                  setState(() {
                    _selectedType = type;
                  });
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _notesController,
            decoration: const InputDecoration(
              labelText: 'Notes (optional)',
              hintText: 'What did you discuss?',
            ),
            maxLines: 3,
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () {
                final interaction = Interaction(
                  id: Helpers.generateId(),
                  personId: widget.personId,
                  type: _selectedType,
                  notes: _notesController.text.isEmpty
                      ? null
                      : _notesController.text,
                  date: DateTime.now(),
                );
                context.read<PeopleProvider>().addInteraction(interaction);
                Navigator.pop(context);
              },
              child: const Text('Save Interaction'),
            ),
          ),
        ],
      ),
    );
  }
}
