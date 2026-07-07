import 'dart:async';

import 'package:flutter/material.dart';
import 'package:hello_flutter/Pages/recipe_detail_page.dart';

import '../models/recipe.dart';
import '../models/brew_step.dart';
import '../repositories/firestore_brew_history_repository.dart';
import '../widgets/brew_progress_ring.dart';

const _bg = Color(0xFF0D0D0D);
const _surface = Color(0xFF1A1A1A);
const _border = Color(0xFF2E2E2E);
const _brown = Color(0xFFC69B6D);
const _textPri = Color(0xFFF0EBE3);
const _textSec = Color(0xFF6B6B6B);

class BrewTimerPage extends StatefulWidget {
  final Recipe recipe;

  const BrewTimerPage({super.key, required this.recipe});

  @override
  State<BrewTimerPage> createState() => _BrewTimerScreenState();
}

class _BrewTimerScreenState extends State<BrewTimerPage> {
  Timer? timer;

  final notesController = TextEditingController();

  int selectedRating = 5;

  int get currentStepIndex {
    for (int i = widget.recipe.steps.length - 1; i >= 0; i--) {
      if (remainingSeconds <= widget.recipe.steps[i].triggerSecond) {
        return i;
      }
    }
    return 0;
  }

  BrewStep? get nextStep {
    if (currentStepIndex + 1 < widget.recipe.steps.length) {
      return widget.recipe.steps[currentStepIndex + 1];
    }

    return null;
  }

  bool isRunning = false;

  String currentInstruction = '';

  double get progress {
    return (totalSeconds - remainingSeconds) / totalSeconds;
  }

  late int totalSeconds;
  late int remainingSeconds;

  @override
  void dispose() {
    timer?.cancel();
    notesController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();

    totalSeconds = widget.recipe.brewDurationSeconds;

    remainingSeconds = totalSeconds;

    if (widget.recipe.steps.isNotEmpty) {
      currentInstruction = widget.recipe.steps.first.instruction;
    }
  }

  void startTimer() {
    if (isRunning) return;

    setState(() {
      isRunning = true;
    });

    timer = Timer.periodic(const Duration(seconds: 1), (timer) async {
      if (remainingSeconds <= 0) {
        timer.cancel();

        setState(() {
          isRunning = false;
        });

        await showBrewCompleteSheet();

        return;
      }

      setState(() {
        remainingSeconds--;

        updateCurrentStep();
      });
    });
  }

  String formatTime(int seconds) {
    final minutes = (seconds ~/ 60).toString().padLeft(2, '0');

    final remaining = (seconds % 60).toString().padLeft(2, '0');

    return '$minutes:$remaining';
  }

  void updateCurrentStep() {
    for (final step in widget.recipe.steps.reversed) {
      if (remainingSeconds <= step.triggerSecond) {
        currentInstruction = step.instruction;
        break;
      }
    }
  }

  void pauseTimer() {
    timer?.cancel();

    setState(() {
      isRunning = false;
    });
  }

  void resetTimer() {
    timer?.cancel();

    setState(() {
      remainingSeconds = totalSeconds;
      isRunning = false;

      if (widget.recipe.steps.isNotEmpty) {
        currentInstruction = widget.recipe.steps.first.instruction;
      }
    });
  }

