// ignore_for_file: unintended_html_in_doc_comment
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

/// A helper class for managing the SQLite database operations for customer data.
class DBHelper {
  /// Static instance of the database, initialized once.
  static Database? _db;

  /// Provides access to the database instance, initializing it if it doesn't exist.
  ///
  /// @param None
  /// @return Future<Database>: A future that resolves to the database instance.
  static Future<Database> get database async {
    /// Checks if the database instance already exists.
    if (_db != null) return _db!;
    /// Initializes the database if it's null.
    _db = await _initDB();
    return _db!;
  }

  /// Initializes the SQLite database.
  ///
  /// This function opens the database at a specific path and creates the 'customers' table if it doesn't exist.
  ///
  /// @param None
  /// @return Future<Database>: A future that resolves to the initialized database.
  static Future<Database> _initDB() async {
    /// Retrieves the default database path for the platform.
    final dbPath = await getDatabasesPath();
    /// Joins the database path with the database file name.
    final path = join(dbPath, 'customer.db');

    /// Opens or creates the database.
    return await openDatabase(
      /// path: The full path to the database file.
      path,
      /// version: The version of the database.
      version: 1,
      /// onCreate: Callback for when the database is first created.
      onCreate: (db, version) async {
        /// Executes SQL to create the 'customers' table.
        await db.execute('''
          CREATE TABLE Clients (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            customer_name TEXT,
            nominee TEXT,
            address TEXT,
            city TEXT,
            pincode TEXT,
            mobile TEXT,
            email TEXT,
            pancard TEXT,
            adharcard TEXT,
            gstin TEXT,
            cst TEXT,
            remarks TEXT,
            date_of_birth TEXT,
            wedding_date TEXT,
            honorific TEXT,
            state TEXT,
            group_type TEXT
          )
        ''');
      },
    );
  }

  /// Inserts a new customer record into the 'customers' table.
  ///
  /// @param data: A Map where keys are column names and values are the corresponding data for the new customer.
  /// @return Future<void>: A future that completes when the insertion is done.
  static Future<void> insertCustomer(Map<String, dynamic> data) async {
    /// Gets the database instance.
    final db = await database;
    /// Inserts the provided data into the 'customers' table.
    await db.insert('Clients', data);
  }

  /// Retrieves all customer records from the 'customers' table.
  ///
  /// @param None
  /// @return Future<List<Map<String, dynamic>>>: A future that resolves to a list of maps, each representing a customer record.
  static Future<List<Map<String, dynamic>>> getCustomers() async {
    /// Gets the database instance.
    final db = await database;
    /// Queries all rows from the 'customers' table.
    return await db.query('Clients');
  }

  /// Deletes a customer record from the 'customers' table based on its ID.
  ///
  /// @param id: The ID of the customer to delete.
  /// @return Future<void>: A future that completes when the deletion is done.
  static Future<void> deleteCustomer(int id) async {
    /// Gets the database instance.
    final db = await database;
    /// Deletes the customer where the 'id' column matches the provided id.
    await db.delete('Clients', where: 'id = ?', whereArgs: [id]);
  }

  /// Updates an existing customer record in the 'customers' table.
  ///
  /// @param id: The ID of the customer to update.
  /// @param data: A Map containing the updated data for the customer.
  /// @return Future<void>: A future that completes when the update is done.
  static Future<void> updateCustomer(int id, Map<String, dynamic> data) async {
    /// Gets the database instance.
    final db = await database;
    /// Updates the customer where the 'id' column matches the provided id.
    await db.update('Clients', data, where: 'id = ?', whereArgs: [id]);
  }
}
//Old tabel
// CREATE TABLE customers (
// id INTEGER PRIMARY KEY AUTOINCREMENT,
// customerName TEXT,
// nominee TEXT,
// address TEXT,
// city TEXT,
// pincode TEXT,
// mobile TEXT,
// email TEXT,
// pan TEXT,
// adhar TEXT,
// gstin TEXT,
// cst TEXT,
// remarks TEXT,
// dob TEXT,
// weddingDate TEXT,
// honorific TEXT,
// state TEXT,
// groupType TEXT
// )

