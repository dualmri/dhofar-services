import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../core/app_exception.dart';
import '../../core/app_strings.dart';
import '../../core/constants.dart';
import '../../core/validators.dart';
import '../../providers/auth_provider.dart';
import '../../services/location_service.dart';
import '../../services/report_service.dart';
import '../../services/storage_service.dart';

/// Form to report an issue: category, description, optional photo and
/// location. Steps on submit: validate -> upload photo -> save document.
class NewReportScreen extends StatefulWidget {
  const NewReportScreen({super.key});

  @override
  State<NewReportScreen> createState() => _NewReportScreenState();
}

class _NewReportScreenState extends State<NewReportScreen> {
  final _formKey = GlobalKey<FormState>();
  final _descriptionCtrl = TextEditingController();
  final _locationService = LocationService();

  String _category = AppConstants.categories.first;
  File? _photo;
  double? _lat;
  double? _lng;
  bool _gettingLocation = false;
  bool _submitting = false;

  @override
  void dispose() {
    _descriptionCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto(ImageSource source) async {
    // imageQuality + maxWidth compress the photo: faster upload, less data,
    // lower storage cost.
    final picked = await ImagePicker().pickImage(
      source: source,
      imageQuality: 70,
      maxWidth: 1280,
    );
    if (picked != null) setState(() => _photo = File(picked.path));
  }

  Future<void> _getLocation() async {
    setState(() => _gettingLocation = true);
    try {
      final pos = await _locationService.getCurrentPosition();
      if (!mounted) return;
      setState(() {
        _lat = pos.latitude;
        _lng = pos.longitude;
      });
      _show(context.tr('locationSaved'));
    } on AppException catch (e) {
      if (mounted) _show(context.tr(e.messageKey));
    } catch (_) {
      if (mounted) _show(context.tr('errUnknown'));
    } finally {
      if (mounted) setState(() => _gettingLocation = false);
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _submitting = true);

    final user = context.read<AuthProvider>().user!;
    final storage = context.read<StorageService>();
    final reports = context.read<ReportService>();

    try {
      String? photoUrl;
      if (_photo != null) {
        photoUrl = await storage.uploadReportPhoto(user.uid, _photo!);
      }
      await reports.createReport(
        userId: user.uid,
        userEmail: user.email ?? '',
        category: _category,
        description: _descriptionCtrl.text,
        photoUrl: photoUrl,
        latitude: _lat,
        longitude: _lng,
      );
      if (!mounted) return;
      _show(context.tr('reportSent'));
      Navigator.of(context).pop();
    } on AppException catch (e) {
      if (mounted) _show(context.tr(e.messageKey));
    } catch (_) {
      if (mounted) _show(context.tr('errUnknown'));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  void _show(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('newReport'))),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            DropdownButtonFormField<String>(
              initialValue: _category,
              decoration: InputDecoration(labelText: context.tr('category')),
              items: AppConstants.categories
                  .map((c) => DropdownMenuItem(
                        value: c,
                        child: Text(context.tr('cat_$c')),
                      ))
                  .toList(),
              onChanged: (v) => setState(() => _category = v!),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descriptionCtrl,
              maxLines: 4,
              maxLength: AppConstants.descriptionMax,
              decoration: InputDecoration(labelText: context.tr('description')),
              validator: (v) {
                final key = Validators.description(v);
                return key == null ? null : context.tr(key);
              },
            ),
            const SizedBox(height: 8),
            if (_photo != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.file(_photo!, height: 200, fit: BoxFit.cover),
              ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _pickPhoto(ImageSource.camera),
                    icon: const Icon(Icons.camera_alt),
                    label: Text(context.tr('camera')),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _pickPhoto(ImageSource.gallery),
                    icon: const Icon(Icons.photo),
                    label: Text(context.tr('gallery')),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: _gettingLocation ? null : _getLocation,
              icon: _gettingLocation
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Icon(_lat == null ? Icons.my_location : Icons.check_circle),
              label: Text(_lat == null
                  ? context.tr('getLocation')
                  : '${_lat!.toStringAsFixed(4)}, ${_lng!.toStringAsFixed(4)}'),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _submitting ? null : _submit,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: _submitting
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(context.tr('submit')),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
