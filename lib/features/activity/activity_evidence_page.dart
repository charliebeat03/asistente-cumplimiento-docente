import 'dart:io';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../app/docentrack_mark.dart';
import '../../data/models/activity_models.dart';
import '../../data/repositories/teaching_activity_repository.dart';
import '../notifications/local_notification_service.dart';

/// Captura ubicación obligatoria y fotografía opcional para una confirmación.
class ActivityEvidencePage extends StatefulWidget {
  const ActivityEvidencePage({
    super.key,
    required this.activity,
    required this.repository,
    required this.notifications,
  });

  final TeachingActivity activity;
  final TeachingActivityRepository repository;
  final LocalNotificationService notifications;

  @override
  State<ActivityEvidencePage> createState() => _ActivityEvidencePageState();
}

class _ActivityEvidencePageState extends State<ActivityEvidencePage> {
  final _notes = TextEditingController();
  final _picker = ImagePicker();
  XFile? _photo;
  Position? _position;
  bool _loadingLocation = false;
  bool _saving = false;
  String? _locationError;

  @override
  void initState() {
    super.initState();
    _captureLocation();
  }

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  Future<void> _captureLocation() async {
    setState(() {
      _loadingLocation = true;
      _locationError = null;
    });
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        throw StateError(
            'Activa la ubicación/GPS del teléfono para continuar.');
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied) {
        throw StateError(
            'Se necesita permiso de ubicación para guardar la evidencia.');
      }
      if (permission == LocationPermission.deniedForever) {
        throw StateError(
            'El permiso está bloqueado. Habilítalo en Ajustes de Android.');
      }
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 25),
        ),
      );
      if (!mounted) return;
      setState(() => _position = position);
    } catch (error) {
      if (!mounted) return;
      setState(() =>
          _locationError = error.toString().replaceFirst('Bad state: ', ''));
    } finally {
      if (mounted) setState(() => _loadingLocation = false);
    }
  }

  Future<void> _pickPhoto(ImageSource source) async {
    try {
      final photo = await _picker.pickImage(
        source: source,
        imageQuality: 82,
        maxWidth: 1600,
      );
      if (photo != null && mounted) setState(() => _photo = photo);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No se pudo seleccionar la foto: $error')),
      );
    }
  }

  Future<String?> _persistPhoto() async {
    final photo = _photo;
    if (photo == null) return null;
    final directory = await getApplicationDocumentsDirectory();
    final evidenceDirectory = Directory(p.join(directory.path, 'evidence'));
    await evidenceDirectory.create(recursive: true);
    final extension =
        p.extension(photo.path).isEmpty ? '.jpg' : p.extension(photo.path);
    final target = p.join(
      evidenceDirectory.path,
      'evidence_${DateTime.now().microsecondsSinceEpoch}$extension',
    );
    return (await File(photo.path).copy(target)).path;
  }

  Future<void> _save() async {
    final position = _position;
    if (position == null || _saving) return;
    setState(() => _saving = true);
    String? photoPath;
    try {
      final now = DateTime.now();
      photoPath = await _persistPhoto();
      final evidence = ActivityEvidence(
        id: '',
        activityId: widget.activity.id,
        confirmedAt: now,
        latitude: position.latitude,
        longitude: position.longitude,
        accuracyMeters: position.accuracy,
        locationCapturedAt: position.timestamp,
        photoPath: photoPath,
        notes: _notes.text.trim().isEmpty ? null : _notes.text.trim(),
        confirmationType: ConfirmationType.onTime,
      );
      await widget.repository.recordConfirmation(widget.activity, evidence);
      await _cancelReminder(widget.activity.id);
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (error) {
      await _deleteQuietly(photoPath);
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No se pudo guardar la evidencia: $error')),
      );
    }
  }

  /// La confirmación ya quedó persistida; el aviso local es secundario.
  Future<void> _cancelReminder(String activityId) async {
    try {
      await widget.notifications.cancelActivity(activityId);
    } catch (error) {
      debugPrint('No se pudo cancelar el recordatorio: $error');
    }
  }

  Future<void> _deleteQuietly(String? path) async {
    if (path == null) return;
    try {
      final file = File(path);
      if (await file.exists()) await file.delete();
    } on FileSystemException {
      return;
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: docenTrackAppBar('Evidencia de ejecución'),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              'Para confirmar la ejecución se guardará la ubicación actual. La fotografía es opcional.',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 18),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    const Icon(Icons.location_on_outlined),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _loadingLocation
                          ? const Text('Obteniendo ubicación GPS…')
                          : _position != null
                              ? Text(
                                  'Ubicación capturada\n'
                                  '${_position!.latitude.toStringAsFixed(6)}, '
                                  '${_position!.longitude.toStringAsFixed(6)}\n'
                                  'Precisión: ${_position!.accuracy.toStringAsFixed(0)} m',
                                )
                              : Text(
                                  _locationError ?? 'Ubicación no disponible'),
                    ),
                    IconButton(
                      tooltip: 'Reintentar ubicación',
                      onPressed: _loadingLocation ? null : _captureLocation,
                      icon: const Icon(Icons.refresh),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text('Fotografía opcional',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            if (_photo != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.file(File(_photo!.path),
                    height: 190, fit: BoxFit.cover),
              )
            else
              Container(
                height: 110,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  border: Border.all(
                      color: Theme.of(context).colorScheme.outlineVariant),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.add_a_photo_outlined, size: 36),
              ),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _pickPhoto(ImageSource.camera),
                    icon: const Icon(Icons.camera_alt_outlined),
                    label: const Text('Cámara'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _pickPhoto(ImageSource.gallery),
                    icon: const Icon(Icons.photo_library_outlined),
                    label: const Text('Galería'),
                  ),
                ),
              ],
            ),
            TextField(
              controller: _notes,
              maxLines: 3,
              maxLength: 500,
              decoration: const InputDecoration(
                labelText: 'Observaciones (opcional)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _position == null || _saving ? null : _save,
              icon: _saving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.verified_outlined),
              label: const Text('Guardar confirmación'),
            ),
          ],
        ),
      );
}
