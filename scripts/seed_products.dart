import 'dart:convert';
import 'dart:io';
import 'package:aquapure_shared/aquapure_shared.dart';
import 'package:http/http.dart' as http;

/// Seeds 8 categories and 64 realistic water purifier products into Firestore.
///
/// Usage:
///   export FIRESTORE_ACCESS_TOKEN="$(gcloud auth print-access-token)"
///   dart run seed_products.dart
///
/// Or export dry-run JSON without credentials:
///   dart run seed_products.dart --dry-run
Future<void> main(List<String> args) async {
  final isDryRun = args.contains('--dry-run');
  final projectId =
      Platform.environment['FIREBASE_PROJECT_ID'] ?? 'aquapure-ecommerce-san26';
  final accessToken = Platform.environment['FIRESTORE_ACCESS_TOKEN'] ?? '';

  final categories = _buildCategories();
  final products = _build64Products(categories);

  print('Prepared ${categories.length} categories and ${products.length} products.');

  if (isDryRun || accessToken.isEmpty) {
    final outFile = File('seeded_catalog.json');
    await outFile.writeAsString(
      const JsonEncoder.withIndent('  ').convert({
        'projectId': projectId,
        'categories': categories.map((c) => c.toMap()).toList(),
        'products': products.map((p) => p.toMap()).toList(),
      }),
    );
    print(
      'Wrote ${outFile.path} (${products.length} products). '
      'Set FIRESTORE_ACCESS_TOKEN to push directly to Firestore.',
    );
    return;
  }

  for (final cat in categories) {
    await _upsertDoc(
      projectId: projectId,
      token: accessToken,
      collection: FirestoreCollections.categories,
      docId: cat.id,
      data: cat.toMap(),
    );
  }
  print('Seeded ${categories.length} categories.');

  for (final prod in products) {
    await _upsertDoc(
      projectId: projectId,
      token: accessToken,
      collection: FirestoreCollections.products,
      docId: prod.id,
      data: prod.toMap(),
    );
  }
  print('Seeded ${products.length} products to Firestore ($projectId).');
}

Future<void> _upsertDoc({
  required String projectId,
  required String token,
  required String collection,
  required String docId,
  required Map<String, dynamic> data,
}) async {
  final url = Uri.parse(
    'https://firestore.googleapis.com/v1/projects/$projectId/databases/(default)/documents/$collection/$docId',
  );
  final fields = _toFirestoreFields(data);
  final resp = await http.patch(
    url,
    headers: {
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
    },
    body: jsonEncode({'fields': fields}),
  );
  if (resp.statusCode >= 300) {
    stderr.writeln('Failed $collection/$docId: ${resp.statusCode} ${resp.body}');
  }
}

Map<String, dynamic> _toFirestoreFields(Map<String, dynamic> map) {
  final out = <String, dynamic>{};
  map.forEach((k, v) {
    out[k] = _toFirestoreValue(v);
  });
  return out;
}

Map<String, dynamic> _toFirestoreValue(dynamic v) {
  if (v == null) return {'nullValue': null};
  if (v is bool) return {'booleanValue': v};
  if (v is int) return {'integerValue': v.toString()};
  if (v is double) return {'doubleValue': v};
  if (v is String) return {'stringValue': v};
  if (v is List) {
    return {
      'arrayValue': {'values': v.map(_toFirestoreValue).toList()}
    };
  }
  if (v is Map<String, dynamic>) {
    return {
      'mapValue': {'fields': _toFirestoreFields(v)}
    };
  }
  return {'stringValue': v.toString()};
}

