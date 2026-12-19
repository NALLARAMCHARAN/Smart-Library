import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:crypto/crypto.dart';
import 'dart:convert';

class DatabaseHelper {
  DatabaseHelper._();
  static final instance = DatabaseHelper._();
  Database? _db;
  String hash(String value) => sha256.convert(utf8.encode(value)).toString();
  Future<Database> get database async {
    if (_db != null) return _db!;
    final path = join(await getDatabasesPath(), 'smart_library.db');
    _db = await openDatabase(path, version: 1, onConfigure: (db) async {
      await db.execute('PRAGMA foreign_keys = ON');
    }, onCreate: (db, version) async {
      await db.execute('''CREATE TABLE users(id INTEGER PRIMARY KEY AUTOINCREMENT, username TEXT UNIQUE NOT NULL, password_hash TEXT NOT NULL, full_name TEXT NOT NULL, role TEXT NOT NULL, student_id INTEGER, is_active INTEGER NOT NULL DEFAULT 1, created_at TEXT NOT NULL)''');
      await db.execute('''CREATE TABLE students(id INTEGER PRIMARY KEY AUTOINCREMENT, register_number TEXT UNIQUE NOT NULL, name TEXT NOT NULL, email TEXT, phone TEXT, department TEXT, year TEXT, section TEXT, address TEXT, created_at TEXT NOT NULL)''');
      await db.execute('''CREATE TABLE books(id INTEGER PRIMARY KEY AUTOINCREMENT, book_code TEXT UNIQUE NOT NULL, title TEXT NOT NULL, author TEXT, publisher TEXT, isbn TEXT, category TEXT, edition TEXT, publication_year INTEGER, total_copies INTEGER NOT NULL, available_copies INTEGER NOT NULL, shelf_number TEXT, description TEXT, created_at TEXT NOT NULL)''');
      await db.execute('''CREATE TABLE librarians(id INTEGER PRIMARY KEY AUTOINCREMENT, employee_id TEXT UNIQUE NOT NULL, name TEXT NOT NULL, email TEXT, phone TEXT, user_id INTEGER, FOREIGN KEY(user_id) REFERENCES users(id))''');
      await db.execute('''CREATE TABLE loans(id INTEGER PRIMARY KEY AUTOINCREMENT, book_id INTEGER NOT NULL, student_id INTEGER NOT NULL, issue_date TEXT NOT NULL, due_date TEXT NOT NULL, return_date TEXT, fine REAL NOT NULL DEFAULT 0, status TEXT NOT NULL, FOREIGN KEY(book_id) REFERENCES books(id), FOREIGN KEY(student_id) REFERENCES students(id))''');
      await db.execute('''CREATE TABLE fine_payments(id INTEGER PRIMARY KEY AUTOINCREMENT, loan_id INTEGER NOT NULL, amount REAL NOT NULL, payment_date TEXT NOT NULL, payment_mode TEXT NOT NULL, status TEXT NOT NULL, FOREIGN KEY(loan_id) REFERENCES loans(id))''');
      await db.execute('CREATE INDEX idx_books_title ON books(title)');
      await db.execute('CREATE INDEX idx_loans_status ON loans(status)');
      final now = DateTime.now().toIso8601String();
      for (final u in [
        ['admin','Admin@123','Administrator','ADMIN'],
        ['librarian','Lib@123','Demo Librarian','LIBRARIAN'],
        ['student','Student@123','Demo Student','STUDENT'],
      ]) {
        await db.insert('users', {'username':u[0], 'password_hash':hash(u[1]), 'full_name':u[2], 'role':u[3], 'created_at':now});
      }
      final sid = await db.insert('students', {'register_number':'DEMO001','name':'Demo Student','email':'student@example.com','department':'CSE','year':'2','section':'A','created_at':now});
      await db.update('users', {'student_id':sid}, where:'username = ?', whereArgs:['student']);
      await db.insert('books', {'book_code':'BK001','title':'Introduction to Algorithms','author':'Thomas H. Cormen','publisher':'MIT Press','isbn':'9780262046305','category':'Computer Science','edition':'4th','publication_year':2022,'total_copies':5,'available_copies':5,'shelf_number':'CS-A1','description':'A foundational algorithms textbook.','created_at':now});
      await db.insert('books', {'book_code':'BK002','title':'Clean Code','author':'Robert C. Martin','publisher':'Prentice Hall','isbn':'9780132350884','category':'Programming','edition':'1st','publication_year':2008,'total_copies':3,'available_copies':3,'shelf_number':'CS-B2','description':'A handbook of agile software craftsmanship.','created_at':now});
    });
    return _db!;
  }
  Future<Map<String,dynamic>?> login(String username, String password) async {
    final db = await database;
    final rows = await db.query('users', where:'username = ? AND password_hash = ? AND is_active = 1', whereArgs:[username.trim(), hash(password)]);
    return rows.isEmpty ? null : rows.first;
  }
  Future<List<Map<String,dynamic>>> books({String search = ''}) async {
    final db = await database;
    return db.query('books', where: search.isEmpty ? null : 'title LIKE ? OR author LIKE ? OR book_code LIKE ? OR isbn LIKE ?', whereArgs: search.isEmpty ? null : ['%$search%','%$search%','%$search%','%$search%'], orderBy:'title COLLATE NOCASE');
  }
  Future<void> saveBook(Map<String,dynamic> b, {int? id}) async {
    final db = await database;
    if (id == null) { await db.insert('books', {...b, 'created_at':DateTime.now().toIso8601String()}); }
    else { await db.update('books', b, where:'id = ?', whereArgs:[id]); }
  }
  Future<List<Map<String,dynamic>>> students() async => (await database).query('students', orderBy:'name');
  Future<void> addStudent(Map<String,dynamic> s) async => (await database).insert('students', {...s, 'created_at':DateTime.now().toIso8601String()});
  Future<List<Map<String,dynamic>>> loans({String? status}) async => (await database).rawQuery('''SELECT l.*, b.title, b.book_code, s.name AS student_name, s.register_number FROM loans l JOIN books b ON b.id=l.book_id JOIN students s ON s.id=l.student_id ${status == null ? '' : 'WHERE l.status = ?'} ORDER BY l.id DESC''', status == null ? [] : [status]);
  Future<Map<String,dynamic>> stats() async {
    final db = await database;
    Future<int> count(String table, [String? where]) async => Sqflite.firstIntValue(await db.rawQuery('SELECT COUNT(*) FROM $table ${where ?? ''}')) ?? 0;
    return {'books':await count('books'),'students':await count('students'),'available':Sqflite.firstIntValue(await db.rawQuery('SELECT COALESCE(SUM(available_copies),0) FROM books')) ?? 0,'issued':await count('loans', "WHERE status='ISSUED'")};
  }
  Future<void> issueBook(int bookId, int studentId) async {
    final db = await database;
    await db.transaction((txn) async {
      final rows = await txn.query('books', where:'id=?', whereArgs:[bookId]);
      if (rows.isEmpty || (rows.first['available_copies'] as int) < 1) throw Exception('No copies available.');
      final active = await txn.query('loans', where:'book_id=? AND student_id=? AND status=?', whereArgs:[bookId,studentId,'ISSUED']);
      if (active.isNotEmpty) throw Exception('This student already has an active loan for this book.');
      final now = DateTime.now();
      await txn.insert('loans', {'book_id':bookId,'student_id':studentId,'issue_date':now.toIso8601String(),'due_date':now.add(const Duration(days:14)).toIso8601String(),'fine':0,'status':'ISSUED'});
      await txn.update('books', {'available_copies':(rows.first['available_copies'] as int)-1}, where:'id=?', whereArgs:[bookId]);
    });
  }
  Future<double> returnLoan(int loanId) async {
    final db = await database;
    return db.transaction((txn) async {
      final rows = await txn.query('loans', where:'id=? AND status=?', whereArgs:[loanId,'ISSUED']);
      if (rows.isEmpty) throw Exception('Loan is not active or was already returned.');
      final loan = rows.first;
      final now = DateTime.now();
      final due = DateTime.parse(loan['due_date'] as String);
      final days = now.isAfter(due) ? now.difference(DateTime(due.year,due.month,due.day)).inDays : 0;
      final fine = days * 2.0;
      await txn.update('loans', {'return_date':now.toIso8601String(),'fine':fine,'status':'RETURNED'}, where:'id=?', whereArgs:[loanId]);
      await txn.rawUpdate('UPDATE books SET available_copies = available_copies + 1 WHERE id=?',[loan['book_id']]);
      return fine;
    });
  }
}
