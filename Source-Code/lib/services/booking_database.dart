import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

import '../models/booking.dart';

class BookingDatabase {
  BookingDatabase._();

  static final BookingDatabase instance = BookingDatabase._();
  static const _databaseName = 'hotel_stay_organizer.db';
  static const _databaseVersion = 1;
  static const tableName = 'bookings';

  Database? _database;

  Future<Database> get database async {
    final existing = _database;
    if (existing != null) return existing;
    final databasePath = await getDatabasesPath();
    final database = await openDatabase(
      path.join(databasePath, _databaseName),
      version: _databaseVersion,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $tableName (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            hotel_name TEXT NOT NULL,
            address TEXT NOT NULL,
            check_in TEXT NOT NULL,
            check_out TEXT NOT NULL,
            notes TEXT NOT NULL DEFAULT '',
            confirmation_number TEXT NOT NULL DEFAULT '',
            room TEXT NOT NULL DEFAULT '',
            guests INTEGER NOT NULL DEFAULT 1,
            artwork INTEGER NOT NULL DEFAULT 0
          )
        ''');
      },
    );
    _database = database;
    return database;
  }

  Future<List<Booking>> fetchBookings() async {
    final db = await database;
    final rows = await db.query(
      tableName,
      orderBy: 'check_in ASC, id ASC',
    );
    return rows.map(Booking.fromMap).toList();
  }

  Future<Booking> insertBooking(Booking booking) async {
    final db = await database;
    final id = await db.insert(tableName, booking.toMap());
    return booking.withId(id);
  }

  Future<void> insertBookings(List<Booking> bookings) async {
    final db = await database;
    await db.transaction((transaction) async {
      for (final booking in bookings) {
        await transaction.insert(tableName, booking.toMap());
      }
    });
  }

  Future<void> updateBooking(Booking booking) async {
    final id = booking.id;
    if (id == null) {
      throw ArgumentError.value(id, 'booking.id', 'Cannot update an unsaved booking.');
    }
    final db = await database;
    final changed = await db.update(
      tableName,
      booking.toMap(),
      where: 'id = ?',
      whereArgs: [id],
    );
    if (changed != 1) {
      throw StateError('The booking no longer exists.');
    }
  }

  Future<void> deleteBooking(int id) async {
    final db = await database;
    final removed = await db.delete(
      tableName,
      where: 'id = ?',
      whereArgs: [id],
    );
    if (removed != 1) {
      throw StateError('The booking no longer exists.');
    }
  }
}
