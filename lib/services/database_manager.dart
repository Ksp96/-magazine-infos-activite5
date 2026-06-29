import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../modele/redacteur.dart';

/// Classe responsable de toutes les opérations sur la base de
/// données locale SQLite : création, lecture, mise à jour et
/// suppression des rédacteurs (CRUD).
class DatabaseManager {
  // Instance unique de la base de données (singleton simple).
  static Database? _database;

  /// Retourne la base de données, en l'initialisant si besoin.
  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }
    _database = await initialisation();
    return _database!;
  }

  /// Initialise la base de données SQLite et crée la table
  /// "redacteurs" si elle n'existe pas encore.
  Future<Database> initialisation() async {
    final cheminBase = await getDatabasesPath();
    final chemin = join(cheminBase, 'redacteurs.db');

    return openDatabase(
      chemin,
      version: 1,
      onCreate: (Database db, int version) async {
        await db.execute('''
          CREATE TABLE redacteurs(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            nom TEXT,
            prenom TEXT,
            email TEXT
          )
        ''');
      },
    );
  }

  /// Récupère tous les rédacteurs enregistrés dans la base.
  Future<List<Redacteur>> getAllRedacteurs() async {
    final db = await database;
    final List<Map<String, dynamic>> resultats = await db.query('redacteurs');

    // On transforme chaque ligne (Map) en objet Redacteur.
    return resultats.map((ligne) => Redacteur.fromMap(ligne)).toList();
  }

  /// Insère un nouveau rédacteur dans la base de données.
  /// L'id est généré automatiquement par SQLite.
  Future<int> insertRedacteur(Redacteur redacteur) async {
    final db = await database;
    return db.insert(
      'redacteurs',
      redacteur.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Met à jour les informations d'un rédacteur existant,
  /// en se basant sur son id.
  Future<int> updateRedacteur(Redacteur redacteur) async {
    final db = await database;
    return db.update(
      'redacteurs',
      redacteur.toMap(),
      where: 'id = ?',
      whereArgs: [redacteur.id],
    );
  }

  /// Supprime un rédacteur de la base de données à partir de son id.
  Future<int> deleteRedacteur(int id) async {
    final db = await database;
    return db.delete(
      'redacteurs',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
