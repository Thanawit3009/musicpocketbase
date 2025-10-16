import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:http/http.dart' as http;
import 'pb.dart';

class TrackCreatePage extends StatefulWidget {
  const TrackCreatePage({super.key});

  @override
  State<TrackCreatePage> createState() => _TrackCreatePageState();
}

class _TrackCreatePageState extends State<TrackCreatePage> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _artist = TextEditingController();
  final _album = TextEditingController();
  final _genre = TextEditingController();
  final _duration = TextEditingController(text: '180'); // default
  final _released = TextEditingController(); // ISO-8601 optional

  Uint8List? _coverBytes;
  String? _pickedName;

  Future<void> _pickCover() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      withData: true, // สำคัญสำหรับเว็บ: ให้ได้ bytes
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

    // สร้างลิสต์ไฟล์ที่ไม่เป็น null เสมอ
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

    try {
      await pb.collection('tracks').create(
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
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Create failed: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Track')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(children: [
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
            if (_coverBytes != null) ...[
              Text(_pickedName ?? ''),
              const SizedBox(height: 8),
              Image.memory(_coverBytes!, height: 140, fit: BoxFit.cover),
              const SizedBox(height: 12),
            ],
            OutlinedButton.icon(
              onPressed: _pickCover,
              icon: const Icon(Icons.image_outlined),
              label: const Text('Choose Cover Image'),
            ),
            const SizedBox(height: 16),
            ElevatedButton(onPressed: _save, child: const Text('Create')),
          ]),
        ),
      ),
    );
  }
}
