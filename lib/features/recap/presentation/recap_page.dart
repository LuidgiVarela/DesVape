import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../shared/widgets/app_page.dart';
import '../../../shared/widgets/journey_view.dart';
import '../../../shared/widgets/metric_card.dart';
import '../../../shared/widgets/mascot_view.dart';
import '../domain/monthly_recap.dart';
import '../../gamification/presentation/gamification_providers.dart';

String monthName(DateTime month) =>
    DateFormat('MMMM yyyy', 'pt_BR').format(month);
String recapDuration(Duration duration) => duration.inDays > 0
    ? '${duration.inDays} ${duration.inDays == 1 ? 'dia' : 'dias'}'
    : '${duration.inHours}h ${duration.inMinutes % 60}min';

class RecapPage extends StatelessWidget {
  const RecapPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Retrospectivas')),
    body: JourneyView(
      builder: (context, data, now) {
        final recaps = MonthlyRecap.history(data, now);
        return AppPage(
          children: [
            if (recaps.isEmpty)
              const MetricCard(
                title: 'Seu mês está acontecendo',
                child: Text(
                  'Sua primeira retrospectiva aparece quando um mês com registros terminar.',
                ),
              ),
            for (final recap in recaps)
              MetricCard(
                title: monthName(recap.month),
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Rever meu mês'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => RecapStory(recap: recap),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    ),
  );
}

class RecapStory extends StatefulWidget {
  const RecapStory({required this.recap, super.key});
  final MonthlyRecap recap;
  @override
  State<RecapStory> createState() => _RecapStoryState();
}

class _RecapStoryState extends State<RecapStory> {
  final _controller = PageController();
  int _index = 0;
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.recap;
    final next = DateFormat(
      'MMMM',
      'pt_BR',
    ).format(DateTime(r.month.year, r.month.month + 1));
    final slides = <({String title, String value, String detail})>[
      (
        title: 'Seu ${monthName(r.month)} no DesVape',
        value: 'Um passo\nde cada vez',
        detail: 'Uma história feita com seus registros.',
      ),
      if (r.recordedDays > 0)
        (
          title: 'Puffs registrados',
          value: '${r.puffs}',
          detail:
              '${r.recordedDays} ${r.recordedDays == 1 ? 'dia com registro' : 'dias com registro'}. Dias sem dados não contam como zero.',
        ),
      if (r.changePercent != null)
        (
          title: 'Média diária registrada',
          value:
              '${r.changePercent!.abs().toStringAsFixed(0)}% ${r.changePercent! <= 0 ? 'menor' : 'maior'}',
          detail: 'Em relação ao mês anterior, com todos os dias registrados nos dois meses.',
        ),
      if (r.cravings > 0)
        (
          title: 'Vontades superadas',
          value: '${r.cravings}',
          detail: 'Pausas que você confirmou.',
        ),
      if (r.bestQuit > Duration.zero)
        (
          title: 'Melhor sequência no mês',
          value: recapDuration(r.bestQuit),
          detail:
              'Tempo dentro deste mês. Acumulado: ${recapDuration(r.totalQuit)}.',
        ),
      if (r.bestReductionDays > 0)
        (
          title: 'Consistência no mês',
          value:
              '${r.bestReductionDays} ${r.bestReductionDays == 1 ? 'dia' : 'dias'}',
          detail: 'Sua maior sequência de dias registrados dentro da meta.',
        ),
      if (r.dominant != null)
        (
          title: 'Período com mais registros',
          value: const [
            'Madrugada',
            'Manhã',
            'Tarde',
            'Noite',
          ][r.dominant!.index],
          detail: 'Um horário para observar com cuidado, sem cobrança.',
        ),
      (
        title: '$next começa daqui.',
        value: 'Um passo\nde cada vez.',
        detail: 'O que você viveu faz parte da sua jornada.',
      ),
    ];
    return Scaffold(
      appBar: AppBar(title: Text(monthName(r.month))),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: LinearProgressIndicator(
                value: (_index + 1) / slides.length,
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: slides.length,
                onPageChanged: (i) => setState(() => _index = i),
                itemBuilder: (context, i) {
                  final slide = slides[i];
                  return Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(28),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            slide.title,
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 28),
                          Text(
                            slide.value,
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.displaySmall
                                ?.copyWith(
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                          ),
                          const SizedBox(height: 20),
                          Text(slide.detail, textAlign: TextAlign.center),
                          if (i == slides.length - 1 && _index == i)
                            Consumer(
                              builder: (_, ref, _) => MascotView(
                                equipment:
                                    ref.watch(equippedItemsProvider) ??
                                    const {},
                                size: 160,
                                state: MascotVisualState.positive,
                                soundEnabled: false,
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => _index == slides.length - 1
                      ? showModalBottomSheet<void>(
                          context: context,
                          isScrollControlled: true,
                          useSafeArea: true,
                          builder: (_) => SingleChildScrollView(
                            child: MonthlyShareCard(recap: r),
                          ),
                        )
                      : _controller.nextPage(
                          duration: MediaQuery.disableAnimationsOf(context)
                              ? Duration.zero
                              : const Duration(milliseconds: 250),
                          curve: Curves.easeOut,
                        ),
                  child: Text(
                    _index == slides.length - 1
                        ? 'Compartilhar meu mês'
                        : 'Continuar',
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Separate renderable surface: excludes name, email, photo and puff totals.
/// Can be wrapped in a RepaintBoundary by a future PNG/share adapter.
class MonthlyShareCard extends StatelessWidget {
  const MonthlyShareCard({required this.recap, super.key});
  final MonthlyRecap recap;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(24),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text('Prévia • envio para redes sociais ainda não disponível'),
        const SizedBox(height: 16),
        AspectRatio(
          aspectRatio: 9 / 16,
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(28),
            ),
            child: DefaultTextStyle(
              style: Theme.of(context).textTheme.titleLarge!.copyWith(
                color: Theme.of(context).colorScheme.onPrimaryContainer,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  const Text('DesVape'),
                  Text(
                    'Meu ${monthName(recap.month)}',
                    textAlign: TextAlign.center,
                  ),
                  if (recap.cravings > 0)
                    Text(
                      '${recap.cravings} ${recap.cravings == 1 ? 'vontade superada' : 'vontades superadas'}',
                      textAlign: TextAlign.center,
                    ),
                  if (recap.bestQuit > Duration.zero)
                    Text(
                      '${recapDuration(recap.bestQuit)}\nMinha melhor sequência',
                      textAlign: TextAlign.center,
                    ),
                  if (recap.bestReductionDays > 0)
                    Text(
                      '${recap.bestReductionDays} ${recap.bestReductionDays == 1 ? 'dia' : 'dias'} de consistência',
                      textAlign: TextAlign.center,
                    ),
                  const Text(
                    'Um passo de cada vez.',
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    ),
  );
}
