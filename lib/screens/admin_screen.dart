import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../widgets/header_widget.dart';
import '../widgets/bottom_navbar_widget.dart';

import '../models/proprietaire_modele.dart';
import '../repositories/admin_repository.dart'; // contient adminRepositoryProvider

class AdminProprietairesScreen extends ConsumerStatefulWidget {
  const AdminProprietairesScreen({super.key});

  @override
  ConsumerState<AdminProprietairesScreen> createState() =>
      _AdminProprietairesScreenState();
}

class _AdminProprietairesScreenState
    extends ConsumerState<AdminProprietairesScreen> {
  final _searchCtrl = TextEditingController();
  Future<List<Proprietaire>>? _future;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() {
    final repo = ref.read(adminRepositoryProvider);
    final f = repo.fetchProprietaires(); // async hors setState ✅
    setState(() {
      _future = f; // ✅ setState retourne void
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _openCreateDialog() async {
    final result = await showDialog<_OwnerFormResult>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const _OwnerFormDialog(),
    );

    if (!mounted || result == null) return;

    try {
      final repo = ref.read(adminRepositoryProvider);

      await repo.addProprietaire(
        nom: result.nom,
        prenom: result.prenom,
        phone: result.phone,
        email: result.email,
        password: result.password,
        adresse: result.adresse,
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("✅ Propriétaire ajouté")),
      );

      _reload();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("❌ Erreur ajout: $e")),
      );
    }
  }

  Future<void> _openEditDialog(Proprietaire p) async {
    final result = await showDialog<_OwnerFormResult>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _OwnerFormDialog(proprietary: p),
    );

    if (!mounted || result == null) return;

    try {
      final repo = ref.read(adminRepositoryProvider);

      await repo.updateProprietaire(
        uid: p.id,
        nom: result.nom,
        prenom: result.prenom,
        phone: result.phone,
        adresse: result.adresse,
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("✅ Propriétaire modifié")),
      );

      _reload();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("❌ Erreur modification: $e")),
      );
    }
  }

  Future<void> _confirmDelete(Proprietaire p) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Supprimer ?"),
        content: Text("Supprimer ${p.nom} ${p.prenom} ?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Annuler"),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Supprimer"),
          ),
        ],
      ),
    );

    if (!mounted || ok != true) return;

    try {
      final repo = ref.read(adminRepositoryProvider);

      // ⚠️ p.id doit exister dans ton modèle
      await repo.deleteProprietaire(p.id);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("🗑️ Propriétaire supprimé")),
      );

      _reload();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("❌ Erreur suppression: $e")),
      );
    }
  }

  List<Proprietaire> _filter(List<Proprietaire> data) {
    final q = _searchCtrl.text.trim().toLowerCase();
    if (q.isEmpty) return data;

    return data.where((p) {
      final fullName = "${p.nom} ${p.prenom}".toLowerCase();
      return fullName.contains(q) ||
          (p.phone ?? "").toLowerCase().contains(q) ||
          (p.email ?? "").toLowerCase().contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
      child: Column(
        children: [
          const HeaderWidget(),
          Expanded(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: TextField(
                    controller: _searchCtrl,
                    onChanged: (_) {
                      setState(() {}); // ✅ synchrone
                    },
                    decoration: InputDecoration(
                      hintText: "Rechercher (nom, téléphone, email)...",
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _searchCtrl.text.isEmpty
                          ? null
                          : IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                setState(() {
                                  _searchCtrl.clear(); // ✅ synchrone
                                });
                              },
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                    ),
                  ),
                ),
                Expanded(
                  child: FutureBuilder<List<Proprietaire>>(
                    future: _future,
                    builder: (context, snap) {
                      if (snap.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      if (snap.hasError) {
                        return Center(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text("❌ Erreur: ${snap.error}"),
                                const SizedBox(height: 10),
                                FilledButton(
                                  onPressed: _reload,
                                  child: const Text("Réessayer"),
                                ),
                              ],
                            ),
                          ),
                        );
                      }

                      final data = snap.data ?? [];
                      final list = _filter(data);

                      if (list.isEmpty) {
                        return const Center(child: Text("Aucun propriétaire."));
                      }

                      return ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
                        itemCount: list.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (_, i) {
                          final p = list[i];
                          return Card(
                            elevation: 1,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: ListTile(
                              title: Text(
                                "${p.nom} ${p.prenom}",
                                style: const TextStyle(fontWeight: FontWeight.w700),
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const SizedBox(height: 4),
                                  if ((p.phone ?? "").trim().isNotEmpty)
                                    Text("📞 ${p.phone}"),
                                  if ((p.email ?? "").trim().isNotEmpty)
                                    Text("✉️ ${p.email}"),
                                  if ((p.adresse ?? "").trim().isNotEmpty)
                                    Text("📍 ${p.adresse}"),
                                ],
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    tooltip: "Modifier",
                                    icon: const Icon(Icons.edit, color: Colors.blue),
                                    onPressed: () => _openEditDialog(p),
                                  ),
                                  IconButton(
                                    tooltip: "Supprimer",
                                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                                    onPressed: () => _confirmDelete(p),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                )
              ]
            )
          ),
        ]
      ),
    ),
      floatingActionButton: FloatingActionButton(
        onPressed: _openCreateDialog,
        backgroundColor: Colors.indigo,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      bottomNavigationBar: const BottomNavbarWidget(activeTab: ''),
    );
  }
}

