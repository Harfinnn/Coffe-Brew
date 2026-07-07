import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../data/recipe_data.dart';
import 'recipe_detail_page.dart';
import '../repositories/favorite_recipe_repository.dart';
import '../repositories/firestore_brew_history_repository.dart';

// ─── Warna tema ───────────────────────────────────────────────
const _bg = Color(0xFF0D0D0D);
const _surface = Color(0xFF1A1A1A);
const _border = Color(0xFF2E2E2E);
const _brown = Color(0xFFC69B6D);
const _brownDim = Color(0xFF8A6A4A);
const _textPri = Color(0xFFF0EBE3);
const _textSec = Color(0xFF6B6B6B);
const _textMut = Color(0xFF5A5A5A);

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  @override
  Widget build(BuildContext context) {
    final favorites = FavoriteRecipeRepository.getAll();
    final favoriteRecipes = recipes
        .where((r) => favorites.contains(r.name))
        .toList();

    return Scaffold(
      backgroundColor: _bg,
      // Tidak pakai AppBar — pakai custom header di dalam scroll
      body: SafeArea(
        bottom: false, // biarkan konten tembus ke floating nav
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 110),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildAppBar(),
              const SizedBox(height: 20),
              _buildGreeting(),
              const SizedBox(height: 20),
              _buildStatRow(favorites.length),
              const SizedBox(height: 24),
              _buildSectionHeader('Quick Brew', 'See all'),
              const SizedBox(height: 12),
              _buildQuickBrewScroll(favoriteRecipes, context),
              const SizedBox(height: 24),
              _buildSectionHeader('Recent Brew', 'History'),
              const SizedBox(height: 12),
              _buildRecentBrew(),
            ],
          ),
        ),
      ),
    );
  }

  // ── App bar ──────────────────────────────────────────────────
  Widget _buildAppBar() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text(
          'BREWMATE',
          style: TextStyle(
            fontSize: 15,
            letterSpacing: 6,
            color: _textSec,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  // ── Greeting ─────────────────────────────────────────────────
  Widget _buildGreeting() {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Good Morning,',
          style: TextStyle(
            fontSize: 18,
            color: _textSec,
            fontWeight: FontWeight.w400,
          ),
        ),

        SizedBox(height: 4),

        Text(
          'Ari',
          style: TextStyle(
            fontSize: 36,
            fontWeight: FontWeight.bold,
            color: _brown,
            height: 1,
          ),
        ),

        SizedBox(height: 12),

        SizedBox(
          width: 260,
          child: Text(
            'Ready for your next brew today?',
            style: TextStyle(fontSize: 14, color: _textSec, height: 1.5),
          ),
        ),
      ],
    );
  }

  // ── Stat row ─────────────────────────────────────────────────
  Widget _buildStatRow(int favoriteCount) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirestoreBrewHistoryRepository.streamAll(),
      builder: (context, snap) {
        final total = snap.hasData ? snap.data!.docs.length : 0;
        return Row(
          children: [
            Expanded(
              child: _StatCard(
                icon: Icons.coffee_rounded,
                label: 'Total Brews',
                value: total.toString(),
                unit: 'all time',
                iconColor: _brown,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _StatCard(
                icon: Icons.favorite_border_rounded,
                label: 'Favorites',
                value: favoriteCount.toString(),
                unit: 'recipes saved',
                iconColor: _brownDim,
              ),
            ),
          ],
        );
      },
    );
  }

  // ── Section header ───────────────────────────────────────────
  Widget _buildSectionHeader(String title, String action) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: _textPri,
          ),
        ),
        Text(action, style: const TextStyle(fontSize: 11, color: _brown)),
      ],
    );
  }

  // ── Quick Brew horizontal scroll ─────────────────────────────
  Widget _buildQuickBrewScroll(
    List<dynamic> favoriteRecipes,
    BuildContext context,
  ) {
    if (favoriteRecipes.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: _surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _border, width: 0.5),
        ),
        child: const Text(
          'No favorite recipes yet',
          style: TextStyle(color: _textSec, fontSize: 13),
        ),
      );
    }

    return SizedBox(
      height: 190,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: favoriteRecipes.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (context, i) {
          final recipe = favoriteRecipes[i];
          return _QuickBrewCard(
            recipeName: recipe.name,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => RecipeDetailPage(recipe: recipe),
              ),
            ),
          );
        },
      ),
    );
  }

  // ── Recent brew ──────────────────────────────────────────────
  Widget _buildRecentBrew() {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirestoreBrewHistoryRepository.streamAll(),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: _brown, strokeWidth: 1.5),
          );
        }

        if (!snap.hasData || snap.data!.docs.isEmpty) {
          return Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: _border, width: 0.5),
            ),
            child: const Text(
              'No brew history yet',
              style: TextStyle(color: _textSec),
            ),
          );
        }

        final brew = snap.data!.docs.first.data();
        final rating = (brew['rating'] as num?)?.toInt() ?? 0;
        final notes = brew['notes']?.toString() ?? '';

        return _RecentBrewCard(
          recipeName: brew['recipeName'] ?? '',
          rating: rating,
          notes: notes,
        );
      },
    );
  }
}

// ─── Stat Card ────────────────────────────────────────────────
class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label, value, unit;
  final Color iconColor;

  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.unit,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _border, width: 0.6),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, size: 20, color: iconColor),
          ),
          const SizedBox(height: 14),
          Text(
            label.toUpperCase(),
            style: const TextStyle(
              fontSize: 10,
              letterSpacing: 1,
              color: _textSec,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.bold,
              color: _textPri,
              height: 1,
            ),
          ),
          const SizedBox(height: 4),
          Text(unit, style: const TextStyle(fontSize: 11, color: _textMut)),
        ],
      ),
    );
  }
}

// ─── Quick Brew Card ──────────────────────────────────────────
class _QuickBrewCard extends StatelessWidget {
  final String recipeName;
  final VoidCallback onTap;

  const _QuickBrewCard({required this.recipeName, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 145,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: _surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: _border, width: .6),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: _brown.withOpacity(.10),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(Icons.coffee_rounded, color: _brown, size: 24),
            ),
            const SizedBox(height: 14),
            Text(
              recipeName,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: _textPri,
                height: 1.35,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: _brown.withOpacity(.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                "Favorite",
                style: TextStyle(
                  fontSize: 10,
                  color: _brown,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Recent Brew Card ─────────────────────────────────────────
class _RecentBrewCard extends StatelessWidget {
  final String recipeName;
  final String notes;
  final int rating;

  const _RecentBrewCard({
    required this.recipeName,
    required this.rating,
    required this.notes,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _border, width: .6),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  recipeName,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: _textPri,
                  ),
                ),
              ),
              Row(
                children: List.generate(
                  5,
                  (i) => Icon(
                    i < rating
                        ? Icons.star_rounded
                        : Icons.star_outline_rounded,
                    size: 16,
                    color: i < rating ? _brown : const Color(0xFF3A3A3A),
                  ),
                ),
              ),
            ],
          ),
          if (notes.isNotEmpty) ...[
            const SizedBox(height: 14),
            const Divider(color: Color(0xFF2A2A2A), height: 1),
            const SizedBox(height: 14),
            Text(
              notes,
              style: const TextStyle(
                fontSize: 13,
                color: _textSec,
                height: 1.6,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
