import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/entry_provider.dart';
import '../models/entry.dart';
import '../services/csv_export_service.dart';
import 'entry_detail_screen.dart';

class EntriesListScreen extends StatefulWidget {
  const EntriesListScreen({Key? key}) : super(key: key);

  @override
  State<EntriesListScreen> createState() => _EntriesListScreenState();
}

class _EntriesListScreenState extends State<EntriesListScreen> {
  final _searchController = TextEditingController();
  String? _selectedFilter;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<EntryProvider>(context, listen: false).loadEntries();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _search(String query) {
    Provider.of<EntryProvider>(context, listen: false)
        .loadEntries(search: query, filter: _selectedFilter);
  }

  void _filter(String? type) {
    setState(() {
      _selectedFilter = type;
    });
    Provider.of<EntryProvider>(context, listen: false)
        .loadEntries(search: _searchController.text, filter: type);
  }

  Future<void> _exportCSV() async {
    final entries = Provider.of<EntryProvider>(context, listen: false).entries;
    if (entries.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No entries to export')),
      );
      return;
    }

    try {
      await CsvExportService().shareCSV(entries);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Export failed: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Entries'),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.filter_list),
            onSelected: _filter,
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: null,
                child: Text('All Types'),
              ),
              const PopupMenuItem(
                value: 'Purchase',
                child: Text('Purchase'),
              ),
              const PopupMenuItem(
                value: 'Transfer',
                child: Text('Transfer'),
              ),
              const PopupMenuItem(
                value: 'Return',
                child: Text('Return'),
              ),
              const PopupMenuItem(
                value: 'Adjustment',
                child: Text('Adjustment'),
              ),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.file_download),
            onPressed: _exportCSV,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search by camp, entry by, or type...',
                prefixIcon: const Icon(Icons.search),
                border: const OutlineInputBorder(),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          _search('');
                        },
                      )
                    : null,
              ),
              onChanged: _search,
            ),
          ),
          Expanded(
            child: Consumer<EntryProvider>(
              builder: (context, provider, child) {
                if (provider.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (provider.entries.isEmpty) {
                  return const Center(
                    child: Text('No entries found'),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () => provider.loadEntries(
                    search: _searchController.text,
                    filter: _selectedFilter,
                  ),
                  child: ListView.builder(
                    itemCount: provider.entries.length,
                    itemBuilder: (context, index) {
                      final entry = provider.entries[index];
                      return EntryListItem(
                        entry: entry,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  EntryDetailScreen(entryId: entry.id!),
                            ),
                          );
                        },
                        onDelete: () async {
                          final confirm = await showDialog<bool>(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: const Text('Delete Entry'),
                              content: const Text(
                                  'Are you sure you want to delete this entry?'),
                              actions: [
                                TextButton(
                                  onPressed: () =>
                                      Navigator.pop(context, false),
                                  child: const Text('Cancel'),
                                ),
                                TextButton(
                                  onPressed: () => Navigator.pop(context, true),
                                  child: const Text('Delete'),
                                ),
                              ],
                            ),
                          );

                          if (confirm == true) {
                            await provider.deleteEntry(entry.id!);
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                    content: Text('Entry deleted')),
                              );
                            }
                          }
                        },
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class EntryListItem extends StatelessWidget {
  final Entry entry;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const EntryListItem({
    Key? key,
    required this.entry,
    required this.onTap,
    required this.onDelete,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor:
              entry.synced ? Colors.green : Colors.orange,
          child: Icon(
            entry.synced ? Icons.cloud_done : Icons.cloud_upload,
            color: Colors.white,
          ),
        ),
        title: Text(
          entry.camp,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Type: ${entry.inventoryType}'),
            Text('By: ${entry.entryBy}'),
            Text('Date: ${DateFormat('yyyy-MM-dd').format(entry.entryDate)}'),
            Text('Items: ${entry.items.length}'),
          ],
        ),
        trailing: IconButton(
          icon: const Icon(Icons.delete, color: Colors.red),
          onPressed: onDelete,
        ),
        isThreeLine: true,
      ),
    );
  }
}