import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../data/recipe_data.dart';
import 'create_recipe_page.dart';
import 'recipe_detail_page.dart';
import '../repositories/favorite_recipe_repository.dart';
import '../repositories/firestore_recipe_repository.dart';

const _bg = Color(0xFF0D0D0D);
const _surface = Color(0xFF1A1A1A);
const _border = Color(0xFF2E2E2E);
const _brown = Color(0xFFC69B6D);
const _brownDim = Color(0xFF8A6A4A);
const _textPri = Color(0xFFF0EBE3);
const _textSec = Color(0xFF6B6B6B);

class RecipesPage extends StatefulWidget {
  const RecipesPage({super.key});

  @override
  State<RecipesPage> createState() => _RecipesPageState();
}

class _RecipesPageState extends State<RecipesPage> {
  String searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final filteredRecipes = recipes
        .where((r) => r.name.toLowerCase().contains(searchQuery.toLowerCase()))
        .toList();

    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── App bar label
                  const Text(
                    'BREWMATE',
                    style: TextStyle(
                      fontSize: 13,
                      letterSpacing: 6,
                      color: _textSec,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // ── Heading + Add button
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const Text(
                        'Recipes',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w500,
                          color: _textPri,
                        ),
                      ),
                      _AddButton(
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const CreateRecipePage(),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // ── Search bar
                  _SearchBar(onChanged: (v) => setState(() => searchQuery = v)),
                  const SizedBox(height: 20),
                ],
              ),
            ),

            // ── Scrollable list
            Expanded(
              child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream: FirestoreRecipeRepository.streamAll(),
                builder: (context, snapshot) {
                  final myRecipes = snapshot.hasData ? snapshot.data!.docs : [];

                  return ListView(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 110),
                    children: [
                      // ── Built-in section
                      _SectionHeader(
                        title: 'Built-in Recipes',
                        count: filteredRecipes.length,
                      ),
                      const SizedBox(height: 12),

                      if (filteredRecipes.isEmpty)
                        const _EmptyState(message: 'No built-in recipe found')
                      else
                        ...filteredRecipes.map(
                          (recipe) => _BuiltinRecipeCard(
                            recipe: recipe,
                            isFavorite: FavoriteRecipeRepository.isFavorite(
                              recipe.name,
                            ),
                            onFavTap: () => setState(
                              () =>
                                  FavoriteRecipeRepository.toggle(recipe.name),
                            ),
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    RecipeDetailPage(recipe: recipe),
                              ),
                            ),
                          ),
                        ),

                      const SizedBox(height: 24),

                      // ── My Recipes section
                      _SectionHeader(
                        title: 'My Recipes',
                        count: myRecipes.length,
                      ),
                      const SizedBox(height: 12),

                      if (myRecipes.isEmpty)
                        const _EmptyState(message: 'No custom recipes yet')
                      else
                        ...myRecipes.map((doc) {
                          final data = doc.data();
                          return _MyRecipeCard(
                            docId: doc.id,
                            data: data,
                            onEdit: () =>
                                _showEditDialog(context, doc.id, data),
                            onDelete: () => _showDeleteDialog(context, doc.id),
                          );
                        }),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Edit dialog
  Future<void> _showEditDialog(
    BuildContext context,
    String docId,
    Map<String, dynamic> data,
  ) async {
    final nameCtrl = TextEditingController(text: data['name']);
    final coffeeCtrl = TextEditingController(text: data['coffee'].toString());
    final waterCtrl = TextEditingController(text: data['water'].toString());

    final result = await showDialog<bool>(
      context: context,
      builder: (_) => _DarkDialog(
        title: 'Edit Recipe',
        nameCtrl: nameCtrl,
        coffeeCtrl: coffeeCtrl,
        waterCtrl: waterCtrl,
      ),
    );

    if (result == true) {
      await FirestoreRecipeRepository.update(
        documentId: docId,
        name: nameCtrl.text,
        coffee: int.tryParse(coffeeCtrl.text) ?? 0,
        water: int.tryParse(waterCtrl.text) ?? 0,
      );
    }
  }

  // ── Delete dialog
  Future<void> _showDeleteDialog(BuildContext context, String docId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: _surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Delete Recipe',
          style: TextStyle(
            color: _textPri,
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
        content: const Text(
          'Delete this recipe permanently?',
          style: TextStyle(color: _textSec, fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel', style: TextStyle(color: _textSec)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Delete',
              style: TextStyle(color: Color(0xFFE05A5A)),
            ),
          ),
        ],
      ),
    );

    if (confirm == true) await FirestoreRecipeRepository.delete(docId);
  }
}

// ─── Add Button ───────────────────────────────────────────────
class _AddButton extends StatelessWidget {
  final VoidCallback onTap;
  const _AddButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: _brown.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _brown.withValues(alpha: 0.3), width: 0.5),
        ),
        child: const Icon(Icons.add_rounded, size: 18, color: _brown),
      ),
    );
  }
}

