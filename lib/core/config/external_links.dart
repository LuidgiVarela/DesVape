import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'legal_links.dart';

Future<void> openPublicLink(BuildContext context, String value) async {
  final opened = await tryPublicLink(
    value,
    (uri) => launchUrl(uri, mode: LaunchMode.externalApplication),
  );
  if (!opened && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Não foi possível abrir a página. Verifique sua conexão e tente novamente.',
        ),
      ),
    );
  }
}
