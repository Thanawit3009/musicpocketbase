import 'package:flutter/material.dart';
import 'pb.dart';
import 'models.dart';
import 'track_edit_page.dart';
import 'track_create_page.dart';
import 'util.dart';

class TracksListPage extends StatefulWidget {
  const TracksListPage({super.key});

  @override
  State<TracksListPage> createState() => _TracksListPageState();
}

class _TracksListPageState extends State<TracksListPage> {
  Future<List<Track>> _fetch() async {
    try {
      final page = await pb.collection('tracks').getList(
            page: 1,
            perPage: 50,
            sort: '-created',
          );

      return page.items.map((r) {
        final data = {...r.data};
        data['id'] = r.id;
        data['collectionId'] = r.collectionId;
        return Track.fromRecord(data);
      }).toList();
    } catch (e) {
      debugPrint('⚠️ Fetch error: $e');
      rethrow;
    }
  }

  Future<void> _delete(String id) async {
    await pb.collection('tracks').delete(id);
    setState(() {}); // refresh หลังลบ
  }

  Future<void> _goCreate() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const TrackCreatePage()),
    );
    setState(() {}); // รีเฟรชเสมอหลังกลับจากหน้า Create
  }

  /// แสดงรูปปกเฉพาะเมื่อมี cover เท่านั้น
  /// ถ้าไม่มี/โหลดพลาด → แสดงไอคอนเพลงแทน และไม่ให้ error แดงโผล่
  Widget _leadingFor(Track t) {
    if (t.cover == null || t.cover!.isEmpty) {
      return const Icon(Icons.music_note);
    }

    final url = fileUrl(
      collectionId: t.collectionId,
      recordId: t.id,
      fileName: t.cover!,
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: Image.network(
        // cache-buster กันรูปค้าง cache เวลาเพิ่งอัปเดต
        '$url?v=${DateTime.now().millisecondsSinceEpoch}',
        width: 56,
        height: 56,
        fit: BoxFit.cover,
        // ถ้าโหลดรูปพลาดให้แสดงไอคอนแทน (ไม่แสดง error bar สีแดง)
        errorBuilder: (_, __, ___) => const Icon(Icons.music_note),
        // ระหว่างโหลดให้วางกล่องเปล่าไว้กันกระตุก
        loadingBuilder: (_, child, progress) =>
            progress == null ? child : const SizedBox(width: 56, height: 56),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tracks'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => setState(() {}),
          ),
        ],
      ),
      body: FutureBuilder<List<Track>>(
        future: _fetch(),
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return Center(child: Text('Load failed: ${snap.error}'));
          }
          final items = snap.data ?? [];
          if (items.isEmpty) {
            return const Center(child: Text('No tracks yet.'));
          }
          return ListView.separated(
            itemCount: items.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, i) {
              final t = items[i];
              final durationMin = (t.durationSec / 60).toStringAsFixed(1);

              return ListTile(
                leading: _leadingFor(t),
                title: Text(t.title),
                subtitle:
                    Text('${t.artist} • ${t.genre ?? '-'} • ${durationMin}m'),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                  onPressed: () => _delete(t.id),
                  tooltip: 'Delete',
                ),
                onTap: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => TrackEditPage(trackId: t.id),
                    ),
                  );
                  setState(() {}); // refresh เมื่อกลับจากหน้าแก้ไข
                },
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _goCreate,
        tooltip: 'Add Track',
        child: const Icon(Icons.add),
      ),
    );
  }
}