// ─── Search Bar ───────────────────────────────────────────────
class _SearchBar extends StatelessWidget {
  final ValueChanged<String> onChanged;
  const _SearchBar({required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _border, width: 0.5),
      ),
      child: TextField(
        onChanged: onChanged,
        style: const TextStyle(fontSize: 13, color: _textPri),
        decoration: const InputDecoration(
          hintText: 'Search recipe...',
          hintStyle: TextStyle(color: Color(0xFF444444), fontSize: 13),
          prefixIcon: Icon(
            Icons.search_rounded,
            size: 18,
            color: Color(0xFF555555),
          ),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(vertical: 12),
        ),
      ),
    );
  }
}

// ─── Section Header ───────────────────────────────────────────
class _SectionHeader extends StatelessWidget {
  final String title;
  final int count;
  const _SectionHeader({required this.title, required this.count});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title.toUpperCase(),
          style: const TextStyle(
            fontSize: 11,
            letterSpacing: 1,
            color: _textSec,
            fontWeight: FontWeight.w500,
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color: _brown.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            '$count',
            style: const TextStyle(fontSize: 11, color: _brown),
          ),
        ),
      ],
    );
  }
}

// ─── Empty State ──────────────────────────────────────────────
class _EmptyState extends StatelessWidget {
  final String message;
  const _EmptyState({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: _border,
          width: 0.5,
          style: BorderStyle.solid,
        ),
      ),
      child: Center(
        child: Text(
          message,
          style: const TextStyle(fontSize: 13, color: _textSec),
        ),
      ),
    );
  }
}

// ─── Built-in Recipe Card ─────────────────────────────────────
class _BuiltinRecipeCard extends StatelessWidget {
  final dynamic recipe;
  final bool isFavorite;
  final VoidCallback onFavTap;
  final VoidCallback onTap;

  const _BuiltinRecipeCard({
    required this.recipe,
    required this.isFavorite,
    required this.onFavTap,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: _surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _border, width: 0.5),
        ),
        child: Row(
          children: [
            // Icon
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: _brown.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(Icons.coffee_rounded, size: 20, color: _brown),
            ),
            const SizedBox(width: 12),

            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    recipe.name,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: _textPri,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${recipe.coffee}g · ${recipe.water}ml',
                    style: const TextStyle(fontSize: 11, color: _textSec),
                  ),
                ],
              ),
            ),

            // Favorite button
            GestureDetector(
              onTap: onFavTap,
              child: Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: isFavorite
                      ? _brown.withValues(alpha: 0.12)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  isFavorite
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  size: 16,
                  color: isFavorite ? _brown : const Color(0xFF444444),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── My Recipe Card ───────────────────────────────────────────
class _MyRecipeCard extends StatelessWidget {
  final String docId;
  final Map<String, dynamic> data;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _MyRecipeCard({
    required this.docId,
    required this.data,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _border, width: 0.5),
      ),
      child: Row(
        children: [
          // Icon (berbeda warna dari built-in)
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: _brownDim.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.auto_awesome_rounded,
              size: 18,
              color: _brownDim,
            ),
          ),
          const SizedBox(width: 12),

          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  data['name'] ?? '',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: _textPri,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '${data['coffee']}g · ${data['water']}ml',
                  style: const TextStyle(fontSize: 11, color: _textSec),
                ),
              ],
            ),
          ),

          // Edit & Delete
          Row(
            children: [
              _SmallActionBtn(
                icon: Icons.edit_rounded,
                color: const Color(0xFF6B8AAA),
                onTap: onEdit,
              ),
              const SizedBox(width: 6),
              _SmallActionBtn(
                icon: Icons.delete_outline_rounded,
                color: const Color(0xFFAA6B6B),
                onTap: onDelete,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SmallActionBtn extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _SmallActionBtn({
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(9),
          border: Border.all(color: color.withValues(alpha: 0.2), width: 0.5),
        ),
        child: Icon(icon, size: 14, color: color),
      ),
    );
  }
}

// ─── Edit Dialog (dark styled) ────────────────────────────────
class _DarkDialog extends StatelessWidget {
  final String title;
  final TextEditingController nameCtrl, coffeeCtrl, waterCtrl;

  const _DarkDialog({
    required this.title,
    required this.nameCtrl,
    required this.coffeeCtrl,
    required this.waterCtrl,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: _surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text(
        title,
        style: const TextStyle(
          color: _textPri,
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _dialogField(controller: nameCtrl, label: 'Recipe Name'),
            const SizedBox(height: 12),
            _dialogField(
              controller: coffeeCtrl,
              label: 'Coffee (g)',
              isNumber: true,
            ),
            const SizedBox(height: 12),
            _dialogField(
              controller: waterCtrl,
              label: 'Water (ml)',
              isNumber: true,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancel', style: TextStyle(color: _textSec)),
        ),
        GestureDetector(
          onTap: () => Navigator.pop(context, true),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: _brown,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Text(
              'Save',
              style: TextStyle(
                fontSize: 13,
                color: Color(0xFF1A0F00),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _dialogField({
    required TextEditingController controller,
    required String label,
    bool isNumber = false,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: _bg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _border, width: 0.5),
      ),
      child: TextField(
        controller: controller,
        keyboardType: isNumber ? TextInputType.number : TextInputType.text,
        style: const TextStyle(fontSize: 13, color: _textPri),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(fontSize: 11, color: _textSec),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 12,
          ),
        ),
      ),
    );
  }
}
