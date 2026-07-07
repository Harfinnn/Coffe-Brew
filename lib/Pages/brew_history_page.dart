import 'package:flutter/material.dart';
import 'package:hello_flutter/Pages/recipe_detail_page.dart';

import '../repositories/firestore_brew_history_repository.dart';

const _bg = Color(0xFF0D0D0D);
const _surface = Color(0xFF1A1A1A);
const _border = Color(0xFF2E2E2E);
const _brown = Color(0xFFC69B6D);
const _textPri = Color(0xFFF0EBE3);
const _textSec = Color(0xFF6B6B6B);

class BrewHistoryPage extends StatelessWidget {
  const BrewHistoryPage({super.key});

  Future<void> showEditSheet(
    BuildContext context, {
    required String documentId,
    required Map<String, dynamic> data,
  }) async {
    final notesController = TextEditingController(text: data['notes']);

    int rating = data['rating'];

    final scaffoldMessenger = ScaffoldMessenger.of(context);

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return AnimatedPadding(
              duration: const Duration(milliseconds: 250),
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              child: Container(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 30),
                decoration: const BoxDecoration(
                  color: _surface,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
                ),
                child: SafeArea(
                  top: false,
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 45,
                          height: 5,
                          decoration: BoxDecoration(
                            color: _border,
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),

                        const SizedBox(height: 24),

                        const Icon(Icons.edit_rounded, color: _brown, size: 40),

                        const SizedBox(height: 16),

                        Text(
                          data['recipeName'],
                          style: const TextStyle(
                            color: _textPri,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 8),

                        const Text(
                          "Update your tasting notes",
                          style: TextStyle(color: _textSec),
                        ),
                        const SizedBox(height: 28),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(
                            5,
                            (index) => IconButton(
                              onPressed: () {
                                setSheetState(() {
                                  rating = index + 1;
                                });
                              },
                              icon: Icon(
                                index < rating
                                    ? Icons.star_rounded
                                    : Icons.star_outline_rounded,
                                color: _brown,
                                size: 34,
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 20),

                        TextField(
                          controller: notesController,
                          maxLines: 4,
                          style: const TextStyle(color: _textPri),
                          decoration: InputDecoration(
                            hintText: "Coffee notes...",
                            hintStyle: const TextStyle(color: _textSec),
                            filled: true,
                            fillColor: _bg,
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(18),
                              borderSide: const BorderSide(color: _border),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(18),
                              borderSide: const BorderSide(color: _brown),
                            ),
                          ),
                        ),

                        const SizedBox(height: 24),

                        SizedBox(
                          width: double.infinity,
                          height: 56,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _brown,
                              foregroundColor: Colors.black,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(18),
                              ),
                            ),
                            onPressed: () async {
                              await FirestoreBrewHistoryRepository.update(
                                documentId: documentId,
                                rating: rating,
                                notes: notesController.text,
                              );

                              Navigator.pop(context);

                              scaffoldMessenger.showSnackBar(
                                SnackBar(
                                  behavior: SnackBarBehavior.floating,
                                  backgroundColor: _surface,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  content: const Text(
                                    "☕ Brew updated",
                                    style: TextStyle(color: _textPri),
                                  ),
                                ),
                              );
                            },
                            child: const Text(
                              "Save Changes",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _bg,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "Brew History",
          style: TextStyle(color: _textPri, fontWeight: FontWeight.w600),
        ),
      ),
      body: StreamBuilder(
        stream: FirestoreBrewHistoryRepository.streamAll(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: _brown),
            );
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Icon(Icons.coffee_rounded, size: 70, color: _border),

                  SizedBox(height: 20),

                  Text(
                    "No Brew History",
                    style: TextStyle(
                      color: _textPri,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  SizedBox(height: 8),

                  Text(
                    "Start brewing your first coffee.",
                    style: TextStyle(color: _textSec),
                  ),
                ],
              ),
            );
          }

          final docs = snapshot.data!.docs;

          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final data = docs[index].data();
              final documentId = docs[index].id;

              return Dismissible(
                key: Key(documentId),

                direction: DismissDirection.endToStart,

                background: Container(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 8,
                  ),
                  padding: const EdgeInsets.only(right: 24),
                  decoration: BoxDecoration(
                    color: const Color(0xFF3B1F1F),
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: Colors.red.shade300, width: .6),
                  ),
                  alignment: Alignment.centerRight,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: const [
                      Icon(
                        Icons.delete_outline_rounded,
                        color: Colors.redAccent,
                        size: 30,
                      ),

                      SizedBox(height: 6),

                      Text(
                        "Delete",
                        style: TextStyle(
                          color: Colors.redAccent,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),

                confirmDismiss: (direction) async {
                  return await showDialog<bool>(
                    context: context,
                    builder: (context) {
                      return AlertDialog(
                        backgroundColor: _surface,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                        title: const Row(
                          children: [
                            Icon(
                              Icons.delete_outline_rounded,
                              color: Colors.redAccent,
                            ),
                            SizedBox(width: 10),
                            Text(
                              "Delete Brew",
                              style: TextStyle(
                                color: _textPri,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        content: const Text(
                          "This brew history will be permanently removed.",
                          style: TextStyle(color: _textSec, height: 1.5),
                        ),
                        actionsPadding: const EdgeInsets.fromLTRB(
                          20,
                          0,
                          20,
                          20,
                        ),
                        actions: [
                          SizedBox(
                            height: 46,
                            child: OutlinedButton(
                              onPressed: () {
                                Navigator.pop(context, false);
                              },
                              style: OutlinedButton.styleFrom(
                                foregroundColor: _textPri,
                                side: const BorderSide(color: _border),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              child: const Text("Cancel"),
                            ),
                          ),

                          const SizedBox(width: 10),

                          SizedBox(
                            height: 46,
                            child: ElevatedButton(
                              onPressed: () {
                                Navigator.pop(context, true);
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.redAccent,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              child: const Text("Delete"),
                            ),
                          ),
                        ],
                      );
                    },
                  );
                },

                onDismissed: (_) async {
                  await FirestoreBrewHistoryRepository.delete(documentId);

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      behavior: SnackBarBehavior.floating,
                      backgroundColor: _surface,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      content: const Text(
                        "☕ Brew deleted",
                        style: TextStyle(color: _textPri),
                      ),
                    ),
                  );
                },

                dismissThresholds: const {DismissDirection.endToStart: .35},

                child: Container(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 8,
                  ),
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: _surface,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: _border, width: .6),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 50,
                            height: 50,
                            decoration: BoxDecoration(
                              color: _brown.withOpacity(.12),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Icon(
                              getRecipeIcon(data['recipeName']),
                              color: _brown,
                            ),
                          ),

                          const SizedBox(width: 14),

                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  data['recipeName'],
                                  style: const TextStyle(
                                    color: _textPri,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),

                                const SizedBox(height: 4),

                                Text(
                                  "${data['coffee']} g • ${data['water']} ml",
                                  style: const TextStyle(color: _textSec),
                                ),
                              ],
                            ),
                          ),

                          IconButton(
                            icon: const Icon(
                              Icons.edit_outlined,
                              color: _brown,
                            ),
                            onPressed: () {
                              showEditSheet(
                                context,
                                documentId: documentId,
                                data: data,
                              );
                            },
                          ),
                        ],
                      ),

                      const SizedBox(height: 18),

                      Row(
                        children: List.generate(
                          5,
                          (i) => Icon(
                            i < data['rating']
                                ? Icons.star_rounded
                                : Icons.star_outline_rounded,
                            size: 18,
                            color: _brown,
                          ),
                        ),
                      ),

                      if ((data['notes'] as String).isNotEmpty) ...[
                        const SizedBox(height: 14),

                        const Divider(color: _border),

                        const SizedBox(height: 14),

                        Text(
                          data['notes'],
                          style: const TextStyle(color: _textSec, height: 1.5),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
