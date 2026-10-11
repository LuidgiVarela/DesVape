import 'package:flutter/material.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../shared/widgets/async_action_button.dart';
import '../../journey/domain/models.dart';

class NameEditor extends StatefulWidget {
  const NameEditor({
    required this.name,
    required this.onSave,
    this.onPhoto,
    super.key,
  });
  final String name;
  final Future<bool> Function(String) onSave;
  final VoidCallback? onPhoto;
  @override
  State<NameEditor> createState() => _NameEditorState();
}

class _NameEditorState extends State<NameEditor> {
  late final _text = TextEditingController(text: widget.name);
  final _form = GlobalKey<FormState>();
  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          24,
          16,
          24,
          24 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Form(
          key: _form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                s.editPersonal,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 20),
              if (widget.onPhoto != null)
                TextButton.icon(
                  key: const Key('editProfilePhoto'),
                  onPressed: widget.onPhoto,
                  icon: const Icon(Icons.photo_library_outlined),
                  label: Text(s.changePhoto),
                ),
              TextFormField(
                key: const Key('profileName'),
                controller: _text,
                maxLength: 40,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(labelText: s.profileNameOnly),
                validator: (value) {
                  try {
                    AppSettings.validatePersonalDetails(value ?? '', 0);
                    return null;
                  } catch (_) {
                    return s.invalidName;
                  }
                },
              ),
              AsyncActionButton(
                key: const Key('savePersonal'),
                label: s.savePersonal,
                action: () async =>
                    _form.currentState!.validate() &&
                    await widget.onSave(_text.text),
                onSuccess: () => Navigator.pop(context, true),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(s.cancelButton),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
