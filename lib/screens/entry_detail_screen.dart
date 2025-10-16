import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/entry_provider.dart';
import '../models/entry.dart';

class EntryDetailScreen extends StatelessWidget {
  final int entryId;

  const EntryDetailScreen({Key? key, required this.entryId}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Entry Details'),
      ),
      body: FutureBuilder<Entry?>(
        future: Provider.of<EntryProvider>(context, listen: false)
            .getEntry(entryId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data == null) {
            return const Center(child: Text('Entry not found'));
          }

          final entry = snapshot.data!;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Text(
                            'Sync Status: ',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Chip(
                            label: Text(entry.synced ? 'Synced' : 'Pending'),
                            backgroundColor:
                                entry.synced ? Colors.green : Colors.orange,
                            labelStyle: const TextStyle(color: Colors.white),
                          ),
                        ],
                      ),
                      const Divider(),
                      _buildDetailRow('Camp', entry.camp),
                      _buildDetailRow('Entry By', entry.entryBy),
                      _buildDetailRow('Entry Date',
                          DateFormat('yyyy-MM-dd').format(entry.entryDate)),
                      _buildDetailRow('Inventory Type', entry.inventoryType),
                      if (entry.warehouse != null)
                        _buildDetailRow('Warehouse', entry.warehouse!),
                      if (entry.supplier != null)
                        _buildDetailRow('Supplier', entry.supplier!),
                      if (entry.po != null) _buildDetailRow('PO', entry.po!),
                      if (entry.grn != null) _buildDetailRow('GRN', entry.grn!),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Items',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              ...entry.items.map((item) => Card(
                    child: ListTile(
                      title: Text(item.name),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Category: ${item.category}'),
                          Text('Code: ${item.code}'),
                          Text('Quantity: ${item.quantity} ${item.unit}'),
                          if (item.description != null)
                            Text('Description: ${item.description}'),
                        ],
                      ),
                      isThreeLine: true,
                    ),
                  )),
            ],
          );
        },
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}