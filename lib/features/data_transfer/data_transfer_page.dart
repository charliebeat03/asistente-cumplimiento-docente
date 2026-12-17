import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../../app/docentrack_mark.dart';
import '../../core/database/app_database.dart';
import 'data_transfer_service.dart';

/// Exporta e importa copias JSON sin depender de Internet.
class DataTransferPage extends StatefulWidget {
  const DataTransferPage({
    super.key,
    required this.database,
    required this.onImported,
  });

  final AppDatabase database;
  final VoidCallback onImported;

  @override
  State<DataTransferPage> createState() => _DataTransferPageState();
}

class _DataTransferPageState extends State<DataTransferPage> {
  late final DataTransferService _service;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _service = DataTransferService(widget.database);
  }

  Future<void> _export() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final json = await _service.exportJson();
      final now = DateTime.now();
      final filename =
          'DocenTrack_respaldo_${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}.json';
      final path = await FilePicker.platform.saveFile(
        dialogTitle: 'Guardar copia de DocenTrack',
        fileName: filename,
        type: FileType.custom,
        allowedExtensions: ['json'],
        bytes: Uint8List.fromList(utf8.encode(json)),
      );
      if (!mounted) return;
      _message(path == null
          ? 'Exportación cancelada.'
          : 'Copia guardada correctamente.');
    } catch (error) {
      if (mounted) _message('No se pudo exportar: $error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _import() async {
    if (_busy) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Importar copia'),
        content: const Text(
          'Los registros se combinarán con los actuales. Si ya existe un registro con el mismo identificador, se conservará el que está en este teléfono. No se borrarán datos.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Elegir archivo'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _busy = true);
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
        withData: true,
      );
      if (result == null || result.files.isEmpty) return;
      final bytes = result.files.single.bytes;
      if (bytes == null) {
        throw const FormatException('No se pudo leer el archivo seleccionado.');
      }
      final count = await _service.importJson(utf8.decode(bytes));
      widget.onImported();
      if (!mounted) return;
      _message('Copia combinada. Registros procesados: $count.');
    } catch (error) {
      if (mounted) _message('No se pudo importar: $error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _message(String value) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(value)),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: docenTrackAppBar('Copias de seguridad'),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.backup_outlined, size: 34),
                    const SizedBox(height: 12),
                    Text(
                      'Protege tus datos',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Guarda asignaturas, grupos, turnos, actividades, historial y evidencias en un archivo JSON que puedes conservar o trasladar a otro dispositivo.',
                    ),
                    const SizedBox(height: 18),
                    FilledButton.icon(
                      onPressed: _busy ? null : _export,
                      icon: const Icon(Icons.file_download_outlined),
                      label: const Text('Exportar copia'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.restore_outlined, size: 34),
                    const SizedBox(height: 12),
                    Text(
                      'Restaurar o combinar',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Importa una copia anterior. Los datos se agregan sin reemplazar los registros que ya existan con el mismo identificador.',
                    ),
                    const SizedBox(height: 18),
                    OutlinedButton.icon(
                      onPressed: _busy ? null : _import,
                      icon: const Icon(Icons.file_upload_outlined),
                      label: const Text('Importar copia'),
                    ),
                  ],
                ),
              ),
            ),
            if (_busy) ...[
              const SizedBox(height: 20),
              const LinearProgressIndicator(),
              const SizedBox(height: 8),
              const Text('Procesando datos…', textAlign: TextAlign.center),
            ],
            const SizedBox(height: 12),
            const Text(
              'La copia incluye las fotografías de evidencia que todavía estén disponibles en el almacenamiento de la aplicación. Mantén una copia fuera del teléfono.',
              style: TextStyle(fontSize: 12),
            ),
          ],
        ),
      );
}
