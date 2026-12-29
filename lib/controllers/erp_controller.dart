import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/contact.dart';
import '../models/product.dart';
import '../models/sale_line_item.dart';
import '../models/transaction_model.dart';

class ErpController {
  ErpController._();

  static final ErpController instance = ErpController._();
  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    final directory = await getDatabasesPath();
    _database = await openDatabase(
      p.join(directory, 'erp_juan.db'),
      version: 2,
      onCreate: (db, version) async {
        await _createSchema(db);
        await _seed(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        await _ensureColumn(
          db,
          'transactions_log',
          'venta_ref',
          "TEXT NOT NULL DEFAULT ''",
        );
        await db.execute('''
          CREATE TABLE IF NOT EXISTS contacts (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            nombre TEXT NOT NULL,
            tipo TEXT NOT NULL DEFAULT 'CLIENTE'
          )
        ''');
      },
    );
    return _database!;
  }

  Future<void> _createSchema(Database db) async {
    await db.execute('''
      CREATE TABLE products (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nombre TEXT NOT NULL,
        proveedor TEXT NOT NULL DEFAULT '',
        stock INTEGER NOT NULL DEFAULT 0,
        stock_minimo INTEGER NOT NULL DEFAULT 0,
        coste_con_iva REAL NOT NULL DEFAULT 0,
        pvp_con_iva REAL NOT NULL DEFAULT 0,
        colaborador_con_iva REAL NOT NULL DEFAULT 0
      )
    ''');
    await db.execute('''
      CREATE TABLE transactions_log (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        tipo TEXT NOT NULL,
        producto_id INTEGER NOT NULL,
        producto_nombre TEXT NOT NULL,
        contacto_nombre TEXT NOT NULL DEFAULT '',
        cantidad INTEGER NOT NULL,
        total_con_iva REAL NOT NULL,
        estado_pago TEXT NOT NULL DEFAULT 'COBRADO',
        fecha_iso TEXT NOT NULL,
        venta_ref TEXT NOT NULL DEFAULT ''
      )
    ''');
    await db.execute('''
      CREATE TABLE contacts (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nombre TEXT NOT NULL,
        tipo TEXT NOT NULL DEFAULT 'CLIENTE'
      )
    ''');
  }

  Future<void> _ensureColumn(
    DatabaseExecutor db,
    String table,
    String column,
    String declaration,
  ) async {
    final columns = await db.rawQuery('PRAGMA table_info($table)');
    if (!columns.any((row) => row['name'] == column)) {
      await db.execute('ALTER TABLE $table ADD COLUMN $column $declaration');
    }
  }

  Future<void> _seed(Database db) async {
    final products = [
      ['Girona', 'Web', 0, 2, 7.0, 25.0, 20.0],
      ['Mérida', 'Klk Conde', 1, 2, 11.0, 35.0, 20.0],
      ['Mónaco', 'Carlina', 1, 1, 50.0, 90.0, 70.0],
      ['Tulum', 'Perú', 5, 1, 10.0, 50.0, 30.0],
      ['Tíbet', 'Klk Conde', 1, 2, 18.0, 60.0, 40.0],
      ['Viena', 'Hospital', 150, 10, 1.0, 10.0, 5.0],
    ];
    for (final item in products) {
      await db.insert('products', {
        'nombre': item[0],
        'proveedor': item[1],
        'stock': item[2],
        'stock_minimo': item[3],
        'coste_con_iva': item[4],
        'pvp_con_iva': item[5],
        'colaborador_con_iva': item[6],
      });
    }
    await db.insert('contacts', {'nombre': 'Cliente general', 'tipo': 'CLIENTE'});
    await db.insert('contacts', {'nombre': 'Alejo', 'tipo': 'COLABORADOR'});
    await db.insert('contacts', {'nombre': 'Manu', 'tipo': 'COLABORADOR'});
    for (final supplier in products.map((item) => item[1]).toSet()) {
      await db.insert('contacts', {'nombre': supplier, 'tipo': 'PROVEEDOR'});
    }
  }

  Future<List<Product>> getProducts({bool lowStockOnly = false}) async {
    final db = await database;
    final rows = await db.query(
      'products',
      orderBy: 'nombre COLLATE NOCASE',
    );
    final products = rows.map(Product.fromMap).toList();
    return lowStockOnly ? products.where((item) => item.isLowStock).toList() : products;
  }

  Future<List<Contact>> getContacts() async {
    final db = await database;
    final rows = await db.query('contacts', orderBy: 'nombre COLLATE NOCASE');
    return rows.map(Contact.fromMap).toList();
  }

  Future<int> saveProduct(Product product) async {
    if (product.name.trim().isEmpty ||
        product.stock < 0 ||
        product.minimumStock < 0 ||
        !product.costWithVat.isFinite ||
        !product.retailWithVat.isFinite ||
        !product.partnerWithVat.isFinite ||
        product.costWithVat < 0 ||
        product.retailWithVat < 0 ||
        product.partnerWithVat < 0) {
      throw StateError('Revisa el nombre, el stock y los precios del producto.');
    }
    final db = await database;
    if (product.id == 0) return db.insert('products', product.toMap());
    return db.update(
      'products',
      product.toMap(),
      where: 'id = ?',
      whereArgs: [product.id],
    );
  }

