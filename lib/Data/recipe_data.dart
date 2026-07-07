import '../models/recipe.dart';
import '../models/brew_step.dart';

final recipes = [
  Recipe(
    name: 'V60',
    method: 'Pour Over',
    tips:
        'Bloom selama 30–40 detik, lalu lanjutkan pouring secara perlahan dengan gerakan melingkar untuk ekstraksi yang merata.',
    coffee: 15,
    water: 250,
    temperature: 92,
    brewDurationSeconds: 150,
    steps: [
      BrewStep(triggerSecond: 150, instruction: 'Bloom 40ml'),
      BrewStep(triggerSecond: 120, instruction: 'Pour until 120ml'),
      BrewStep(triggerSecond: 90, instruction: 'Pour until 200ml'),
      BrewStep(triggerSecond: 30, instruction: 'Pour until 250ml'),
    ],
  ),

  Recipe(
    name: 'Japanese Iced Coffee',
    method: 'Flash Brew',
    tips:
        'Seduh langsung di atas es agar aroma kopi tetap terjaga dan menghasilkan rasa yang segar.',
    coffee: 20,
    water: 300,
    temperature: 90,
    brewDurationSeconds: 180,
    steps: [
      BrewStep(triggerSecond: 180, instruction: 'Bloom 50ml'),
      BrewStep(triggerSecond: 140, instruction: 'Pour until 150ml'),
      BrewStep(triggerSecond: 100, instruction: 'Pour until 220ml'),
      BrewStep(triggerSecond: 40, instruction: 'Finish at 180ml over ice'),
    ],
  ),

  Recipe(
    name: 'Aeropress',
    method: 'Immersion',
    tips:
        'Aduk selama sekitar 10 detik, lalu tekan plunger perlahan selama 30 detik agar body kopi lebih halus.',
    coffee: 18,
    water: 250,
    temperature: 85,
    brewDurationSeconds: 120,
    steps: [
      BrewStep(triggerSecond: 120, instruction: 'Add 18g coffee'),
      BrewStep(triggerSecond: 100, instruction: 'Pour 250ml water'),
      BrewStep(triggerSecond: 60, instruction: 'Stir gently'),
      BrewStep(triggerSecond: 30, instruction: 'Prepare to press'),
      BrewStep(triggerSecond: 0, instruction: 'Press slowly'),
    ],
  ),

  Recipe(
    name: 'Kalita Wave',
    method: 'Pour Over',
    tips:
        'Gunakan pouring perlahan dan konsisten agar dasar flat-bottom menghasilkan ekstraksi yang seimbang.',
    coffee: 18,
    water: 300,
    temperature: 92,
    brewDurationSeconds: 210,
    steps: [
      BrewStep(triggerSecond: 210, instruction: 'Bloom 50ml'),
      BrewStep(triggerSecond: 170, instruction: 'Pour until 150ml'),
      BrewStep(triggerSecond: 120, instruction: 'Pour until 220ml'),
      BrewStep(triggerSecond: 60, instruction: 'Pour until 300ml'),
      BrewStep(triggerSecond: 0, instruction: 'Drawdown complete'),
    ],
  ),

  Recipe(
    name: 'Chemex',
    method: 'Pour Over',
    tips:
        'Gunakan filter Chemex yang tebal dan lakukan pouring perlahan untuk menghasilkan rasa yang bersih dan ringan.',
    coffee: 30,
    water: 500,
    temperature: 94,
    brewDurationSeconds: 270,
    steps: [
      BrewStep(triggerSecond: 270, instruction: 'Bloom 60ml'),
      BrewStep(triggerSecond: 220, instruction: 'Pour until 250ml'),
      BrewStep(triggerSecond: 160, instruction: 'Pour until 400ml'),
      BrewStep(triggerSecond: 80, instruction: 'Pour until 500ml'),
      BrewStep(triggerSecond: 0, instruction: 'Finish brew'),
    ],
  ),

  Recipe(
    name: 'French Press',
    method: 'Immersion',
    tips:
        'Diamkan kopi selama 4 menit sebelum menekan plunger secara perlahan agar body kopi lebih kaya.',
    coffee: 30,
    water: 500,
    temperature: 94,
    brewDurationSeconds: 240,
    steps: [
      BrewStep(triggerSecond: 240, instruction: 'Add water and stir'),
      BrewStep(triggerSecond: 180, instruction: 'Break crust'),
      BrewStep(triggerSecond: 60, instruction: 'Prepare plunger'),
      BrewStep(triggerSecond: 0, instruction: 'Press slowly'),
    ],
  ),

  Recipe(
    name: 'Moka Pot',
    method: 'Stovetop',
    tips:
        'Gunakan api kecil hingga sedang dan angkat Moka Pot segera setelah aliran kopi mulai melambat agar tidak gosong.',
    coffee: 18,
    water: 200,
    temperature: 90,
    brewDurationSeconds: 240,
    steps: [
      BrewStep(triggerSecond: 240, instruction: 'Heat on medium flame'),
      BrewStep(triggerSecond: 180, instruction: 'Coffee begins flowing'),
      BrewStep(triggerSecond: 60, instruction: 'Reduce heat'),
      BrewStep(triggerSecond: 0, instruction: 'Remove from heat'),
    ],
  ),

  Recipe(
    name: 'Cold Brew',
    method: 'Cold Extraction',
    tips:
        'Seduh selama 12–18 jam di dalam kulkas untuk menghasilkan rasa yang lembut dengan tingkat keasaman yang rendah.',
    coffee: 60,
    water: 600,
    temperature: 25,
    brewDurationSeconds: 720,
    steps: [
      BrewStep(triggerSecond: 720, instruction: 'Combine coffee and water'),
      BrewStep(triggerSecond: 360, instruction: 'Stir gently'),
      BrewStep(triggerSecond: 60, instruction: 'Prepare filter'),
      BrewStep(triggerSecond: 0, instruction: 'Filter and serve'),
    ],
  ),
];
