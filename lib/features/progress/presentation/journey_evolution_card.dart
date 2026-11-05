import 'package:flutter/material.dart';

import '../../../shared/widgets/app_sheet.dart';
import '../domain/journey_evolution.dart';

class JourneyEvolutionCard extends StatelessWidget {
  const JourneyEvolutionCard({required this.evolution, super.key});
  final JourneyEvolution evolution;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final ink = dark ? const Color(0xffedf5e9) : const Color(0xff173b39);
    final accent = dark ? const Color(0xffe0b778) : const Color(0xff936021);
    final s = evolution;
    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: dark
              ? const [Color(0xff224944), Color(0xff16332f)]
              : const [Color(0xffe5eee0), Color(0xfff3efe3)],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'SEU RITMO · 7 DIAS',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: ink,
                    letterSpacing: 1.5,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Como seu ritmo é calculado',
                icon: Icon(Icons.info_outline_rounded, size: 19, color: ink),
                onPressed: () => showAppSheet(
                  context,
                  title: 'Uma leitura da sua jornada',
                  body: 'Usamos os últimos 7 dias completos, sem incluir hoje. No modo reduzir, 70% considera o avanço da estimativa inicial até a meta do dia; 30%, os dias dentro da meta. No modo parar, 70% considera o tempo registrado sem vape; 30%, os dias completos da sequência.\n\nSão necessários 3 dias com dados. Dias desconhecidos não viram zero. As fases refletem o ritmo recente e podem mudar; não apagam conquistas. Não é uma avaliação de saúde.',
                  closeLabel: 'Entendi',
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            s.title,
            style: theme.textTheme.headlineSmall?.copyWith(
              color: ink,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            !s.ready
                ? 'Cada dia ajuda a revelar seu ritmo.'
                : s.stage == 3
                ? 'Um passo de cada vez. Continue no seu ritmo.'
                : 'Seu caminho continua. Um dia de cada vez.',
            style: theme.textTheme.bodyMedium?.copyWith(color: ink),
          ),
          const SizedBox(height: 28),
          Semantics(
            label: s.ready
                ? 'Ritmo recente: ${s.title}'
                : 'Aguardando três dias completos com dados',
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: s.ready ? s.value : 0),
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 650),
              curve: Curves.easeOutCubic,
              builder: (context, value, _) => Column(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: LinearProgressIndicator(
                      value: value,
                      minHeight: 10,
                      color: accent,
                      backgroundColor: ink.withValues(alpha: .12),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      for (var i = 0; i < 4; i++)
                        Icon(
                          s.ready && s.stage >= i
                              ? Icons.radio_button_checked
                              : Icons.radio_button_unchecked,
                          size: 18,
                          color: s.ready && s.stage >= i
                              ? accent
                              : ink.withValues(alpha: .35),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            s.ready
                ? '${s.observedDays} de 7 dias com dados${s.stage < 3 ? ' · Próximo: ${JourneyEvolution.names[s.stage + 1]}' : ''}'
                : '${s.observedDays} de 3 dias para revelar seu ritmo',
            style: theme.textTheme.labelMedium?.copyWith(color: ink),
          ),
        ],
      ),
    );
  }
}