  Future<void> deleteProduct(Product product) async {
    final db = await database;
    final used = await db.query(
      'transactions_log',
      columns: ['id'],
      where: 'producto_id = ?',
      whereArgs: [product.id],
      limit: 1,
    );
    if (used.isNotEmpty) {
      throw StateError('No se puede eliminar un producto con movimientos registrados.');
    }
    await db.delete('products', where: 'id = ?', whereArgs: [product.id]);
  }

  Future<void> saveContact(String name, String type) async {
    final db = await database;
    await db.insert('contacts', {'nombre': name.trim(), 'tipo': type});
  }

  Future<void> recordOperation({
    required List<SaleLineItem> items,
    required bool isSale,
    required String contactName,
    required bool paid,
  }) async {
    if (items.isEmpty) throw StateError('Añade al menos un producto.');
    if (items.any(
      (item) =>
          item.quantity <= 0 ||
          !item.unitPriceWithVat.isFinite ||
          item.unitPriceWithVat < 0,
    )) {
      throw StateError('Las cantidades deben ser positivas y los precios no pueden ser negativos.');
    }
    final db = await database;
    final now = DateTime.now();
    final reference =
        'V-${now.year}${_two(now.month)}${_two(now.day)}-${_two(now.hour)}${_two(now.minute)}${_two(now.second)}';
    await db.transaction((txn) async {
      final counts = <int, int>{};
      for (final item in items) {
        counts.update(
          item.product.id,
          (count) => count + item.quantity,
          ifAbsent: () => item.quantity,
        );
      }
      if (isSale) {
        for (final entry in counts.entries) {
          final rows = await txn.query(
            'products',
            columns: ['stock', 'nombre'],
            where: 'id = ?',
            whereArgs: [entry.key],
          );
          if (rows.isEmpty || (rows.first['stock'] as int) < entry.value) {
            final name = rows.isEmpty ? 'Producto' : rows.first['nombre'];
            throw StateError('Stock insuficiente para $name.');
          }
        }
      }
      for (final item in items) {
        await txn.rawUpdate(
          'UPDATE products SET stock = stock ${isSale ? '-' : '+'} ? WHERE id = ?',
          [item.quantity, item.product.id],
        );
        await txn.insert('transactions_log', {
          'tipo': isSale ? 'VENTA' : 'COMPRA',
          'producto_id': item.product.id,
          'producto_nombre': item.product.name,
          'contacto_nombre': contactName,
          'cantidad': item.quantity,
          'total_con_iva': item.subtotalWithVat,
          'estado_pago': isSale && !paid ? 'PENDIENTE' : 'COBRADO',
          'fecha_iso': now.toIso8601String(),
          'venta_ref': isSale ? reference : '',
        });
      }
    });
  }

  Future<List<TransactionModel>> getTransactions({
    String? type,
    bool pendingOnly = false,
    String search = '',
  }) async {
    final db = await database;
    final clauses = <String>[];
    final args = <Object?>[];
    if (type != null) {
      clauses.add('tipo = ?');
      args.add(type);
    }
    if (pendingOnly) clauses.add("estado_pago = 'PENDIENTE'");
    if (search.trim().isNotEmpty) {
      clauses.add('(producto_nombre LIKE ? OR contacto_nombre LIKE ? OR estado_pago LIKE ?)');
      final query = '%${search.trim()}%';
      args.addAll([query, query, query]);
    }
    final rows = await db.query(
      'transactions_log',
      where: clauses.isEmpty ? null : clauses.join(' AND '),
      whereArgs: args.isEmpty ? null : args,
      orderBy: 'fecha_iso DESC, id DESC',
    );
    return rows.map(TransactionModel.fromMap).toList();
  }

  Future<void> collectPayment(int transactionId) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.update(
        'transactions_log',
        {'estado_pago': 'COBRADO'},
        where: 'id = ? AND tipo = ?',
        whereArgs: [transactionId, 'VENTA'],
      );
    });
  }

  Future<void> deleteTransaction(TransactionModel movement) async {
    final db = await database;
    await db.transaction((txn) async {
      if (!movement.isSale) {
        final rows = await txn.query(
          'products',
          columns: ['stock', 'nombre'],
          where: 'id = ?',
          whereArgs: [movement.productId],
        );
        if (rows.isEmpty || (rows.first['stock'] as int) < movement.quantity) {
          throw StateError('No se puede anular la compra: el stock quedaría negativo.');
        }
      }
      await txn.rawUpdate(
        'UPDATE products SET stock = stock ${movement.isSale ? '+' : '-'} ? WHERE id = ?',
        [movement.quantity, movement.productId],
      );
      await txn.delete(
        'transactions_log',
        where: 'id = ?',
        whereArgs: [movement.id],
      );
    });
  }

  Future<void> replenishToMinimum(Product product) async {
    final amount = product.minimumStock - product.stock;
    if (amount <= 0) return;
    await recordOperation(
      items: [
        SaleLineItem(
          product: product,
          quantity: amount,
          unitPriceWithVat: product.costWithVat,
        ),
      ],
      isSale: false,
      contactName: product.supplier,
      paid: true,
    );
  }
}

String _two(int value) => value.toString().padLeft(2, '0');