  Future<void> showBrewCompleteSheet() async {
    await showModalBottomSheet(
      context: context,
      isDismissible: false,
      enableDrag: false,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return AnimatedPadding(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOut,
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              child: Container(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 30),
                decoration: const BoxDecoration(
                  color: _surface,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                ),
                child: SafeArea(
                  top: false,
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

                      const CircleAvatar(
                        radius: 34,
                        backgroundColor: Color(0x22C69B6D),
                        child: Icon(
                          Icons.coffee_rounded,
                          color: _brown,
                          size: 34,
                        ),
                      ),

                      const SizedBox(height: 18),

                      const Text(
                        "Brew Complete!",
                        style: TextStyle(
                          color: _textPri,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 8),

                      Text(
                        "Your ${widget.recipe.name} is ready.",
                        style: const TextStyle(color: _textSec),
                      ),

                      const SizedBox(height: 28),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(
                          5,
                          (index) => IconButton(
                            onPressed: () {
                              setSheetState(() {
                                selectedRating = index + 1;
                              });
                            },
                            icon: Icon(
                              index < selectedRating
                                  ? Icons.star_rounded
                                  : Icons.star_outline_rounded,
                              color: _brown,
                              size: 32,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      TextField(
                        controller: notesController,
                        maxLines: 3,
                        style: const TextStyle(color: _textPri),
                        decoration: InputDecoration(
                          hintText: "How did your coffee taste today?",
                          hintStyle: const TextStyle(color: _textSec),
                          filled: true,
                          fillColor: _bg,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(18),
                            borderSide: const BorderSide(color: _border),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(18),
                            borderSide: const BorderSide(color: _border),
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
                            await FirestoreBrewHistoryRepository.add(
                              recipeName: widget.recipe.name,
                              coffee: widget.recipe.coffee,
                              water: widget.recipe.water,
                              rating: selectedRating,
                              notes: notesController.text,
                            );

                            notesController.clear();
                            selectedRating = 5;

                            Navigator.pop(context);
                            Navigator.pop(context);
                          },
                          child: const Text(
                            "Save Brew",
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
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !isRunning,

      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;

        final shouldLeave = await showDialog<bool>(
          context: context,
          builder: (context) {
            return AlertDialog(
              title: const Text('Brewing in Progress'),
              content: const Text(
                'Leaving this page will reset the brewing session.',
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(context, false);
                  },
                  child: const Text('Stay'),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.pop(context, true);
                  },
                  child: const Text('Leave'),
                ),
              ],
            );
          },
        );

        if (shouldLeave == true && context.mounted) {
          Navigator.pop(context);
        }
      },

      child: Scaffold(
        backgroundColor: _bg,
        appBar: AppBar(
          backgroundColor: _bg,
          elevation: 0,
          centerTitle: true,
          iconTheme: const IconThemeData(color: _textPri),
          title: Text(
            widget.recipe.name,
            style: const TextStyle(
              color: _textPri,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Center(
                  child: Container(
                    width: 220,
                    height: 220,
                    decoration: BoxDecoration(
                      color: _surface,
                      shape: BoxShape.circle,
                      border: Border.all(color: _border),
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        BrewProgressRing(
                          progress: progress,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                getRecipeIcon(widget.recipe.name),
                                color: _brown,
                                size: 36,
                              ),

                              const SizedBox(height: 10),

                              Text(
                                formatTime(remainingSeconds),
                                style: const TextStyle(
                                  color: _textPri,
                                  fontSize: 34,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),

                              const SizedBox(height: 4),

                              Text(
                                "${(progress * 100).toInt()}%",
                                style: const TextStyle(color: _textSec),
                              ),
                            ],
                          ),
                        ),

                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              getRecipeIcon(widget.recipe.name),
                              color: _brown,
                              size: 36,
                            ),

                            const SizedBox(height: 10),

                            Text(
                              formatTime(remainingSeconds),
                              style: const TextStyle(
                                color: _textPri,
                                fontSize: 34,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            const SizedBox(height: 4),

                            Text(
                              "${(progress * 100).toInt()}%",
                              style: const TextStyle(color: _textSec),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 30),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 18,
                  ),
                  decoration: BoxDecoration(
                    color: _surface,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: _border, width: .6),
                  ),
                  child: Column(
                    children: [
                      const Text(
                        "CURRENT STEP",
                        style: TextStyle(
                          color: _textSec,
                          fontSize: 11,
                          letterSpacing: 2,
                          fontWeight: FontWeight.w600,
                        ),
                      ),

                      const SizedBox(height: 12),

                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: _brown.withOpacity(.12),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          "STEP ${currentStepIndex + 1} OF ${widget.recipe.steps.length}",
                          style: const TextStyle(
                            color: _brown,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),

                      const SizedBox(height: 14),

                      Text(
                        currentInstruction,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: _textPri,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                if (nextStep != null)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      color: _surface,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: _border),
                    ),
                    child: Column(
                      children: [
                        const Text(
                          "UP NEXT",
                          style: TextStyle(
                            color: _textSec,
                            fontSize: 11,
                            letterSpacing: 2,
                            fontWeight: FontWeight.w600,
                          ),
                        ),

                        const SizedBox(height: 16),

                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: _border,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            "STEP ${currentStepIndex + 2} OF ${widget.recipe.steps.length}",
                            style: const TextStyle(
                              color: _textPri,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),

                        const SizedBox(height: 20),

                        Text(
                          nextStep!.instruction,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: _textPri,
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                          ),
                        ),

                        const SizedBox(height: 12),

                        Text(
                          formatTime(nextStep!.triggerSecond),
                          style: const TextStyle(
                            color: _brown,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),

                const SizedBox(height: 20),

                if (!isRunning) ...[
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton.icon(
                      onPressed: startTimer,
                      icon: const Icon(Icons.play_arrow_rounded),
                      label: const Text(
                        "Start Brewing",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _brown,
                        foregroundColor: Colors.black,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                    ),
                  ),
                ] else ...[
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: pauseTimer,
                      icon: const Icon(Icons.pause_rounded),
                      label: const Text(
                        "Pause Brewing",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 25),

                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: OutlinedButton.icon(
                      onPressed: resetTimer,
                      icon: const Icon(Icons.refresh_rounded),
                      label: const Text(
                        "Reset Timer",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: _textPri,
                        side: const BorderSide(color: _border),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