// -----------------------------------------------------------------------------
// Dialog Formulaire (CREATE)
// -----------------------------------------------------------------------------
class _OwnerFormDialog extends StatefulWidget {
  final Proprietaire? proprietary; // Si null => Création, sinon => Edition

  const _OwnerFormDialog({this.proprietary});

  @override
  State<_OwnerFormDialog> createState() => _OwnerFormDialogState();
}

class _OwnerFormDialogState extends State<_OwnerFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nom;
  late TextEditingController _prenom;
  late TextEditingController _phone;
  late TextEditingController _email;
  late TextEditingController _password;
  late TextEditingController _adresse;

  @override
  void initState() {
    super.initState();
    final p = widget.proprietary;
    _nom = TextEditingController(text: p?.nom ?? '');
    _prenom = TextEditingController(text: p?.prenom ?? '');
    _phone = TextEditingController(text: p?.phone ?? '');
    _email = TextEditingController(text: p?.email ?? '');
    _password = TextEditingController();
    _adresse = TextEditingController(text: p?.adresse ?? '');
  }

  @override
  void dispose() {
    _nom.dispose();
    _prenom.dispose();
    _phone.dispose();
    _email.dispose();
    _password.dispose();
    _adresse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.proprietary == null ? "Ajouter un propriétaire" : "Modifier"),
      content: SizedBox(
        width: 420,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              children: [
                TextFormField(
                  controller: _nom,
                  decoration: const InputDecoration(labelText: "Nom *"),
                  validator: (v) =>
                  (v == null || v.trim().length < 2) ? "Nom invalide" : null,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _prenom,
                  decoration: const InputDecoration(labelText: "Prénom *"),
                  validator: (v) => (v == null || v.trim().length < 2)
                      ? "Prénom invalide"
                      : null,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _phone,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(labelText: "Téléphone *"),
                  validator: (v) => (v == null || v.trim().length < 6)
                      ? "Téléphone invalide"
                      : null,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(labelText: "Email"),
                ),
                if (widget.proprietary == null) ...[
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _password,
                    obscureText: true,
                    decoration: const InputDecoration(labelText: "Mot de passe *"),
                    validator: (v) => (v == null || v.length < 6)
                        ? "Mot de passe trop court (min 6)"
                        : null,
                  ),
                ],
                const SizedBox(height: 10),
                TextFormField(
                  controller: _adresse,
                  decoration: const InputDecoration(labelText: "Adresse"),
                  maxLines: 2,
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text("Annuler"),
        ),
        FilledButton(
          onPressed: () {
            if (!_formKey.currentState!.validate()) return;

            Navigator.pop(
              context,
              _OwnerFormResult(
                nom: _nom.text.trim(),
                prenom: _prenom.text.trim(),
                phone: _phone.text.trim(),
                email: _email.text.trim(),
                password: _password.text.trim(),
                adresse: _adresse.text.trim(),
              ),
            );
          },
          child: const Text("Ajouter"),
        ),
      ],
    );
  }
}

class _OwnerFormResult {
  final String nom;
  final String prenom;
  final String phone;
  final String email;
  final String password;
  final String adresse;

  _OwnerFormResult({
    required this.nom,
    required this.prenom,
    required this.phone,
    required this.email,
    required this.password,
    required this.adresse,
  });
}
