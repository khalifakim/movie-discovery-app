import 'package:movie/models/comment.dart'; // Importation du modèle de commentaire
import 'package:sqflite/sqflite.dart'; // Importation de la bibliothèque sqflite pour la gestion de la base de données SQLite
import 'package:path/path.dart'; // Importation de la bibliothèque path pour gérer les chemins de fichiers

// Classe pour gérer les critiques de films dans une base de données
class DBHelperCritiques {
  // Instance unique de la classe (Singleton)
  static final DBHelperCritiques _instance = DBHelperCritiques._internal();

  // Factory pour retourner l'instance unique de la classe
  factory DBHelperCritiques() => _instance;

  // Variable pour stocker l'instance de la base de données
  static Database? _database;

  // Constructeur interne
  DBHelperCritiques._internal();

  // Getter asynchrone pour accéder à la base de données
  Future<Database> get database async {
    // Si la base de données est déjà initialisée, retourne cette instance
    if (_database != null) return _database!;
    // Sinon, initialise la base de données
    _database = await _initDatabase();
    return _database!;
  }

  // Méthode privée pour initialiser la base de données
  Future<Database> _initDatabase() async {
    // Définit le chemin pour la base de données en utilisant le chemin des bases de données de l'appareil
    String path = join(await getDatabasesPath(), 'comments.db');
    // Ouvre ou crée la base de données
    return await openDatabase(
      path,
      version: 1, // Version de la base de données
      // Callback appelé lors de la création de la base de données
      onCreate: (db, version) {
        return db.execute(
          // Exécute une commande SQL pour créer la table 'comments'
          'CREATE TABLE comments(filmId INTEGER, text TEXT)',
        );
      },
    );
  }

  // Méthode pour insérer un commentaire dans la base de données
  Future<void> insertComment(Comment comment) async {
    // Obtient l'instance de la base de données
    final db = await database;
    // Insère le commentaire en utilisant le modèle Comment
    await db.insert(
      'comments', // Nom de la table
      comment.toMap(), // Conversion du commentaire en map pour l'insertion
      conflictAlgorithm: ConflictAlgorithm.replace, // Remplace l'entrée en cas de conflit
    );
  }

  // Méthode pour récupérer les commentaires associés à un film donné
  Future<List<Comment>> getComments(int filmId) async {
    // Obtient l'instance de la base de données
    final db = await database;
    // Exécute une requête pour obtenir les commentaires liés à l'identifiant du film
    final List<Map<String, dynamic>> maps = await db.query(
      'comments', // Nom de la table
      where: 'filmId = ?', // Condition pour filtrer les résultats
      whereArgs: [filmId], // Arguments de la condition
    );

    // Transforme la liste de maps en liste d'objets Comment
    return List.generate(maps.length, (i) {
      return Comment(
        filmId: maps[i]['filmId'], // Récupère l'identifiant du film
        text: maps[i]['text'], // Récupère le texte du commentaire
      );
    });
  }

  // Méthode pour supprimer tous les commentaires d'un film donné
  Future<void> deleteAllComments(int movieId) async {
    // Obtient l'instance de la base de données
    final db = await database; 
    // Exécute une requête pour supprimer les commentaires associés à l'identifiant du film
    await db.delete(
      'comments', // Nom de la table de commentaires
      where: 'filmId = ?', // Condition pour filtrer les entrées à supprimer
      whereArgs: [movieId], // Arguments de la condition
    );
  }
}
