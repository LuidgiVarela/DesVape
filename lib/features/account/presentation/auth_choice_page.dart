import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/l10n/localized_context.dart';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../core/l10n/language_menu.dart';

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
  String Function(AppLocalizations)? _feedback;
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
          _feedback = (s) => s.finishSigningInInYour;
        });
      }
    } on ProviderCancelled {
      if (mounted) {
        setState(() => _feedback = (s) => s.youCanceledSignInYou);
      }
    } on ProviderLaunchFailed {
      if (mounted) {
        setState(() => _feedback = (s) => s.couldNotOpenTheBrowser);
      }
    } on ProviderUnavailable {
      if (mounted) {
        setState(() => _feedback = (s) => s.thisSignInMethodIs);
      }
    } catch (_) {
      if (mounted) {
        setState(() => _feedback = (s) => s.couldNotStartSignIn);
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
          const Align(
            alignment: AlignmentDirectional.centerEnd,
            child: LanguageMenu(compact: true),
          ),
          const SizedBox(height: 16),
          Text('DesVape', style: Theme.of(context).textTheme.displaySmall),
          const SizedBox(height: 12),
          Text(context.l10n.welcomeTitle),
          const SizedBox(height: 40),
          if (ref.watch(accountProvider).linkError)
            Semantics(
              liveRegion: true,
              child: Text(context.l10n.couldNotVerifyTheSign),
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
              child: Semantics(
                liveRegion: true,
                child: Text(_feedback!(context.l10n)),
              ),
            ),
          if (_waitingForGoogle)
            TextButton(
              onPressed: () => setState(() {
                _waitingForGoogle = false;
                _feedback = null;
              }),
              child: Text(context.l10n.backToSignInOptions),
            ),
          Center(child: Text(context.l10n.signInSeparator)),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _locked ? null : () => context.push('/criar-conta'),
            child: Text(context.l10n.continueWithEmail),
          ),
          TextButton(
            onPressed: _locked ? null : () => context.push('/entrar'),
            child: Text(context.l10n.alreadyHaveAnAccountSign),
          ),
          if (ref.watch(allowGuestProvider))
            TextButton(
              onPressed: _locked
                  ? null
                  : () => ref.read(accountProvider.notifier).enterGuest(),
              child: Text(context.l10n.continueWithoutAnAccountDevelopment),
            ),
        ],
      ),
    );
  }
}
