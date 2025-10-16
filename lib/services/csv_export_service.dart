import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:intl/intl.dart';
import '../models/entry.dart';

class CsvExportService {
  Future<String> exportToCSV(List<Entry> entries) async {
    final buffer = StringBuffer();
    
    buffer.writeln(
        'Entry ID,Camp,Entry By,Entry Date,Inventory Type,Warehouse,Supplier,PO,GRN,Item Category,Item Name,Unit,Code,Quantity,Description,Synced');

    for (var entry in entries) {
      for (var item in entry.items) {
        buffer.writeln([
          entry.id ?? '',
          _escapeCsv(entry.camp),
          _escapeCsv(entry.entryBy),
          DateFormat('yyyy-MM-dd').format(entry.entryDate),
          _escapeCsv(entry.inventoryType),
          _escapeCsv(entry.warehouse ?? ''),
          _escapeCsv(entry.supplier ?? ''),
          _escapeCsv(entry.po ?? ''),
          _escapeCsv(entry.grn ?? ''),
          _escapeCsv(item.category),
          _escapeCsv(item.name),
          _escapeCsv(item.unit),
          _escapeCsv(item.code),
          item.quantity,
          _escapeCsv(item.description ?? ''),
          entry.synced ? 'Yes' : 'No',
        ].join(','));
      }
    }

    return buffer.toString();
  }

  String _escapeCsv(String value) {
    if (value.contains(',') || value.contains('"') || value.contains('\n')) {
      return '"${value.replaceAll('"', '""')}"';
    }
    return value;
  }

  Future<void> shareCSV(List<Entry> entries) async {
    final csv = await exportToCSV(entries);
    final directory = await getApplicationDocumentsDirectory();
    final timestamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
    final file = File('${directory.path}/inventory_export_$timestamp.csv');
    
    await file.writeAsString(csv);
    
    await Share.shareXFiles(
      [XFile(file.path)],
      subject: 'Camp Stock Inventory Export',
    );
  }
}