List<CategoryModel> _buildCategories() {
  final now = DateTime.now();
  return [
    CategoryModel(
      id: 'ro_purifiers',
      name: 'RO Purifiers',
      description: 'High-recovery Reverse Osmosis purifiers for borewell & tanker water.',
      sortOrder: 1,
      productCount: 8,
      createdAt: now,
    ),
    CategoryModel(
      id: 'uv_purifiers',
      name: 'UV Purifiers',
      description: 'Ultraviolet disinfection purifiers for low-TDS municipal water.',
      sortOrder: 2,
      productCount: 8,
      createdAt: now,
    ),
    CategoryModel(
      id: 'ro_uv_uf',
      name: 'RO + UV + UF',
      description: 'Triple-stage protection against dissolved salts, bacteria, and viruses.',
      sortOrder: 3,
      productCount: 8,
      createdAt: now,
    ),
    CategoryModel(
      id: 'alkaline_purifiers',
      name: 'Alkaline Purifiers',
      description: 'pH-balanced mineral-enriched alkaline water purifiers.',
      sortOrder: 4,
      productCount: 8,
      createdAt: now,
    ),
    CategoryModel(
      id: 'commercial_plants',
      name: 'Commercial Plants',
      description: '25 LPH to 1000 LPH stainless-steel RO systems for institutions.',
      sortOrder: 5,
      productCount: 8,
      createdAt: now,
    ),
    CategoryModel(
      id: 'water_softeners',
      name: 'Water Softeners',
      description: 'Whole-house & bathroom hard water conditioning systems.',
      sortOrder: 6,
      productCount: 8,
      createdAt: now,
    ),
    CategoryModel(
      id: 'filter_cartridges',
      name: 'Filter Cartridges',
      description: 'Sediment, pre-carbon, post-carbon, and RO membrane cartridges.',
      sortOrder: 7,
      productCount: 8,
      createdAt: now,
    ),
    CategoryModel(
      id: 'spare_parts',
      name: 'Spare Parts & Accessories',
      description: 'Booster pumps, SMPS adapters, TDS meters, and food-grade tubing.',
      sortOrder: 8,
      productCount: 8,
      createdAt: now,
    ),
  ];
}

