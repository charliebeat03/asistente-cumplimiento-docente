import 'package:flutter/material.dart';

import '../models/catalog_models.dart';
import '../validation/catalog_validators.dart';

/// Abre el formulario de un catálogo como hoja inferior y devuelve el
/// resultado, o `null` si el usuario cancela.
Future<CatalogEntry?> showCatalogEntryForm(
  BuildContext context, {
  required CatalogKind kind,
  CatalogEntry? initial,
}) {
  return showModalBottomSheet<CatalogEntry>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) {
      return Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: CatalogEntryForm(kind: kind, initial: initial),
      );
    },
  );
}

/// Formulario reutilizable para asignaturas, grupos y tipos de actividad.
///
/// Solo muestra los campos que el contrato aprobado define para cada catálogo:
/// nombre obligatorio; código para asignaturas; descripción para grupos y tipos.
class CatalogEntryForm extends StatefulWidget {
  const CatalogEntryForm({super.key, required this.kind, this.initial});

  final CatalogKind kind;
  final CatalogEntry? initial;

  @override
  State<CatalogEntryForm> createState() => _CatalogEntryFormState();
}

class _CatalogEntryFormState extends State<CatalogEntryForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _codeController;
  late final TextEditingController _descriptionController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initial?.name);
    _codeController = TextEditingController(text: widget.initial?.code);
    _descriptionController = TextEditingController(
      text: widget.initial?.description,
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _codeController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isEditing = widget.initial != null;
    final singular = widget.kind.singularLabel.toLowerCase();
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                isEditing ? 'Editar $singular' : 'Añadir $singular',
                style: theme.textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nameController,
                autofocus: true,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: '${widget.kind.singularLabel} *',
                ),
                validator: (value) => CatalogValidators.requiredName(value),
              ),
              if (widget.kind.supportsCode) ...[
                const SizedBox(height: 12),
                TextFormField(
                  controller: _codeController,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Código (opcional)',
                  ),
                  validator: (value) => CatalogValidators.optionalCode(value),
                ),
              ],
              if (widget.kind.supportsDescription) ...[
                const SizedBox(height: 12),
                TextFormField(
                  controller: _descriptionController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Descripción (opcional)',
                  ),
                  validator: (value) =>
                      CatalogValidators.optionalDescription(value),
                ),
              ],
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: _submit,
                icon: const Icon(Icons.save_outlined),
                label: const Text('Guardar'),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Cancelar'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    final code = _codeController.text.trim();
    final description = _descriptionController.text.trim();
    final initial = widget.initial;
    Navigator.of(context).pop(
      CatalogEntry(
        id: initial?.id ?? 'local-${DateTime.now().microsecondsSinceEpoch}',
        kind: widget.kind,
        name: _nameController.text.trim(),
        code: code.isEmpty ? null : code,
        description: description.isEmpty ? null : description,
        isActive: initial?.isActive ?? true,
      ),
    );
  }
}
