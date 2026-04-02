import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:provider/provider.dart';
import '../models/person.dart';
import '../models/relationship.dart';
import '../providers/people_provider.dart';
import '../widgets/person_card.dart';
import 'add_edit_person_screen.dart';
import 'profile_screen.dart';

class PeopleScreen extends StatelessWidget {
  const PeopleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('People'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () => _showFilterSheet(context),
          ),
          PopupMenuButton<SortOption>(
            icon: const Icon(Icons.sort),
            onSelected: (option) {
              context.read<PeopleProvider>().setSortOption(option);
            },
            itemBuilder: (context) => SortOption.values.map((option) {
              return PopupMenuItem(
                value: option,
                child: Text(option.displayName),
              );
            }).toList(),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildSearchBar(context),
          _buildFilterChips(context),
          Expanded(
            child: _buildPeopleList(context),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _addPerson(context),
        icon: const Icon(Icons.person_add),
        label: const Text('Add Person'),
      ),
    );
  }

  Widget _buildSearchBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: TextField(
        onChanged: (value) {
          context.read<PeopleProvider>().setSearchQuery(value);
        },
        decoration: InputDecoration(
          hintText: 'Search by name, company, role, tags...',
          prefixIcon: const Icon(Icons.search),
          suffixIcon: IconButton(
            icon: const Icon(Icons.clear),
            onPressed: () {
              context.read<PeopleProvider>().setSearchQuery('');
            },
          ),
        ),
      ),
    );
  }

  Widget _buildFilterChips(BuildContext context) {
    return Consumer<PeopleProvider>(
      builder: (context, provider, child) {
        final hasFilters = provider.selectedTag != null ||
            provider.selectedGroupId != null ||
            provider.selectedLocation != null ||
            provider.selectedRelationshipType != null ||
            provider.searchQuery.isNotEmpty;

        if (!hasFilters) return const SizedBox.shrink();

        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              if (provider.searchQuery.isNotEmpty)
                _buildFilterChip(
                  context,
                  'Search: ${provider.searchQuery}',
                  () => provider.setSearchQuery(''),
                ),
              if (provider.selectedTag != null)
                _buildFilterChip(
                  context,
                  'Tag: ${provider.selectedTag}',
                  () => provider.setTagFilter(null),
                ),
              if (provider.selectedGroupId != null)
                _buildFilterChip(
                  context,
                  'Group',
                  () => provider.setGroupFilter(null),
                ),
              if (provider.selectedLocation != null)
                _buildFilterChip(
                  context,
                  'Location: ${provider.selectedLocation}',
                  () => provider.setLocationFilter(null),
                ),
              if (provider.selectedRelationshipType != null)
                _buildFilterChip(
                  context,
                  'Type: ${provider.selectedRelationshipType!.displayName}',
                  () => provider.setRelationshipTypeFilter(null),
                ),
              TextButton.icon(
                onPressed: () => provider.clearFilters(),
                icon: const Icon(Icons.clear_all, size: 18),
                label: const Text('Clear all'),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFilterChip(BuildContext context, String label, VoidCallback onRemove) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Chip(
        label: Text(label, style: const TextStyle(fontSize: 12)),
        deleteIcon: const Icon(Icons.close, size: 18),
        onDeleted: onRemove,
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
      ),
    );
  }

  Widget _buildPeopleList(BuildContext context) {
    return Consumer<PeopleProvider>(
      builder: (context, provider, child) {
        final people = provider.people;

        if (people.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.people_outline,
                  size: 64,
                  color: Colors.grey[400],
                ),
                const SizedBox(height: 16),
                Text(
                  provider.searchQuery.isEmpty && provider.selectedTag == null
                      ? 'No people yet.\nTap + to add your first contact!'
                      : 'No matches found.\nTry different filters.',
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

        return AnimationLimiter(
          child: ListView.builder(
            padding: const EdgeInsets.only(bottom: 80),
            itemCount: people.length,
            itemBuilder: (context, index) {
              final person = people[index];
              return AnimationConfiguration.staggeredList(
                position: index,
                duration: const Duration(milliseconds: 375),
                child: SlideAnimation(
                  verticalOffset: 50,
                  child: FadeInAnimation(
                    child: PersonCard(
                      person: person,
                      onTap: () => _openProfile(context, person),
                      onEdit: () => _editPerson(context, person),
                      onDelete: () => _deletePerson(context, person),
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  void _showFilterSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (context) => const FilterBottomSheet(),
    );
  }

  void _addPerson(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AddEditPersonScreen(),
      ),
    );
  }

  void _editPerson(BuildContext context, Person person) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddEditPersonScreen(person: person),
      ),
    );
  }

  void _openProfile(BuildContext context, Person person) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProfileScreen(personId: person.id),
      ),
    );
  }

  Future<void> _deletePerson(BuildContext context, Person person) async {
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
      await context.read<PeopleProvider>().deletePerson(person.id);
    }
  }
}

class FilterBottomSheet extends StatelessWidget {
  const FilterBottomSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PeopleProvider>();

    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Filter People',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close),
              ),
            ],
          ),
          const Divider(),
          if (provider.allTags.isNotEmpty) ...[
            Text(
              'Tags',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: provider.allTags.map((tag) {
                final isSelected = provider.selectedTag == tag;
                return FilterChip(
                  label: Text(tag),
                  selected: isSelected,
                  onSelected: (_) {
                    provider.setTagFilter(isSelected ? null : tag);
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
          ],
          if (provider.allLocations.isNotEmpty) ...[
            Text(
              'Locations',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: provider.allLocations.map((location) {
                final isSelected = provider.selectedLocation == location;
                return FilterChip(
                  label: Text(location),
                  selected: isSelected,
                  onSelected: (_) {
                    provider.setLocationFilter(isSelected ? null : location);
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
          ],
          Text(
            'Relationship Type',
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: RelationshipType.values.map((type) {
              final isSelected = provider.selectedRelationshipType == type;
              return FilterChip(
                label: Text(type.displayName),
                selected: isSelected,
                onSelected: (_) {
                  provider.setRelationshipTypeFilter(isSelected ? null : type);
                },
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
