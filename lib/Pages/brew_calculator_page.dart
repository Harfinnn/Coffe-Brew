import 'package:flutter/material.dart';

const _bg = Color(0xFF0D0D0D);
const _surface = Color(0xFF1A1A1A);
const _border = Color(0xFF2E2E2E);
const _brown = Color(0xFFC69B6D);
const _textPri = Color(0xFFF0EBE3);
const _textSec = Color(0xFF6B6B6B);
const _textMut = Color(0xFF5A5A5A);

class BrewCalculatorPage extends StatefulWidget {
  const BrewCalculatorPage({super.key});

  @override
  State<BrewCalculatorPage> createState() => _BrewCalculatorPageState();
}

class _BrewCalculatorPageState extends State<BrewCalculatorPage> {
  final _coffeeController = TextEditingController();
  int _selectedRatio = 15;
  double? _result;

  static const _ratioPresets = [12, 15, 16, 17, 18];

  void _calculate() {
    final coffee = double.tryParse(_coffeeController.text);
    if (coffee == null) return;
    setState(() => _result = coffee * _selectedRatio);
  }

  @override
  void dispose() {
    _coffeeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 110),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── App bar label
              const Text(
                'BREWMATE',
                style: TextStyle(
                  fontSize: 12,
                  letterSpacing: 8,
                  color: _textSec,
                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(height: 18),

              const Text(
                'Brew',
                style: TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.bold,
                  color: _textPri,
                  height: 1,
                ),
              ),

              Text(
                'Calculator',
                style: TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.bold,
                  color: _brown,
                  height: 1,
                ),
              ),

              const SizedBox(height: 12),

              const SizedBox(
                width: 260,
                child: Text(
                  'Calculate the ideal water amount based on your coffee dose and brew ratio.',
                  style: TextStyle(fontSize: 14, color: _textSec, height: 1.5),
                ),
              ),
              const SizedBox(height: 28),

              _BrewInputCard(
                controller: _coffeeController,
                selectedRatio: _selectedRatio,
                ratioPresets: _ratioPresets,

                onCoffeeChanged: (_) {
                  _calculate();
                },

                onRatioChanged: (ratio) {
                  setState(() {
                    _selectedRatio = ratio;
                  });

                  _calculate();
                },
              ),

              const SizedBox(height: 32),

              // ── Result card
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),

                child: _result == null
                    ? const _EmptyResultCard()
                    : _ResultCard(
                        coffee: double.tryParse(_coffeeController.text) ?? 0,
                        ratio: _selectedRatio,
                        waterMl: _result!,
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Input label helper
class _InputLabel extends StatelessWidget {
  final String text;
  const _InputLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: const TextStyle(
        fontSize: 10,
        letterSpacing: 1,
        color: _textSec,
        fontWeight: FontWeight.w500,
      ),
    );
  }
}

// ── Coffee input field
class _CoffeeInput extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String>? onChanged;

  const _CoffeeInput({required this.controller, this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _border, width: 0.5),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w500,
                color: _textPri,
              ),
              decoration: const InputDecoration(
                hintText: '18',
                hintStyle: TextStyle(color: _textMut),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
              ),
            ),
          ),
          const Padding(
            padding: EdgeInsets.only(right: 16),
            child: Text(
              'gram',
              style: TextStyle(fontSize: 12, color: _textSec),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Ratio preset chips
class _RatioChips extends StatelessWidget {
  final List<int> presets;
  final int selected;
  final ValueChanged<int> onSelect;

  const _RatioChips({
    required this.presets,
    required this.selected,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: presets.map((v) {
        final isActive = v == selected;
        return GestureDetector(
          onTap: () => onSelect(v),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
            decoration: BoxDecoration(
              color: isActive ? _brown.withValues(alpha: 0.12) : _surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isActive ? _brown.withValues(alpha: 0.5) : _border,
                width: 0.5,
              ),
            ),
            child: Text(
              '1:$v',
              style: TextStyle(
                fontSize: 12,
                color: isActive ? _brown : _textSec,
                fontWeight: isActive ? FontWeight.w500 : FontWeight.normal,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _BrewInputCard extends StatelessWidget {
  final TextEditingController controller;
  final int selectedRatio;
  final List<int> ratioPresets;
  final ValueChanged<int> onRatioChanged;
  final ValueChanged<String>? onCoffeeChanged;

  const _BrewInputCard({
    required this.controller,
    required this.selectedRatio,
    required this.ratioPresets,
    required this.onRatioChanged,
    this.onCoffeeChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: _border, width: .6),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _InputLabel("Coffee Amount"),
          const SizedBox(height: 14),

          _CoffeeInput(controller: controller, onChanged: onCoffeeChanged),

          const SizedBox(height: 24),

          const Divider(color: Color(0xFF262626), height: 1),

          const SizedBox(height: 24),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const _InputLabel("Ratio"),
              Text(
                "1 : $selectedRatio",
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: _brown,
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          _RatioChips(
            presets: ratioPresets,
            selected: selectedRatio,
            onSelect: onRatioChanged,
          ),
        ],
      ),
    );
  }
}

// ── Result card
class _ResultCard extends StatelessWidget {
  final double coffee;
  final int ratio;
  final double waterMl;

  const _ResultCard({
    required this.coffee,
    required this.ratio,
    required this.waterMl,
  });

  @override
  Widget build(BuildContext context) {
    final yield_ = (waterMl * 0.85).round();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _border, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'WATER NEEDED',
                style: TextStyle(
                  fontSize: 10,
                  letterSpacing: 1,
                  color: _textSec,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: _brown.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Text(
                  'Pour Over',
                  style: TextStyle(fontSize: 9, color: _brown),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // big number
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                waterMl.toStringAsFixed(0),
                style: const TextStyle(
                  fontSize: 52,
                  fontWeight: FontWeight.w500,
                  color: _textPri,
                  height: 1,
                ),
              ),
              const SizedBox(width: 8),
              const Text('ml', style: TextStyle(fontSize: 16, color: _textSec)),
            ],
          ),
          const SizedBox(height: 16),

          const Divider(color: Color(0xFF242424), height: 1, thickness: 0.5),
          const SizedBox(height: 16),

          // breakdown row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _BreakdownItem(
                label: 'Coffee',
                value: '${coffee.toStringAsFixed(0)} g',
              ),
              _BreakdownItem(label: 'Ratio', value: '1 : $ratio'),
              _BreakdownItem(label: 'Yield', value: '~$yield_ ml'),
            ],
          ),
        ],
      ),
    );
  }
}

class _BreakdownItem extends StatelessWidget {
  final String label, value;
  const _BreakdownItem({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 10, color: _textMut)),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Color(0xFFC0B8B0),
          ),
        ),
      ],
    );
  }
}

class _EmptyResultCard extends StatelessWidget {
  const _EmptyResultCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey("empty"),
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: _border),
      ),
      child: const Column(
        children: [
          Icon(Icons.coffee_outlined, size: 42, color: _brown),

          SizedBox(height: 16),

          Text(
            "Enter coffee amount",
            style: TextStyle(
              color: _textPri,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),

          SizedBox(height: 8),

          Text(
            "We'll calculate the perfect\nwater amount instantly.",
            textAlign: TextAlign.center,
            style: TextStyle(color: _textSec, height: 1.6),
          ),
        ],
      ),
    );
  }
}
