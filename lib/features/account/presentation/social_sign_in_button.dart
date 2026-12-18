import '../../../core/l10n/localized_context.dart';

import 'package:flutter/material.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

import '../domain/account_repository.dart';

class SocialSignInButton extends StatelessWidget {
  const SocialSignInButton({
    required this.provider,
    required this.onPressed,
    super.key,
  });
  final SocialProvider provider;
  final VoidCallback? onPressed;
  static const googleLogo = 'assets/brand/google-sign-in.png';

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    const radius = BorderRadius.all(Radius.circular(14));
    final apple = provider == SocialProvider.apple;
    final foreground = apple
        ? (dark ? Colors.black : Colors.white)
        : (dark ? const Color(0xffe3e3e3) : const Color(0xff1f1f1f));
    return OutlinedButton(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(double.infinity, 54),
        textStyle: Theme.of(context).textTheme.labelLarge
            ?.copyWith(fontSize: 16, fontWeight: FontWeight.w600),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        backgroundColor: apple
            ? (dark ? Colors.white : Colors.black)
            : (dark ? const Color(0xff131314) : Colors.white),
        foregroundColor: foreground,
        side: BorderSide(
          color: dark ? const Color(0xff8e918f) : const Color(0xff747775),
        ),
        shape: const RoundedRectangleBorder(borderRadius: radius),
      ),
      onPressed: onPressed,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final logo = ExcludeSemantics(
            child: apple
                ? SizedBox.square(
                    dimension: 24,
                    child: FittedBox(
                      fit: BoxFit.contain,
                      child: SizedBox(
                        // Same intrinsic ratio as SignInWithAppleButton.
                        // Keep the shared icon slot square, not the logo.
                        width: 24 * (25 / 31),
                        height: 24,
                        child: CustomPaint(
                          key: const Key('appleSocialLogo'),
                          painter: AppleLogoPainter(color: foreground),
                        ),
                      ),
                    ),
                  )
                : Image.asset(
                    googleLogo,
                    width: 24,
                    height: 24,
                    fit: BoxFit.contain,
                  ),
          );
          final label = Text(
            apple
                ? context.l10n.continueWithApple
                : context.l10n.continueWithGoogle,
            textAlign: TextAlign.center,
          );
          final word = TextPainter(
            text: TextSpan(
              text: context.l10n.continueButton,
              style: DefaultTextStyle.of(context).style,
            ),
            textDirection: Directionality.of(context),
            textScaler: MediaQuery.textScalerOf(context),
          )..layout();
          final stack = word.width > constraints.maxWidth - 72;
          word.dispose();
          return stack
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [logo, const SizedBox(height: 8), label],
                )
              : Row(
                  children: [
                    logo,
                    const SizedBox(width: 12),
                    Expanded(child: label),
                    const SizedBox(width: 36),
                  ],
                );
        },
      ),
    );
  }
}
