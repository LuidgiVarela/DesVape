import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'journey_sync_controller.dart';
import '../../account/presentation/account_controller.dart';

class JourneySyncTile extends ConsumerWidget {
  const JourneySyncTile({super.key, this.restore = false});
  final bool restore;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(journeySyncProvider);
    if (status == JourneySyncStatus.unavailable) return const SizedBox.shrink();
    final enabled =
        status == JourneySyncStatus.pending ||
        status == JourneySyncStatus.synced;
    final busy = status == JourneySyncStatus.syncing;
    final controller = ref.read(journeySyncProvider.notifier);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextButton.icon(
          icon: Icon(
            enabled ? Icons.cloud_sync_outlined : Icons.cloud_outlined,
          ),
          label: Text(
            busy
                ? 'Sincronizando jornada…'
                : enabled
                ? 'Sincronizar agora'
                : restore
                ? 'Restaurar e sincronizar jornada'
                : 'Ativar sincronização da jornada',
          ),
          onPressed: busy
              ? null
              : () async {
                  if (enabled) return controller.sync();
                  final owner = ref.read(accountProvider).id;
                  final accepted = await showDialog<bool>(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Sincronizar sua jornada?'),
                      content: const SingleChildScrollView(
                        child: Text(
                          'Sua conta no Supabase guardará metas, estimativas de gasto, consumo e horários, abstinência, atividades e resultados, aparência, avatar e som. Motivos, gatilhos e intensidades ficam neste aparelho.\n\n'
                          'Registros de aparelhos diferentes serão somados. Vale a primeira meta salva na conta. Ao pausar, os dados já enviados continuam na conta e as mudanças locais aguardam a retomada.',
                        ),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          child: const Text('Cancelar'),
                        ),
                        FilledButton(
                          onPressed: () => Navigator.pop(context, true),
                          child: const Text('Ativar'),
                        ),
                      ],
                    ),
                  );
                  if (accepted == true &&
                      context.mounted &&
                      owner == ref.read(accountProvider).id &&
                      status == ref.read(journeySyncProvider)) {
                    await controller.sync(enable: true);
                  }
                },
        ),
        if (status == JourneySyncStatus.pending)
          const Text(
            'Sincronização pendente. Seus dados locais estão disponíveis. Vamos tentar de novo.',
          ),
        if (status == JourneySyncStatus.failed)
          const Text(
            'Não foi possível ativar a sincronização. Tente novamente.',
          ),
        if (status == JourneySyncStatus.synced)
          Text(
            restore
                ? 'Nenhuma jornada encontrada. Você pode começar abaixo.'
                : 'Jornada sincronizada.',
          ),
        if (enabled)
          TextButton(
            onPressed: () => controller.sync(enable: false),
            child: const Text('Pausar neste aparelho'),
          ),
      ],
    );
  }
}
