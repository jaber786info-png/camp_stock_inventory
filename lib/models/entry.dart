class Entry {
  final int? id;
  final String camp;
  final String entryBy;
  final DateTime entryDate;
  final String inventoryType;
  final String? warehouse;
  final String? supplier;
  final String? po;
  final String? grn;
  final List<Item> items;
  final bool synced;
  final DateTime createdAt;

  Entry({
    this.id,
    required this.camp,
    required this.entryBy,
    required this.entryDate,
    required this.inventoryType,
    this.warehouse,
    this.supplier,
    this.po,
    this.grn,
    required this.items,
    this.synced = false,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'camp': camp,
      'entryBy': entryBy,
      'entryDate': entryDate.toIso8601String(),
      'inventoryType': inventoryType,
      'warehouse': warehouse,
      'supplier': supplier,
      'po': po,
      'grn': grn,
      'synced': synced ? 1 : 0,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Entry.fromMap(Map<String, dynamic> map, List<Item> items) {
    return Entry(
      id: map['id'],
      camp: map['camp'],
      entryBy: map['entryBy'],
      entryDate: DateTime.parse(map['entryDate']),
      inventoryType: map['inventoryType'],
      warehouse: map['warehouse'],
      supplier: map['supplier'],
      po: map['po'],
      grn: map['grn'],
      items: items,
      synced: map['synced'] == 1,
      createdAt: DateTime.parse(map['createdAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'camp': camp,
      'entryBy': entryBy,
      'entryDate': entryDate.toIso8601String(),
      'inventoryType': inventoryType,
      'warehouse': warehouse,
      'supplier': supplier,
      'po': po,
      'grn': grn,
      'items': items.map((item) => item.toJson()).toList(),
      'createdAt': createdAt.toIso8601String(),
    };
  }

  Entry copyWith({
    int? id,
    String? camp,
    String? entryBy,
    DateTime? entryDate,
    String? inventoryType,
    String? warehouse,
    String? supplier,
    String? po,
    String? grn,
    List<Item>? items,
    bool? synced,
    DateTime? createdAt,
  }) {
    return Entry(
      id: id ?? this.id,
      camp: camp ?? this.camp,
      entryBy: entryBy ?? this.entryBy,
      entryDate: entryDate ?? this.entryDate,
      inventoryType: inventoryType ?? this.inventoryType,
      warehouse: warehouse ?? this.warehouse,
      supplier: supplier ?? this.supplier,
      po: po ?? this.po,
      grn: grn ?? this.grn,
      items: items ?? this.items,
      synced: synced ?? this.synced,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class Item {
  final int? id;
  final int? entryId;
  final String category;
  final String name;
  final String unit;
  final String code;
  final double quantity;
  final String? description;

  Item({
    this.id,
    this.entryId,
    required this.category,
    required this.name,
    required this.unit,
    required this.code,
    required this.quantity,
    this.description,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'entryId': entryId,
      'category': category,
      'name': name,
      'unit': unit,
      'code': code,
      'quantity': quantity,
      'description': description,
    };
  }

  factory Item.fromMap(Map<String, dynamic> map) {
    return Item(
      id: map['id'],
      entryId: map['entryId'],
      category: map['category'],
      name: map['name'],
      unit: map['unit'],
      code: map['code'],
      quantity: map['quantity'],
      description: map['description'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'category': category,
      'name': name,
      'unit': unit,
      'code': code,
      'quantity': quantity,
      'description': description,
    };
  }

  factory Item.fromJson(Map<String, dynamic> json) {
    return Item(
      category: json['category'],
      name: json['name'],
      unit: json['unit'],
      code: json['code'],
      quantity: json['quantity'].toDouble(),
      description: json['description'],
    );
  }
}