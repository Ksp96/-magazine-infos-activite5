import 'package:flutter/material.dart';
import '../modele/redacteur.dart';
import '../services/database_manager.dart';

/// Écran principal de gestion des rédacteurs.
/// Permet d'ajouter, afficher, modifier et supprimer des rédacteurs.
class RedacteurInterface extends StatefulWidget {
  const RedacteurInterface({super.key});

  @override
  State<RedacteurInterface> createState() => _RedacteurInterfaceState();
}

class _RedacteurInterfaceState extends State<RedacteurInterface> {
  // Gestionnaire de la base de données locale.
  final DatabaseManager _databaseManager = DatabaseManager();

  // Contrôleurs pour les champs de saisie (zone d'ajout en haut).
  final TextEditingController _nomController = TextEditingController();
  final TextEditingController _prenomController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();

  // Liste des rédacteurs affichée à l'écran.
  List<Redacteur> _redacteurs = [];

  @override
  void initState() {
    super.initState();
    // Au démarrage du widget, on charge automatiquement les
    // rédacteurs déjà enregistrés dans la base.
    _chargerRedacteurs();
  }

  /// Récupère tous les rédacteurs depuis la base et met à jour l'état.
  Future<void> _chargerRedacteurs() async {
    final liste = await _databaseManager.getAllRedacteurs();
    setState(() {
      _redacteurs = liste;
    });
  }

  /// Ajoute un nouveau rédacteur à partir des champs saisis.
  Future<void> _ajouterRedacteur() async {
    final nom = _nomController.text.trim();
    final prenom = _prenomController.text.trim();
    final email = _emailController.text.trim();

    // Validation simple : aucun champ ne doit être vide.
    if (nom.isEmpty || prenom.isEmpty || email.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez remplir tous les champs.')),
      );
      return;
    }

    final nouveauRedacteur = Redacteur.sansId(
      nom: nom,
      prenom: prenom,
      email: email,
    );

    await _databaseManager.insertRedacteur(nouveauRedacteur);

    // On vide les champs et on rafraîchit la liste affichée.
    _nomController.clear();
    _prenomController.clear();
    _emailController.clear();

    await _chargerRedacteurs();
  }

  /// Ouvre une boîte de dialogue pour modifier un rédacteur existant.
  Future<void> _modifierRedacteur(Redacteur redacteur) async {
    final nomController = TextEditingController(text: redacteur.nom);
    final prenomController = TextEditingController(text: redacteur.prenom);
    final emailController = TextEditingController(text: redacteur.email);

    await showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Modifier Rédacteur'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nomController,
                decoration: const InputDecoration(labelText: 'Nouveau Nom'),
              ),
              TextField(
                controller: prenomController,
                decoration: const InputDecoration(labelText: 'Nouveau Prénom'),
              ),
              TextField(
                controller: emailController,
                decoration: const InputDecoration(labelText: 'Nouvel Email'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Annuler'),
            ),
            TextButton(
              onPressed: () async {
                final redacteurModifie = Redacteur(
                  id: redacteur.id,
                  nom: nomController.text.trim(),
                  prenom: prenomController.text.trim(),
                  email: emailController.text.trim(),
                );

                await _databaseManager.updateRedacteur(redacteurModifie);

                if (context.mounted) {
                  Navigator.of(context).pop();
                }
                await _chargerRedacteurs();
              },
              child: const Text('Enregistrer'),
            ),
          ],
        );
      },
    );
  }

  /// Affiche une boîte de dialogue de confirmation avant de
  /// supprimer un rédacteur.
  Future<void> _supprimerRedacteur(Redacteur redacteur) async {
    await showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Confirmer la suppression'),
          content: Text(
            'Voulez-vous vraiment supprimer ${redacteur.nom} ${redacteur.prenom} ?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Annuler'),
            ),
            TextButton(
              onPressed: () async {
                await _databaseManager.deleteRedacteur(redacteur.id!);
                if (context.mounted) {
                  Navigator.of(context).pop();
                }
                await _chargerRedacteurs();
              },
              child: const Text('Supprimer'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestion des rédacteurs'),
        centerTitle: true,
        backgroundColor: Colors.lime,
        leading: IconButton(
          icon: const Icon(Icons.menu),
          onPressed: () {},
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {},
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Zone supérieure : champs de saisie.
            TextField(
              controller: _nomController,
              decoration: const InputDecoration(labelText: 'Nom'),
            ),
            TextField(
              controller: _prenomController,
              decoration: const InputDecoration(labelText: 'Prénom'),
            ),
            TextField(
              controller: _emailController,
              decoration: const InputDecoration(labelText: 'Email'),
            ),
            const SizedBox(height: 12),

            // Bouton d'ajout.
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.lime,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: _ajouterRedacteur,
                icon: const Icon(Icons.add),
                label: const Text('Ajouter un Rédacteur'),
              ),
            ),
            const SizedBox(height: 16),

            // Zone inférieure : liste des rédacteurs enregistrés.
            Expanded(
              child: _redacteurs.isEmpty
                  ? const Center(
                      child: Text('Aucun rédacteur enregistré pour le moment.'),
                    )
                  : ListView.builder(
                      itemCount: _redacteurs.length,
                      itemBuilder: (context, index) {
                        final redacteur = _redacteurs[index];
                        return Card(
                          child: ListTile(
                            title: Text('${redacteur.nom} ${redacteur.prenom}'),
                            subtitle: Text(redacteur.email),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.delete,
                                      color: Colors.grey),
                                  onPressed: () =>
                                      _supprimerRedacteur(redacteur),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.edit,
                                      color: Colors.grey),
                                  onPressed: () =>
                                      _modifierRedacteur(redacteur),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _nomController.dispose();
    _prenomController.dispose();
    _emailController.dispose();
    super.dispose();
  }
}
