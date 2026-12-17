import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../shared/widgets/app_page.dart';
import '../domain/account_repository.dart';
import 'account_controller.dart';
import 'social_sign_in_button.dart';

class AuthChoicePage extends ConsumerStatefulWidget {
  const AuthChoicePage({super.key});
  @override
  ConsumerState<AuthChoicePage> createState() => _AuthChoicePageState();
}

class _AuthChoicePageState extends ConsumerState<AuthChoicePage> {
  bool _busy = false;
  bool _waitingForGoogle = false;
  bool get _locked => _busy || _waitingForGoogle;
  String? _feedback;
  Future<void> _social(SocialProvider provider) async {
    if (_locked) return;
    setState(() {
      _busy = true;
      _feedback = null;
    });
    try {
      await ref.read(accountProvider.notifier).signInProvider(provider);
      if (mounted &&
          !ref.read(accountProvider).signedIn &&
          !ref.read(accountProvider).linkError &&
          provider == SocialProvider.google) {
        setState(() {
          _waitingForGoogle = true;
          _feedback = 'Conclua o acesso no navegador. Se fechou ou cancelou, volte às opções abaixo.';
        });
      }
    } on ProviderCancelled {
      if (mounted) {
        setState(
          () => _feedback =
              'Você cancelou o acesso. Pode tentar novamente quando quiser.',
        );
      }
    } on ProviderLaunchFailed {
      if (mounted) {
        setState(
          () => _feedback = 'Não foi possível abrir o navegador. Tente novamente ou use e-mail.',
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
    ref.listen(accountProvider, (_, next) {
      if (next.linkError && mounted) {
        setState(() {
          _waitingForGoogle = false;
          _feedback = null;
        });
      }
    });
    final repository = ref.watch(accountRepositoryProvider);
    final providers = [
      if (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS)
        SocialProvider.apple,
      SocialProvider.google,
    ];
    return Scaffold(
      body: AppPage(
        children: [
          const SizedBox(height: 64),
          Text('DesVape', style: Theme.of(context).textTheme.displaySmall),
          const SizedBox(height: 12),
          const Text('Seu ritmo. Seu progresso.'),
          const SizedBox(height: 40),
          if (ref.watch(accountProvider).linkError)
            Semantics(
              liveRegion: true,
              child: const Text(
                'Não foi possível validar o retorno do login. Tente entrar novamente.',
              ),
            ),
          for (final provider in providers)
            if ((kDebugMode && provider == SocialProvider.google) ||
                (repository is SocialAccountRepository &&
                    (repository as SocialAccountRepository).available(
                      provider,
                    )))
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: SocialSignInButton(
                  provider: provider,
                  onPressed: _locked ? null : () => _social(provider),
                ),
              ),
          if (_busy) const LinearProgressIndicator(),
          if (_feedback != null)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Semantics(liveRegion: true, child: Text(_feedback!)),
            ),
          if (_waitingForGoogle)
            TextButton(
              onPressed: () => setState(() {
                _waitingForGoogle = false;
                _feedback = null;
              }),
              child: const Text('Voltar às opções de acesso'),
            ),
          const Center(child: Text('ou')),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _locked ? null : () => context.push('/criar-conta'),
            child: const Text('Continuar com e-mail'),
          ),
          TextButton(
            onPressed: _locked ? null : () => context.push('/entrar'),
            child: const Text('Já tem uma conta? Entrar'),
          ),
          if (ref.watch(allowGuestProvider))
            TextButton(
              onPressed: _locked
                  ? null
                  : () => ref.read(accountProvider.notifier).enterGuest(),
              child: const Text('Continuar sem conta • desenvolvimento'),
            ),
        ],
      ),
    );
  }
}
