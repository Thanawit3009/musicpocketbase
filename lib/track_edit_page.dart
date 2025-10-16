import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:http/http.dart' as http;
import 'pb.dart';
import 'util.dart';

class TrackEditPage extends StatefulWidget {
  final String trackId;
  const TrackEditPage({super.key, required this.trackId});

  @override
  State<TrackEditPage> createState() => _TrackEditPageState();
}

class _TrackEditPageState extends State<TrackEditPage> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _artist = TextEditingController();
  final _album = TextEditingController();
  final _genre = TextEditingController();
  final _duration = TextEditingController();
  final _released =
      TextEditingController(); // ISO string เช่น 2024-12-31 00:00:00Z

  Uint8List? _coverBytes;
  String? _pickedName;

  String? _coverFileName; // จาก record
  late String _recordId;
  late String _collectionId;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final rec = await pb.collection('tracks').getOne(widget.trackId);
    _recordId = rec.id;
    _collectionId = rec.collectionId;

    _title.text = rec.data['title'] ?? '';
    _artist.text = rec.data['artist'] ?? '';
    _album.text = rec.data['album'] ?? '';
    _genre.text = rec.data['genre'] ?? '';
    _duration.text = (rec.data['durationSec']?.toString() ?? '0');
    _released.text = rec.data['released'] ?? '';
    _coverFileName = rec.data['cover'] as String?;
    setState(() {});
  }

  Future<void> _pickCover() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      withData: true,
    );
    if (result != null && result.files.isNotEmpty) {
      final f = result.files.single;
      setState(() {
        _coverBytes = f.bytes;
        _pickedName = f.name;
      });
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final files = <http.MultipartFile>[];
    if (_coverBytes != null) {
      files.add(
        http.MultipartFile.fromBytes(
          'cover',
          _coverBytes!,
          filename: _pickedName ?? 'cover.png',
        ),
      );
    }

    await pb.collection('tracks').update(
          widget.trackId,
          body: {
            'title': _title.text.trim(),
            'artist': _artist.text.trim(),
            'album': _album.text.trim().isEmpty ? null : _album.text.trim(),
            'genre': _genre.text.trim().isEmpty ? null : _genre.text.trim(),
            'durationSec': int.tryParse(_duration.text) ?? 0,
            'released':
                _released.text.trim().isEmpty ? null : _released.text.trim(),
          },
          files: files, // ✅ ไม่เป็น null (อาจว่าง)
        );

    if (mounted) Navigator.pop(context);
  }

  Widget _coverPreview() {
    if (_coverBytes != null) {
      return Image.memory(_coverBytes!, height: 140, fit: BoxFit.cover);
    }
    if (_coverFileName != null) {
      final url = fileUrl(
        collectionId: _collectionId,
        recordId: _recordId,
        fileName: _coverFileName!,
      );
      return Image.network(url, height: 140, fit: BoxFit.cover);
    }
    return const Text('No cover');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Track')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _title,
                decoration: const InputDecoration(labelText: 'Title'),
                validator: (v) => (v == null || v.isEmpty) ? 'Required' : null,
              ),
              TextFormField(
                controller: _artist,
                decoration: const InputDecoration(labelText: 'Artist'),
                validator: (v) => (v == null || v.isEmpty) ? 'Required' : null,
              ),
              TextFormField(
                controller: _album,
                decoration: const InputDecoration(labelText: 'Album'),
              ),
              TextFormField(
                controller: _genre,
                decoration: const InputDecoration(labelText: 'Genre'),
              ),
              TextFormField(
                controller: _duration,
                decoration: const InputDecoration(labelText: 'Duration (sec)'),
                keyboardType: TextInputType.number,
              ),
              TextFormField(
                controller: _released,
                decoration:
                    const InputDecoration(labelText: 'Released (ISO-8601)'),
              ),
              const SizedBox(height: 12),
              _coverPreview(),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: _pickCover,
                icon: const Icon(Icons.image_outlined),
                label: const Text('Change Cover Image'),
              ),
              const SizedBox(height: 16),
              ElevatedButton(onPressed: _save, child: const Text('Save')),
            ],
          ),
        ),
      ),
    );
  }
}
