import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

class LocalDatabase {
  LocalDatabase._();
  static final LocalDatabase instance = LocalDatabase._();
  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    final root = await getDatabasesPath();
    _db = await openDatabase(p.join(root, 'daftar_matjari.db'), version: 1,
      onCreate: (db, version) async {
        await db.execute('CREATE TABLE customers (id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT NOT NULL, phone TEXT NOT NULL DEFAULT "", note TEXT NOT NULL DEFAULT "", created_at TEXT NOT NULL)');
        await db.execute('CREATE TABLE suppliers (id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT NOT NULL, phone TEXT NOT NULL DEFAULT "", note TEXT NOT NULL DEFAULT "", created_at TEXT NOT NULL)');
        await db.execute('CREATE TABLE products (id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT NOT NULL, sku TEXT NOT NULL DEFAULT "", quantity REAL NOT NULL DEFAULT 0, cost_price REAL NOT NULL DEFAULT 0, sale_price REAL NOT NULL DEFAULT 0, created_at TEXT NOT NULL)');
        await db.execute('CREATE TABLE entries (id INTEGER PRIMARY KEY AUTOINCREMENT, type TEXT NOT NULL, party TEXT NOT NULL DEFAULT "", amount REAL NOT NULL, currency TEXT NOT NULL DEFAULT "YER", note TEXT NOT NULL DEFAULT "", created_at TEXT NOT NULL)');
        await db.execute('CREATE TABLE exchange_rates (id INTEGER PRIMARY KEY AUTOINCREMENT, from_currency TEXT NOT NULL, to_currency TEXT NOT NULL, rate REAL NOT NULL, created_at TEXT NOT NULL)');
        final now = DateTime.now().toIso8601String();
        await db.insert('exchange_rates', {'from_currency':'USD','to_currency':'YER','rate':250.0,'created_at':now});
        await db.insert('exchange_rates', {'from_currency':'SAR','to_currency':'YER','rate':66.67,'created_at':now});
      });
    return _db!;
  }

  Future<List<Map<String,Object?>>> rows(String table) async {
    const allowed = {'customers','suppliers','products','entries','exchange_rates'};
    if (!allowed.contains(table)) throw ArgumentError('Unsupported table');
    return (await database).query(table, orderBy: 'id DESC');
  }
  Future<int> addContact(String table,String name,String phone,String note) async {
    if(table!='customers'&&table!='suppliers') throw ArgumentError('Unsupported table');
    return (await database).insert(table,{'name':name.trim(),'phone':phone.trim(),'note':note.trim(),'created_at':DateTime.now().toIso8601String()});
  }
  Future<int> addProduct(String name,String sku,double quantity,double cost,double sale) async =>
    (await database).insert('products',{'name':name.trim(),'sku':sku.trim(),'quantity':quantity,'cost_price':cost,'sale_price':sale,'created_at':DateTime.now().toIso8601String()});
  Future<int> addEntry(String type,String party,double amount,String currency,String note) async =>
    (await database).insert('entries',{'type':type,'party':party.trim(),'amount':amount,'currency':currency,'note':note.trim(),'created_at':DateTime.now().toIso8601String()});
  Future<int> addRate(String from,String to,double rate) async =>
    (await database).insert('exchange_rates',{'from_currency':from,'to_currency':to,'rate':rate,'created_at':DateTime.now().toIso8601String()});
  Future<Map<String,double>> summary() async {
    final db=await database;
    Future<double> total(String type) async {
      final r=await db.rawQuery('SELECT COALESCE(SUM(amount),0) AS total FROM entries WHERE type=? AND currency=?',[type,'YER']);
      return (r.first['total'] as num?)?.toDouble()??0;
    }
    Future<double> count(String table) async => (Sqflite.firstIntValue(await db.rawQuery('SELECT COUNT(*) FROM '+table))??0).toDouble();
    return {'sales':await total('sale'),'purchases':await total('purchase'),'receipts':await total('receipt'),'payments':await total('payment'),'customers':await count('customers'),'suppliers':await count('suppliers'),'products':await count('products')};
  }
  Future<int> deleteRow(String table,int id) async {
    const allowed={'customers','suppliers','products','entries'};
    if(!allowed.contains(table)) throw ArgumentError('Unsupported table');
    return (await database).delete(table,where:'id=?',whereArgs:[id]);
  }
}
