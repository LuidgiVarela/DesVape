import '../../../core/l10n/localized_context.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/observability/product_events.dart';
import '../../../shared/widgets/app_page.dart';
import '../../../shared/widgets/journey_visuals.dart';
import '../domain/account_repository.dart';
import 'account_controller.dart';
import 'auth_feedback.dart';

enum AuthFormMode { signIn, signUp, recover, password }

class AuthPage extends ConsumerStatefulWidget {
  const AuthPage({this.mode = AuthFormMode.signIn, super.key});
  final AuthFormMode mode;
  @override
  ConsumerState<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends ConsumerState<AuthPage> {
  // Leave room for floating labels when a short viewport scrolls to the caret.
  static const _fieldScrollPadding = EdgeInsets.fromLTRB(20, 36, 20, 20);
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirmation = TextEditingController();
  bool _busy = false;
  bool _visible = false;
  bool _emailSent = false;
  Object? _error;
  @override
  void initState() {
    super.initState();
    for (final field in [_email, _password, _confirmation]) {
      field.addListener(_refresh);
    }
  }

  void _refresh() => setState(() {});

  void _showError(Object error) {
    if (!mounted) return;
    productTelemetry.failure(FailureArea.auth);
    setState(() => _error = error);
  }

  bool get _valid =>
      (widget.mode == AuthFormMode.password ||
          AccountValidation.email(_email.text)) &&
      (widget.mode == AuthFormMode.recover ||
          (widget.mode == AuthFormMode.signIn
              ? _password.text.isNotEmpty
              : AccountValidation.password(_password.text))) &&
      (!(widget.mode == AuthFormMode.signUp ||
              widget.mode == AuthFormMode.password) ||
          _confirmation.text == _password.text);
  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _confirmation.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy ||
        ref.read(accountRepositoryProvider) == null ||
        !_form.currentState!.validate()) {
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final controller = ref.read(accountProvider.notifier);
      switch (widget.mode) {
        case AuthFormMode.signIn:
          await controller.signIn(_email.text, _password.text);
        case AuthFormMode.signUp:
          if (!await controller.signUp(_email.text, _password.text) &&
              mounted) {
            setState(() => _emailSent = true);
          }
        case AuthFormMode.recover:
          await controller.recover(_email.text);
          if (mounted) setState(() => _emailSent = true);
        case AuthFormMode.password:
          await controller.updatePassword(_password.text);
      }
      if (mounted) {
        _password.clear();
        _confirmation.clear();
      }
    } catch (error) {
      _showError(error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _sentView(AppLocalizations s) => AppPage(
    children: [
      const Icon(Icons.mark_email_read_outlined, size: 44),
      const SizedBox(height: 24),
      PageHeading(title: s.authEmailTitle),
      Text(
        widget.mode == AuthFormMode.signUp
            ? s.authSignupSent
            : s.authRecoverySent,
      ),
      const SizedBox(height: 12),
      Text(_email.text.trim(), style: Theme.of(context).textTheme.titleMedium),
      const SizedBox(height: 16),
      if (widget.mode == AuthFormMode.signUp) Text(s.authSignupInstructions),
      if (ref.watch(accountProvider).linkError) ...[
        const SizedBox(height: 16),
        Semantics(liveRegion: true, child: Text(s.authExpiredLink)),
      ],
      const SizedBox(height: 24),
      FilledButton(
        onPressed: () => context.pushReplacement('/entrar'),
        child: Text(s.signIn),
      ),
      TextButton(
        onPressed: () => setState(() {
          _emailSent = false;
          _error = null;
        }),
        child: Text(s.authBackToForm),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final error = _error;
    final mode = widget.mode;
    final configured = ref.watch(accountRepositoryProvider) != null;
    final title = switch (mode) {
      AuthFormMode.signIn => s.signIn,
      AuthFormMode.signUp => s.signUp,
      AuthFormMode.recover => s.recoverAccount,
      AuthFormMode.password => s.newPassword,
    };
    return Scaffold(
      appBar: AppBar(
        title: Text(s.appName),
        leading: IconButton(
          key: const Key('authBack'),
          tooltip: mode == AuthFormMode.password
              ? context.l10n.cancelPasswordRecovery
              : MaterialLocalizations.of(context).backButtonTooltip,
          icon: const BackButtonIcon(),
          onPressed: _busy
              ? null
              : () async {
                  if (mode == AuthFormMode.password) {
                    // Recovery is a guarded root: exiting must end that session first.
                    setState(() => _busy = true);
                    try {
                      await ref.read(accountProvider.notifier).signOut();
                    } catch (error) {
                      _showError(error);
                    } finally {
                      if (mounted) setState(() => _busy = false);
                    }
                  } else if (context.canPop()) {
                    context.pop();
                  } else {
                    context.go('/acesso');
                  }
                },
        ),
      ),
      body: _emailSent
          ? _sentView(s)
          : AppPage(
              children: [
                PageHeading(
                  title: mode == AuthFormMode.signIn ? s.authHeadline : title,
                  eyebrow: s.appName,
                ),
                Text(s.authSubtitle),
                const SizedBox(height: 28),
                if (!configured)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 20),
                    child: Semantics(
                      liveRegion: true,
                      child: Text(switch (ref.watch(
                        accountStartupIssueProvider,
                      )) {
                        AccountStartupIssue.configuration =>
                          s.authConfigMissing,
                        AccountStartupIssue.secureStorage =>
                          s.authStorageUnavailable,
                        AccountStartupIssue.initialization =>
                          s.authStartupFailed,
                      }),
                    ),
                  ),
                Form(
                  key: _form,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  child: AutofillGroup(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (mode != AuthFormMode.password) ...[
                          TextFormField(
                            key: const Key('authEmail'),
                            controller: _email,
                            scrollPadding: _fieldScrollPadding,
                            enabled: !_busy,
                            keyboardType: TextInputType.emailAddress,
                            autofillHints: const [AutofillHints.email],
                            autocorrect: false,
                            decoration: InputDecoration(
                              labelText: s.emailLabel,
                            ),
                            validator: (v) => AccountValidation.email(v ?? '')
                                ? null
                                : s.emailInvalid,
                          ),
                          const SizedBox(height: 16),
                        ],
                        if (mode != AuthFormMode.recover) ...[
                          TextFormField(
                            key: const Key('authPassword'),
                            controller: _password,
                            scrollPadding: _fieldScrollPadding,
                            enabled: !_busy,
                            obscureText: !_visible,
                            autocorrect: false,
                            enableSuggestions: false,
                            autofillHints: [
                              mode == AuthFormMode.signIn
                                  ? AutofillHints.password
                                  : AutofillHints.newPassword,
                            ],
                            decoration: InputDecoration(
                              labelText: s.passwordLabel,
                              suffixIcon: IconButton(
                                tooltip: s.passwordLabel,
                                onPressed: () =>
                                    setState(() => _visible = !_visible),
                                icon: Icon(
                                  _visible
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined,
                                ),
                              ),
                            ),
                            validator: (v) => mode == AuthFormMode.signIn
                                ? ((v ?? '').isNotEmpty
                                      ? null
                                      : s.authPasswordRequired)
                                : AccountValidation.password(v ?? '')
                                ? null
                                : s.passwordInvalid,
                          ),
                          const SizedBox(height: 16),
                        ],
                        if (mode == AuthFormMode.signUp ||
                            mode == AuthFormMode.password) ...[
                          TextFormField(
                            key: const Key('authConfirmation'),
                            controller: _confirmation,
                            scrollPadding: _fieldScrollPadding,
                            enabled: !_busy,
                            obscureText: true,
                            autocorrect: false,
                            enableSuggestions: false,
                            decoration: InputDecoration(
                              labelText: s.confirmPassword,
                            ),
                            validator: (v) =>
                                v == _password.text ? null : s.passwordMismatch,
                          ),
                          const SizedBox(height: 16),
                        ],
                        if (error != null ||
                            ref.watch(accountProvider).linkError)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: Semantics(
                              liveRegion: true,
                              child: Text(
                                error == null
                                    ? s.authExpiredLink
                                    : authFeedback(error, s),
                              ),
                            ),
                          ),
                        FilledButton(
                          key: const Key('authSubmit'),
                          onPressed: _busy || !configured || !_valid
                              ? null
                              : _submit,
                          child: _busy
                              ? Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Text(s.saving),
                                  ],
                                )
                              : Text(
                                  _busy
                                      ? s.saving
                                      : mode == AuthFormMode.recover
                                      ? s.sendRecovery
                                      : mode == AuthFormMode.password
                                      ? s.savePassword
                                      : title,
                                ),
                        ),
                        if (configured && !_valid && !_busy)
                          Padding(
                            padding: const EdgeInsets.only(top: 12),
                            child: Text(
                              s.authCompleteFields,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                if (mode == AuthFormMode.signIn) ...[
                  TextButton(
                    onPressed: _busy ? null : () => context.push('/recuperar'),
                    child: Text(s.forgotPassword),
                  ),
                  OutlinedButton(
                    onPressed: _busy
                        ? null
                        : () => context.pushReplacement('/criar-conta'),
                    child: Text(s.signUp),
                  ),
                ] else if (mode != AuthFormMode.password)
                  TextButton(
                    onPressed: _busy
                        ? null
                        : () => context.pushReplacement('/entrar'),
                    child: Text(s.signIn),
                  ),
                const SizedBox(height: 24),
                Text(
                  s.accountEmailHint,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                if (mode == AuthFormMode.signIn &&
                    ref.watch(allowGuestProvider))
                  TextButton(
                    key: const Key('guestAccess'),
                    onPressed: _busy
                        ? null
                        : () => ref.read(accountProvider.notifier).enterGuest(),
                    child: Text(s.guestAccess),
                  ),
                if (mode == AuthFormMode.password)
                  TextButton(
                    onPressed: _busy
                        ? null
                        : () async {
                            setState(() => _busy = true);
                            try {
                              await ref
                                  .read(accountProvider.notifier)
                                  .signOut();
                            } catch (error) {
                              _showError(error);
                            } finally {
                              if (mounted) setState(() => _busy = false);
                            }
                          },
                    child: Text(s.signOut),
                  ),
              ],
            ),
    );
  }
}
