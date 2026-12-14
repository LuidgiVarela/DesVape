// Standalone development entry point. No app bootstrap, account, database or RPC.
import 'package:desvape/features/mascot/domain/mascot_state.dart';
import 'package:desvape/shared/widgets/mascot_view.dart';
import 'package:flutter/material.dart';

void main() => runApp(
  MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: ThemeData(colorSchemeSeed: const Color(0xff116458)),
    home: const _Preview(),
  ),
);

class _Preview extends StatefulWidget {
  const _Preview();

  @override
  State<_Preview> createState() => _PreviewState();
}

class _PreviewState extends State<_Preview> {
  static const items = {
    'head': ('pink_beanie', 'Gorro'),
    'face': ('sunglasses', 'Óculos'),
    'neck': ('scarf', 'Cachecol'),
  };
  final selected = items.keys.toSet();
  var mood = MascotMood.calm;
  var reactions = 0;
  var walking = true;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xffeaf5ef),
    body: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 24),
          child: Column(
            children: [
              Text(
                'DesVape  ·  Prévia local',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              MascotView(
                key: ValueKey(walking),
                size: MediaQuery.sizeOf(context).width.clamp(0, 440).toDouble(),
                interactive: walking,
                mood: mood,
                soundEnabled: false,
                milestones: reactions,
                equipment: {for (final slot in selected) slot: items[slot]!.$1},
              ),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                children: [
                  for (final entry in items.entries)
                    FilterChip(
                      label: Text(entry.value.$2),
                      selected: selected.contains(entry.key),
                      onSelected: (on) => setState(() {
                        if (on) {
                          selected.add(entry.key);
                        } else {
                          selected.remove(entry.key);
                        }
                      }),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                children: [
                  ChoiceChip(
                    label: const Text('Caminhar'),
                    selected: walking,
                    onSelected: (value) => setState(() => walking = value),
                  ),
                  FilledButton(
                    onPressed: () => setState(() => reactions++),
                    child: const Text('Celebrar'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SegmentedButton<MascotMood>(
                segments: const [
                  ButtonSegment(value: MascotMood.calm, label: Text('Calmo')),
                  ButtonSegment(value: MascotMood.bright, label: Text('Feliz')),
                  ButtonSegment(
                    value: MascotMood.support,
                    label: Text('Apoio'),
                  ),
                ],
                selected: {mood},
                onSelectionChanged: (value) =>
                    setState(() => mood = value.single),
              ),
              const SizedBox(height: 16),
              Text(
                walking ? 'Toque ou arraste para girar' : 'Pose de descanso',
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
