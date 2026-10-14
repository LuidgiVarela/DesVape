import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../shared/widgets/app_page.dart';
import '../../../shared/widgets/app_sheet.dart';
import '../../../shared/widgets/async_action_button.dart';
import '../../../shared/widgets/journey_view.dart';
import '../../../shared/widgets/metric_card.dart';
import '../../account/presentation/account_controller.dart';
import '../../account/presentation/auth_feedback.dart';
import '../../profile/presentation/profile_editor.dart';
import '../../profile/presentation/mascot_sound_toggle.dart';
import '../../plans/presentation/subscription_controller.dart';
import 'notification_preferences.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = AppLocalizations.of(context);
    final account = ref.watch(accountProvider);
    Future<void> info(String title, String body) async {
      await showAppSheet(
        context,
        title: title,
        body: body,
        closeLabel: s.backButton,
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Configurações')),
      body: JourneyView(
        builder: (context, data, now) => AppPage(
          children: [
            MetricCard(
              title: 'Conta',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    account.signedIn
                        ? account.email
                        : 'Modo local de desenvolvimento',
                  ),
                  if (account.signedIn)
                    Text(
                      'Acesso: ${account.providers.isEmpty ? 'conta autenticada' : account.providers.join(', ')}',
                    ),
                  if (account.signedIn && account.providers.contains('email'))
                    AsyncActionButton(
                      label: 'Alterar senha',
                      secondary: true,
                      action: () async {
                        try {
                          await ref
                              .read(accountProvider.notifier)
                              .recover(account.email);
                          if (context.mounted) {
                            await info(
                              'Confira seu e-mail',
                              'Enviamos um link para definir uma nova senha.',
                            );
                          }
                          return true;
                        } catch (error) {
                          if (context.mounted) {
                            await info(
                              'Não foi possível enviar',
                              authFeedback(error, s),
                            );
                          }
                          return false;
                        }
                      },
                    ),
                  AsyncActionButton(
                    label: s.signOut,
                    secondary: true,
                    action: () async {
                      final confirmed = await showAppSheet(
                        context,
                        title: s.signOut,
                        body: s.logoutHint,
                        closeLabel: s.cancelButton,
                        confirmLabel: s.signOut,
                      );
                      if (confirmed != true) return false;
                      try {
                        await ref.read(accountProvider.notifier).signOut();
                        return true;
                      } catch (error) {
                        if (context.mounted) {
                          await info(s.signOut, authFeedback(error, s));
                        }
                        return false;
                      }
                    },
                  ),
                ],
              ),
            ),
            const MetricCard(
              title: 'Notificações',
              child: NotificationPreferences(),
            ),
            MetricCard(
              title: 'Aparência',
              child: ListTile(
                key: const Key('editAppearance'),
                contentPadding: EdgeInsets.zero,
                title: Text(appearanceLabel(s, data.settings.appearance)),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => editAppearance(context, data.settings.appearance),
              ),
            ),
            const MetricCard(
              title: 'Mascote e experiência',
              child: MascotSoundToggle(),
            ),
            MetricCard(
              title: 'Assinatura',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    ref.watch(subscriptionProvider).entitlement.hasAccess
                        ? 'DesVape • acesso ativo'
                        : 'Assinatura ainda não verificada',
                  ),
                  TextButton(
                    onPressed: () => context.push('/planos'),
                    child: const Text('Ver planos'),
                  ),
                  AsyncActionButton(
                    label: 'Restaurar compras',
                    secondary: true,
                    action: () async {
                      try {
                        await ref.read(subscriptionProvider.notifier).restore();
                        return true;
                      } catch (_) {
                        if (context.mounted) {
                          await info(
                            'Restaurar compras',
                            'A cobrança ainda não está integrada. Nenhuma compra foi alterada.',
                          );
                        }
                        return false;
                      }
                    },
                  ),
                  const Text(
                    'Gerenciamento de assinatura disponível após integrar a loja.',
                  ),
                ],
              ),
            ),
            MetricCard(
              title: 'Privacidade e dados',
              child: Column(
                children: [
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Onde meus dados ficam?'),
                    onTap: () => info(
                      'Seus dados',
                      'Jornada, puffs, motivos, preferências e jogos ficam neste aparelho, separados por conta. E-mail e sessão são gerenciados pelo Supabase Auth. Nome e foto própria ficam no perfil remoto; fotos usam armazenamento privado. Não há sincronização da jornada.',
                    ),
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Excluir conta'),
                    subtitle: const Text('Fluxo em preparação'),
                    onTap: () => info(
                      'Excluir conta',
                      'A exclusão segura da conta remota ainda não está disponível nesta versão. Sair não exclui a conta nem os dados. Esse fluxo precisa ser concluído antes do lançamento.',
                    ),
                  ),
                  const ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text('Exportar dados'),
                    subtitle: Text('Disponível em uma próxima etapa'),
                  ),
                ],
              ),
            ),
            MetricCard(
              title: 'Sobre',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('DesVape • 0.1.0 (1)'),
                  Text(s.productNotice),
                  TextButton(
                    onPressed: () => info(
                      'Documentos e suporte',
                      'Política de privacidade, termos e canal público de suporte ainda precisam ser publicados antes do lançamento.',
                    ),
                    child: const Text('Privacidade, termos e suporte'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
