import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../Repositories/firestore_brew_history_repository.dart';
import '../widgets/recipe_distribution_chart.dart';
import '../widgets/weekly_brew_chart.dart';

const _bg = Color(0xFF0D0D0D);
const _surface = Color(0xFF1A1A1A);
const _border = Color(0xFF2E2E2E);
const _brown = Color(0xFFC69B6D);
const _textPri = Color(0xFFF0EBE3);
const _textSec = Color(0xFF6B6B6B);

class StatisticsPage extends StatefulWidget {
  const StatisticsPage({super.key});

  @override
  State<StatisticsPage> createState() => _StatisticsPageState();
}

class _StatisticsPageState extends State<StatisticsPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _bg,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "Statistics",
          style: TextStyle(color: _textPri, fontWeight: FontWeight.w600),
        ),
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirestoreBrewHistoryRepository.streamAll(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text('No brew history yet'));
          }

          final docs = snapshot.data!.docs;

          final weeklyData = List<int>.filled(7, 0);

          final totalBrews = docs.length;

          double totalRating = 0;

          final recipeCount = <String, int>{};

          for (final doc in docs) {
            final brew = doc.data();

            totalRating += (brew['rating'] as num).toDouble();

            final recipe = brew['recipeName'] as String;

            recipeCount[recipe] = (recipeCount[recipe] ?? 0) + 1;

            // Weekly Brew Chart
            final timestamp = brew['createdAt'] as Timestamp;

            final date = timestamp.toDate();

            final weekday = date.weekday; // Monday=1 ... Sunday=7

            weeklyData[weekday - 1]++;
          }

          final averageRating = totalRating / totalBrews;

          final favoriteRecipe = recipeCount.entries
              .reduce((a, b) => a.value > b.value ? a : b)
              .key;

          final lastBrew = docs.first.data()['recipeName'];

          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 14,
                    childAspectRatio: 1.15,
                    children: [
                      _StatCard(
                        icon: Icons.coffee_rounded,
                        title: "Total Brews",
                        value: "$totalBrews",
                      ),

                      _StatCard(
                        icon: Icons.star_rounded,
                        title: "Avg Rating",
                        value: averageRating.toStringAsFixed(1),
                      ),

                      _StatCard(
                        icon: Icons.favorite_rounded,
                        title: "Favorite",
                        value: favoriteRecipe,
                      ),

                      _StatCard(
                        icon: Icons.history_rounded,
                        title: "Last Brew",
                        value: lastBrew,
                      ),
                    ],
                  ),

                  const SizedBox(height: 32),

                  const Text(
                    "Insights",
                    style: TextStyle(
                      color: _textPri,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 18),

                  WeeklyBrewChart(weeklyData: weeklyData),

                  const SizedBox(height: 32),

                  const Text(
                    "Recipe Analysis",
                    style: TextStyle(
                      color: _textPri,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 18),

                  RecipeDistributionChart(recipeCount: recipeCount),

                  const SizedBox(height: 20),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;

  const _StatCard({
    required this.icon,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: _border, width: .6),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: _brown.withOpacity(.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: _brown),
          ),

          const Spacer(),

          Text(title, style: const TextStyle(color: _textSec, fontSize: 13)),

          const SizedBox(height: 6),

          Text(
            value,
            style: const TextStyle(
              color: _textPri,
              fontWeight: FontWeight.bold,
              fontSize: 24,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
