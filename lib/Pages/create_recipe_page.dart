import 'package:flutter/material.dart';

import '../repositories/firestore_recipe_repository.dart';

class CreateRecipePage extends StatefulWidget {
  const CreateRecipePage({super.key});

  @override
  State<CreateRecipePage> createState() => _CreateRecipePageState();
}

class _CreateRecipePageState extends State<CreateRecipePage> {
  final nameController = TextEditingController();

  final coffeeController = TextEditingController();

  final waterController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create Recipe')),

      body: Padding(
        padding: const EdgeInsets.all(16),

        child: Column(
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'Recipe Name'),
            ),

            const SizedBox(height: 16),

            TextField(
              controller: coffeeController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Coffee (g)'),
            ),

            const SizedBox(height: 16),

            TextField(
              controller: waterController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Water (ml)'),
            ),

            const SizedBox(height: 32),

            SizedBox(
              width: double.infinity,

              child: ElevatedButton(
                onPressed: () async {
                  await FirestoreRecipeRepository.add(
                    name: nameController.text,
                    coffee: int.parse(coffeeController.text),
                    water: int.parse(waterController.text),
                  );

                  Navigator.pop(context);
                },
                child: const Text('Save Recipe'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
