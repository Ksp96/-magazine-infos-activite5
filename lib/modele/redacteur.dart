/// Modèle représentant un rédacteur du magazine "Magazine Infos".
class Redacteur {
  int? id;
  String nom;
  String prenom;
  String email;

  /// Constructeur complet (utilisé quand on récupère un rédacteur
  /// déjà existant depuis la base de données, avec son id).
  Redacteur({
    required this.id,
    required this.nom,
    required this.prenom,
    required this.email,
  });

  /// Constructeur sans id (utilisé avant l'insertion en base,
  /// car l'id est généré automatiquement par SQLite -
  /// AUTOINCREMENT).
  Redacteur.sansId({
    required this.nom,
    required this.prenom,
    required this.email,
  }) : id = null;

  /// Convertit l'objet Redacteur en Map pour pouvoir l'insérer
  /// ou le mettre à jour dans la base SQLite.
  /// Les clés doivent correspondre exactement aux noms de colonnes
  /// de la table "redacteurs".
  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'nom': nom,
      'prenom': prenom,
      'email': email,
    };
    // On n'inclut l'id que s'il existe déjà (cas d'une mise à jour).
    if (id != null) {
      map['id'] = id;
    }
    return map;
  }

  /// Reconstruit un objet Redacteur à partir d'une ligne (Map)
  /// récupérée depuis la base de données.
  factory Redacteur.fromMap(Map<String, dynamic> map) {
    return Redacteur(
      id: map['id'] as int?,
      nom: map['nom'] as String,
      prenom: map['prenom'] as String,
      email: map['email'] as String,
    );
  }

  @override
  String toString() {
    return 'Redacteur{id: $id, nom: $nom, prenom: $prenom, email: $email}';
  }
}
