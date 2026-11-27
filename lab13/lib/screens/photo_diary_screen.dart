
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:path_provider/path_provider.dart';
import '../models/diary_entry.dart';
import '../services/diary_storage_service.dart';

class PhotoDiaryScreen extends StatefulWidget {
  const PhotoDiaryScreen({super.key});

  @override
  State<PhotoDiaryScreen> createState() => _PhotoDiaryScreenState();
}

class _PhotoDiaryScreenState extends State<PhotoDiaryScreen> {
  final ImagePicker _picker = ImagePicker();
  final DiaryStorageService _storage = DiaryStorageService();
  final TextEditingController _captionController = TextEditingController();

  String? _photoPath;
  Position? _position;

  bool _isLoading = false;
  bool _isSaving = false;

  List<DiaryEntry> _entries = [];

  @override
  void initState() {
    super.initState();
    _loadEntries();
  }

  @override
  void dispose() {
    _captionController.dispose();
    super.dispose();
  }

  Future<void> _loadEntries() async {
    final entries = await _storage.getEntries();

    if (!mounted) return;

    setState(() {
      _entries = entries;
    });
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      if (source == ImageSource.camera) {
        final permission = await Permission.camera.request();

        if (!permission.isGranted) {
          _showMessage('Camera permission is required.');
          return;
        }
      }

      final XFile? image = await _picker.pickImage(
        source: source,
        imageQuality: 80,
        maxWidth: 1080,
      );

      if (image == null) return;

      final directory = await getApplicationDocumentsDirectory();

      final extension = image.path.split('.').last;

      final savedImage = await File(image.path).copy(
        '${directory.path}/photo_${DateTime.now().millisecondsSinceEpoch}.$extension',
      );

      if (!mounted) return;

      setState(() {
        _photoPath = savedImage.path;
        _position = null;
      });
    } catch (e) {
      _showMessage('Could not select image: $e');
    }
  }

  Future<void> _getLocation() async {
    setState(() {
      _isLoading = true;
    });

    try {
      bool serviceEnabled =
      await Geolocator.isLocationServiceEnabled();

      if (!serviceEnabled) {
        if (!mounted) return;

        setState(() {
          _isLoading = false;
        });

        await showDialog(
          context: context,
          builder: (context) {
            return AlertDialog(
              title: const Text('Location is disabled'),
              content: const Text(
                'Please enable location services to get GPS coordinates.',
              ),
              actions: [
                TextButton(
                  onPressed: () async {
                    Navigator.pop(context);
                    await Geolocator.openLocationSettings();
                  },
                  child: const Text('Open settings'),
                ),
              ],
            );
          },
        );

        return;
      }

      LocationPermission permission =
      await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.deniedForever) {
        if (!mounted) return;

        await Geolocator.openAppSettings();
        _showMessage('Enable location permission in app settings.');
        return;
      }

      if (permission == LocationPermission.denied) {
        _showMessage('Location permission denied.');
        return;
      }

      final Position position =
      await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      if (!mounted) return;

      setState(() {
        _position = position;
      });
    } catch (e) {
      _showMessage('Could not get location: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _saveEntry() async {
    if (_photoPath == null) {
      _showMessage('Please select or take a photo first.');
      return;
    }

    if (_position == null) {
      _showMessage('Please get your GPS location first.');
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      final entry = DiaryEntry(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        caption: _captionController.text.trim(),
        photoPath: _photoPath!,
        timestamp: DateTime.now(),
        latitude: _position!.latitude,
        longitude: _position!.longitude,
        accuracy: _position!.accuracy,
      );

      await _storage.saveEntry(entry);

      if (!mounted) return;

      setState(() {
        _entries.insert(0, entry);
        _photoPath = null;
        _position = null;
        _captionController.clear();
      });

      _showMessage('Photo diary entry saved!');
    } catch (e) {
      _showMessage('Could not save entry: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  Future<void> _deleteEntry(DiaryEntry entry) async {
    await _storage.deleteEntry(entry.id);

    if (!mounted) return;

    setState(() {
      _entries.removeWhere((item) => item.id == entry.id);
    });

    _showMessage('Entry deleted.');
  }

  @override
  Widget build(BuildContext context) {
    const rose = Color(0xFFB76E79);

    return Scaffold(
      backgroundColor: const Color(0xFFFFF9F8),
      appBar: AppBar(
        title: const Text('Photo Diary'),
        backgroundColor: rose,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              height: 220,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: rose.withValues(alpha: 0.3),
                ),
              ),
              child: _photoPath == null
                  ? const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.add_a_photo_outlined,
                    size: 55,
                    color: rose,
                  ),
                  SizedBox(height: 10),
                  Text('Your photo preview will appear here'),
                ],
              )
                  : ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.file(
                  File(_photoPath!),
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _pickImage(ImageSource.camera),
                    icon: const Icon(Icons.camera_alt),
                    label: const Text('Camera'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: rose,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _pickImage(ImageSource.gallery),
                    icon: const Icon(Icons.photo_library),
                    label: const Text('Gallery'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: rose,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _captionController,
              decoration: InputDecoration(
                labelText: 'Photo caption',
                hintText: 'Write about this moment...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _isLoading ? null : _getLocation,
              icon: const Icon(Icons.location_on),
              label: Text(
                _isLoading ? 'Getting location...' : 'Get GPS Location',
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: rose,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.all(14),
              ),
            ),
            if (_isLoading)
              const Padding(
                padding: EdgeInsets.all(12),
                child: Center(child: CircularProgressIndicator()),
              ),
            if (_position != null)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Location captured successfully!',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text('Latitude: ${_position!.latitude}'),
                      Text('Longitude: ${_position!.longitude}'),
                      Text('Accuracy: ${_position!.accuracy} meters'),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: _isSaving ? null : _saveEntry,
              icon: const Icon(Icons.save),
              label: Text(_isSaving ? 'Saving...' : 'Save Diary Entry'),
              style: ElevatedButton.styleFrom(
                backgroundColor: rose,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.all(15),
              ),
            ),
            const SizedBox(height: 28),
            const Text(
              'My Memories',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            if (_entries.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: Text('No diary entries yet.'),
                ),
              ),
            ..._entries.map((entry) {
              return Card(
                margin: const EdgeInsets.only(bottom: 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (File(entry.photoPath).existsSync())
                      ClipRRect(
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(12),
                        ),
                        child: Image.file(
                          File(entry.photoPath),
                          height: 180,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      ),
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            entry.caption.isEmpty
                                ? 'My memory'
                                : entry.caption,
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Latitude: ${entry.latitude.toStringAsFixed(6)}',
                          ),
                          Text(
                            'Longitude: ${entry.longitude.toStringAsFixed(6)}',
                          ),
                          Text(
                            'Accuracy: ${entry.accuracy.toStringAsFixed(1)} m',
                          ),
                          Text(
                            'Date: ${entry.timestamp.toLocal()}',
                          ),
                          Align(
                            alignment: Alignment.centerRight,
                            child: IconButton(
                              onPressed: () => _deleteEntry(entry),
                              icon: const Icon(
                                Icons.delete_outline,
                                color: Colors.red,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
