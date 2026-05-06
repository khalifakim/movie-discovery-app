import 'package:movie/models/movie_data.dart'; // Importation du modèle MovieData
import 'package:sqflite/sqflite.dart'; // Importation de la bibliothèque sqflite pour la gestion de la base de données SQLite
import 'package:path/path.dart'; // Importation de la bibliothèque path pour gérer les chemins de fichiers

// Classe DbHelperDownload pour gérer les opérations de base de données
class DbHelperDownload {
  static final DbHelperDownload _instance = DbHelperDownload._internal();
  factory DbHelperDownload() => _instance;
  DbHelperDownload._internal();
  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }

  Future<Database> _initDB() async {
    String path = join(await getDatabasesPath(), 'movies.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE movies(
        id INTEGER PRIMARY KEY,
        originalTitle TEXT,
        overview TEXT,
        posterPath TEXT,
        releaseDate TEXT,
        voteAverage TEXT
      )
    ''');
  }

  Future<void> insertMovie(MovieData movie) async {
    final db = await database;
    await db.insert('movies', movie.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<MovieData>> getAllMovies() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('movies');
    return List.generate(maps.length, (i) => MovieData.fromMap(maps[i]));
  }

  Future<void> deleteMovie(int id) async {
    final db = await database;
    await db.delete('movies', where: 'id = ?', whereArgs: [id]);
  }
}

