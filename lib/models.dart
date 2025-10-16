// lib/models.dart

class Track {
  final String id;
  final String title;
  final String artist;
  final String? album;
  final String? genre;
  final int durationSec;
  final String? released;
  final String? cover;          // ชื่อไฟล์รูปปก (ไฟล์แรกถ้ามีหลายไฟล์)
  final String collectionId;

  const Track({
    required this.id,
    required this.title,
    required this.artist,
    this.album,
    this.genre,
    required this.durationSec,
    this.released,
    this.cover,
    required this.collectionId,
  });

  factory Track.fromRecord(Map<String, dynamic> data) {
    // ✅ cover จาก PB อาจเป็น List<dynamic> หรือ String
    String? coverName;
    final rawCover = data['cover'];
    if (rawCover is List && rawCover.isNotEmpty) {
      final first = rawCover.first;
      if (first is String) coverName = first;
    } else if (rawCover is String) {
      coverName = rawCover;
    }

    return Track(
      id: data['id'] as String,
      title: data['title'] as String,
      artist: data['artist'] as String,
      album: data['album'] as String?,
      genre: data['genre'] as String?,
      durationSec: (data['durationSec'] as num).toInt(),
      released: data['released'] as String?,
      cover: coverName,                          // ← ใช้ไฟล์แรก
      collectionId: data['collectionId'] as String,
    );
  }

  Map<String, dynamic> toJson() => {
    'title': title,
    'artist': artist,
    'album': album,
    'genre': genre,
    'durationSec': durationSec,
    'released': released,
  };
}