List<ProductModel> _build64Products(List<CategoryModel> categories) {
  final now = DateTime.now();
  final products = <ProductModel>[];

  final catalogSpecs = <String, List<({String name, double price, int stock, String capacity, String tds})>>{
    'ro_purifiers': [
      (name: 'AquaPure Crystal RO 10L', price: 10999, stock: 34, capacity: '10 L', tds: 'Up to 2000 ppm'),
      (name: 'AquaPure ProMax RO 12L', price: 13499, stock: 28, capacity: '12 L', tds: 'Up to 2500 ppm'),
      (name: 'AquaPure Prime Slim RO 8L', price: 9499, stock: 42, capacity: '8 L', tds: 'Up to 1800 ppm'),
      (name: 'AquaPure Grand Steel Tank RO', price: 16999, stock: 18, capacity: '10 L SS', tds: 'Up to 2500 ppm'),
      (name: 'AquaPure Under-Sink RO 12L', price: 15499, stock: 22, capacity: '12 L', tds: 'Up to 2000 ppm'),
      (name: 'AquaPure EcoSave 60% Recovery RO', price: 14299, stock: 30, capacity: '10 L', tds: 'Up to 2200 ppm'),
      (name: 'AquaPure Smart IoT RO 12L', price: 18999, stock: 15, capacity: '12 L', tds: 'Up to 2500 ppm'),
      (name: 'AquaPure Compact Wall RO 7L', price: 8999, stock: 50, capacity: '7 L', tds: 'Up to 1500 ppm'),
    ],
    'uv_purifiers': [
      (name: 'AquaPure UV Shield 8L', price: 6999, stock: 40, capacity: '8 L', tds: 'Up to 200 ppm'),
      (name: 'AquaPure UV + UF Crystal', price: 7999, stock: 35, capacity: '9 L', tds: 'Up to 250 ppm'),
      (name: 'AquaPure Direct Flow UV', price: 5999, stock: 45, capacity: 'Online', tds: 'Up to 200 ppm'),
      (name: 'AquaPure Copper UV+UF 10L', price: 9299, stock: 25, capacity: '10 L', tds: 'Up to 300 ppm'),
      (name: 'AquaPure Steel UV Classic', price: 10499, stock: 19, capacity: '8 L SS', tds: 'Up to 250 ppm'),
      (name: 'AquaPure Countertop UV Lite', price: 5499, stock: 38, capacity: '6 L', tds: 'Up to 200 ppm'),
      (name: 'AquaPure UV Dual Chamber Pro', price: 8499, stock: 29, capacity: '10 L', tds: 'Up to 300 ppm'),
      (name: 'AquaPure UV Mineral Guard', price: 7499, stock: 31, capacity: '8 L', tds: 'Up to 250 ppm'),
    ],
    'ro_uv_uf': [
      (name: 'AquaPure Maxima RO+UV+UF+TDS', price: 14999, stock: 32, capacity: '12 L', tds: 'Up to 2500 ppm'),
      (name: 'AquaPure Aura 8-Stage RO+UV+UF', price: 16499, stock: 27, capacity: '10 L', tds: 'Up to 2500 ppm'),
      (name: 'AquaPure Zest RO+UV+UF 10L', price: 12999, stock: 40, capacity: '10 L', tds: 'Up to 2000 ppm'),
      (name: 'AquaPure Royale Digital RO+UV+UF', price: 19499, stock: 14, capacity: '12 L', tds: 'Up to 3000 ppm'),
      (name: 'AquaPure Copper+ RO+UV+UF', price: 17499, stock: 20, capacity: '10 L', tds: 'Up to 2500 ppm'),
      (name: 'AquaPure Edge Under-Counter 3-in-1', price: 18299, stock: 16, capacity: '10 L', tds: 'Up to 2500 ppm'),
      (name: 'AquaPure Value RO+UV+UF 9L', price: 11499, stock: 46, capacity: '9 L', tds: 'Up to 2000 ppm'),
      (name: 'AquaPure Apex Hot & Cold RO+UV', price: 24999, stock: 9, capacity: '12 L', tds: 'Up to 2500 ppm'),
    ],
    'alkaline_purifiers': [
      (name: 'AquaPure Alkalizer pH 8.5+ RO', price: 17999, stock: 24, capacity: '10 L', tds: 'Up to 2500 ppm'),
      (name: 'AquaPure Hydrogen Alkaline Pro', price: 22999, stock: 12, capacity: '12 L', tds: 'Up to 2500 ppm'),
      (name: 'AquaPure Zinc + Alkaline RO+UV', price: 15999, stock: 28, capacity: '10 L', tds: 'Up to 2000 ppm'),
      (name: 'AquaPure Copper Alkaline 12L', price: 18999, stock: 19, capacity: '12 L', tds: 'Up to 2500 ppm'),
      (name: 'AquaPure Bio-Mineral Alkaline', price: 14499, stock: 33, capacity: '10 L', tds: 'Up to 2000 ppm'),
      (name: 'AquaPure Wellness pH9+ Ionizer', price: 26999, stock: 8, capacity: '12 L', tds: 'Up to 2500 ppm'),
      (name: 'AquaPure Active Alkaline 9L', price: 13999, stock: 36, capacity: '9 L', tds: 'Up to 2000 ppm'),
      (name: 'AquaPure SS Alkaline Elixir', price: 21499, stock: 14, capacity: '10 L SS', tds: 'Up to 2500 ppm'),
    ],
    'commercial_plants': [
      (name: 'AquaPure Commercial 25 LPH RO', price: 24999, stock: 15, capacity: '25 LPH', tds: 'Up to 3000 ppm'),
      (name: 'AquaPure Commercial 50 LPH RO', price: 34999, stock: 12, capacity: '50 LPH', tds: 'Up to 3000 ppm'),
      (name: 'AquaPure Office 100 LPH Skid RO', price: 58999, stock: 7, capacity: '100 LPH', tds: 'Up to 3500 ppm'),
      (name: 'AquaPure Industrial 250 LPH SS', price: 115000, stock: 4, capacity: '250 LPH', tds: 'Up to 4000 ppm'),
      (name: 'AquaPure Plant 500 LPH FRP', price: 175000, stock: 3, capacity: '500 LPH', tds: 'Up to 5000 ppm'),
      (name: 'AquaPure School Cooler + 50 LPH', price: 48999, stock: 8, capacity: '50 LPH', tds: 'Up to 2500 ppm'),
      (name: 'AquaPure Cafe 40 LPH Under-Bar RO', price: 31999, stock: 10, capacity: '40 LPH', tds: 'Up to 2500 ppm'),
      (name: 'AquaPure Hospital 150 LPH UV+RO', price: 89999, stock: 5, capacity: '150 LPH', tds: 'Up to 3500 ppm'),
    ],
    'water_softeners': [
      (name: 'AquaPure Bath Softener 5L', price: 6499, stock: 35, capacity: '5 L Resin', tds: 'Hardness < 1000 ppm'),
      (name: 'AquaPure Washing Machine Softener', price: 2499, stock: 60, capacity: 'Inline', tds: 'Hardness < 800 ppm'),
      (name: 'AquaPure Whole-Home 25L Auto', price: 28999, stock: 10, capacity: '25 L Resin', tds: 'Hardness < 1500 ppm'),
      (name: 'AquaPure Villa 50L Digital Softener', price: 42999, stock: 6, capacity: '50 L Resin', tds: 'Hardness < 2000 ppm'),
      (name: 'AquaPure Shower & Tap Filter Pro', price: 1799, stock: 85, capacity: '15-Stage', tds: 'Chlorine & Hard Water'),
      (name: 'AquaPure Geyser Scale Guard', price: 1499, stock: 70, capacity: 'Inline', tds: 'Anti-Scaling'),
      (name: 'AquaPure Duplex 15L Softener', price: 19999, stock: 14, capacity: '15 L Resin', tds: 'Hardness < 1200 ppm'),
      (name: 'AquaPure Salt Regeneration Pack 25kg', price: 1299, stock: 95, capacity: '25 kg', tds: 'Resin Regeneration'),
    ],
    'filter_cartridges': [
      (name: 'AquaPure 5-Micron Spun Sediment (Set of 4)', price: 699, stock: 140, capacity: '10 Inch', tds: 'All RO/UV'),
      (name: 'AquaPure Activated Pre-Carbon Block', price: 549, stock: 120, capacity: '10 Inch', tds: 'Chlorine & Odor'),
      (name: 'AquaPure 80 GPD High-TDS RO Membrane', price: 1499, stock: 90, capacity: '80 GPD', tds: 'Up to 2500 ppm'),
      (name: 'AquaPure 100 GPD Commercial Membrane', price: 1899, stock: 65, capacity: '100 GPD', tds: 'Up to 3000 ppm'),
      (name: 'AquaPure Alkaline + Copper Cartridge', price: 999, stock: 80, capacity: 'Inline', tds: 'pH Boost'),
      (name: 'AquaPure UF Hollow Fiber Membrane', price: 649, stock: 95, capacity: '0.01 Micron', tds: 'Bacteria & Cysts'),
      (name: 'AquaPure Complete Annual AMC Filter Kit', price: 2799, stock: 55, capacity: '6-Piece Kit', tds: 'Universal RO'),
      (name: 'AquaPure Post-Carbon Silver Impregnated', price: 599, stock: 110, capacity: 'Inline', tds: 'Taste Enhancer'),
    ],
    'spare_parts': [
      (name: 'AquaPure 100 GPD Heavy Booster Pump', price: 1899, stock: 48, capacity: '24V DC', tds: 'Up to 120 PSI'),
      (name: 'AquaPure 24V 2.5A SMPS Power Adapter', price: 599, stock: 85, capacity: '24V DC', tds: 'Surge Protected'),
      (name: 'AquaPure Digital TDS & Temp Meter', price: 499, stock: 130, capacity: '0-9990 ppm', tds: 'Instant Read'),
      (name: 'AquaPure Solenoid Valve (SV) Brass', price: 399, stock: 100, capacity: '24V DC', tds: 'Auto Shut-off'),
      (name: 'AquaPure Food-Grade 1/4" Tubing (10m)', price: 349, stock: 150, capacity: '10 Meters', tds: 'BPA Free'),
      (name: 'AquaPure UV Lamp 11W Philips Quartz', price: 699, stock: 75, capacity: '11 Watt', tds: '9000 Hours'),
      (name: 'AquaPure Float Sensor & Micro Switch', price: 299, stock: 110, capacity: 'Tank Full', tds: 'Universal Fit'),
      (name: 'AquaPure Quick-Connect Elbow Kit (10 pcs)', price: 249, stock: 200, capacity: '1/4 Inch', tds: 'Leak-Proof'),
    ],
  };

  int idx = 1;
  for (final cat in categories) {
    final items = catalogSpecs[cat.id] ?? [];
    for (int i = 0; i < items.length; i++) {
      final item = items[i];
      final id = 'prod_${idx.toString().padLeft(3, '0')}';
      final sku = 'AQP-${cat.id.substring(0, 3).toUpperCase()}-${idx.toString().padLeft(3, '0')}';
      products.add(
        ProductModel(
          id: id,
          name: item.name,
          sku: sku,
          categoryId: cat.id,
          categoryName: cat.name,
          brand: 'AquaPure',
          description:
              '${item.name} engineered for reliable purification (${item.tds}). Includes food-grade components, low maintenance cost, and pan-India service support.',
          price: item.price,
          dealerPrice: (item.price * 0.80).roundToDouble(),
          mrp: (item.price * 1.18).roundToDouble(),
          stock: item.stock,
          lowStockThreshold: 10,
          imageUrls: [
            'https://images.unsplash.com/photo-1548839140-29a749e1cf4d?auto=format&fit=crop&w=800&q=80',
          ],
          specifications: {
            'Capacity': item.capacity,
            'TDS Support': item.tds,
            'Warranty': '1 Year Onsite',
            'Grade': 'Food-Grade ABS / SS',
          },
          rating: 4.3 + ((idx % 6) * 0.1),
          reviewCount: 18 + (idx * 3),
          isFeatured: i < 2,
          isActive: true,
          createdAt: now.subtract(Duration(hours: idx)),
          updatedAt: now,
        ),
      );
      idx++;
    }
  }

  return products;
}
