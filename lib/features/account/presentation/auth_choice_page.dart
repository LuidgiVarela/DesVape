import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../shared/widgets/app_page.dart';
import '../domain/account_repository.dart';
import 'account_controller.dart';

class AuthChoicePage extends ConsumerStatefulWidget {
  const AuthChoicePage({super.key});
  @override
  ConsumerState<AuthChoicePage> createState() => _AuthChoicePageState();
}

class _AuthChoicePageState extends ConsumerState<AuthChoicePage> {
  bool _busy = false;
  String? _feedback;
  Future<void> _social(SocialProvider provider) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _feedback = null;
    });
    try {
      await ref.read(accountProvider.notifier).signInProvider(provider);
      if (mounted) {
        setState(
          () => _feedback = 'Conclua no navegador e volte ao DesVape. Se cancelou, escolha outra forma de entrar.',
        );
      }
    } on ProviderUnavailable {
      if (mounted) {
        setState(
          () => _feedback = 'Este método ainda não está configurado nesta versão. Continue com e-mail.',
        );
      }
    } catch (_) {
      if (mounted) {
        setState(
          () => _feedback = 'Não foi possível iniciar o acesso. Tente novamente ou use e-mail.',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final providers = defaultTargetPlatform == TargetPlatform.iOS
        ? [SocialProvider.apple, SocialProvider.google]
        : [SocialProvider.google, SocialProvider.apple];
    return Scaffold(
      body: AppPage(
        children: [
          const SizedBox(height: 64),
          Text('DesVape', style: Theme.of(context).textTheme.displaySmall),
          const SizedBox(height: 12),
          const Text('Seu ritmo. Seu progresso.'),
          const SizedBox(height: 40),
          if (ref.watch(accountProvider).linkError)
            const Text(
              'Não foi possível validar o retorno do login. Tente entrar novamente.',
            ),
          for (final provider in providers)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: OutlinedButton(
                onPressed: _busy ? null : () => _social(provider),
                child: Text(
                  'Continuar com ${provider == SocialProvider.apple ? 'Apple' : 'Google'}',
                ),
              ),
            ),
          if (_busy) const LinearProgressIndicator(),
          if (_feedback != null)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Text(_feedback!),
            ),
          const Center(child: Text('ou')),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _busy ? null : () => context.push('/criar-conta'),
            child: const Text('Continuar com e-mail'),
          ),
          TextButton(
            onPressed: _busy ? null : () => context.push('/entrar'),
            child: const Text('Já tem uma conta? Entrar'),
          ),
          if (ref.watch(allowGuestProvider))
            TextButton(
              onPressed: _busy
                  ? null
                  : () => ref.read(accountProvider.notifier).enterGuest(),
              child: const Text('Continuar sem conta • desenvolvimento'),
            ),
        ],
      ),
    );
  }
}
