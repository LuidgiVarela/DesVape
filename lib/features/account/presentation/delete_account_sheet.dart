import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/notifications/local_notifications.dart';
import '../../../core/observability/product_events.dart';
import '../../journey/presentation/journey_controller.dart';
import '../data/erase_local_account.dart';
import '../domain/delete_account.dart';
import 'account_controller.dart';

Future<void> showDeleteAccount(BuildContext context, WidgetRef ref) async {
  final account = ref.read(accountProvider);
  final client = ref.read(supabaseClientProvider);
  if (!account.signedIn || client == null) return;
  final db = ref.read(localDatabaseProvider);
  final controller = ref.read(accountProvider.notifier);
  final operation = DeleteAccount(
    remote: () async {
      if (client.auth.currentUser?.id != account.id) {
        throw StateError('Scope changed');
      }
      final result = await client.functions.invoke(
        'delete-account',
        body: {'confirmation': 'DELETE'},
      );
      if (result.status != 200 ||
          result.data is! Map ||
          result.data['code'] != 'deleted') {
        throw StateError('Deletion not confirmed');
      }
      productTelemetry.event(ProductEvent.accountDeleted);
    },
    local: () async {
      await eraseLocalAccount(db);
      await ref.read(localNotificationsProvider).cancelScheduled();
      PaintingBinding.instance.imageCache.clear();
      PaintingBinding.instance.imageCache.clearLiveImages();
    },
    signOut: () async {
      // Never sign out another account if identity changed during the request.
      if (client.auth.currentUser?.id == account.id ||
          client.auth.currentUser == null) {
        await controller.signOut();
      }
    },
  );
  if (!context.mounted) return;
  await showModalBottomSheet<void>(
    context: context,
    isDismissible: false,
    enableDrag: false,
    useSafeArea: true,
    isScrollControlled: true,
    builder: (_) => _DeleteSheet(
      operation: operation,
      apple: account.providers.contains('apple'),
    ),
  );
}

class _DeleteSheet extends StatefulWidget {
  const _DeleteSheet({required this.operation, required this.apple});
  final DeleteAccount operation;
  final bool apple;
  @override
  State<_DeleteSheet> createState() => _DeleteSheetState();
}

class _DeleteSheetState extends State<_DeleteSheet> {
  bool _confirmed = false, _busy = false;
  String? _error;
  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_busy && !widget.operation.remoteDeleted,
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Excluir conta',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 16),
          const Text(
            'Sua conta, perfil, foto e jornada sincronizada serão excluídos. A jornada, motivos e registros desta conta neste aparelho serão apagados. Isso não pode ser desfeito. Dados locais em outros aparelhos precisam ser apagados lá.',
          ),
          const SizedBox(height: 12),
          const Text(
            'Excluir a conta não cancela uma assinatura da loja. Cancele-a nos ajustes de assinaturas antes de continuar.',
          ),
          CheckboxListTile(
            value: _confirmed,
            onChanged: _busy
                ? null
                : (v) => setState(() => _confirmed = v ?? false),
            title: const Text('Entendo e quero excluir permanentemente'),
          ),
          if (_error != null) Semantics(liveRegion: true, child: Text(_error!)),
          FilledButton(
            onPressed: !_confirmed || _busy
                ? null
                : () async {
                    setState(() {
                      _busy = true;
                      _error = null;
                    });
                    try {
                      await widget.operation.execute(confirmed: _confirmed);
                      if (context.mounted) Navigator.pop(context);
                    } catch (error) {
                      if (mounted) {
                        setState(
                          () => _error = deletionFeedback(
                            error,
                            remoteDeleted: widget.operation.remoteDeleted,
                            apple: widget.apple,
                          ),
                        );
                      }
                    } finally {
                      if (mounted) setState(() => _busy = false);
                    }
                  },
            child: Text(
              _busy
                  ? 'Excluindo…'
                  : widget.operation.remoteDeleted
                  ? 'Concluir limpeza neste aparelho'
                  : 'Excluir permanentemente',
            ),
          ),
          TextButton(
            onPressed: _busy || widget.operation.remoteDeleted
                ? null
                : () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
        ],
      ),
    ),
  );
}

String deletionFeedback(
  Object error, {
  required bool remoteDeleted,
  required bool apple,
}) {
  if (remoteDeleted) {
    return 'Sua conta foi excluída no servidor, mas falta concluir a limpeza deste aparelho ou encerrar a sessão. Toque em concluir para tentar novamente.';
  }
  final details = error is FunctionException ? error.details : null;
  final code = details is Map ? details['code'] : null;
  if (code == 'apple_revocation_required' || apple) {
    return 'A exclusão de contas Apple ainda depende da revogação da autorização no servidor. Nada foi excluído por esta solicitação.';
  }
  if (code == 'avatar_cleanup_failed' || code == 'account_delete_failed') {
    return 'A exclusão não foi concluída. Sua foto pode já ter sido removida, mas a conta e os registros locais foram preservados. Tente novamente.';
  }
  if (code == 'unauthorized') {
    return 'Não foi possível confirmar a exclusão com esta sessão. Seus dados locais não foram apagados. Entre novamente ou procure o suporte.';
  }
  return 'Não foi possível confirmar a exclusão. Seus dados locais foram preservados. Verifique sua conexão e tente novamente.';
}
