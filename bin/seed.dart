// bin/seed_mixed.dart
import 'dart:io';
import 'dart:math';
import 'package:pocketbase/pocketbase.dart';
import 'package:http/http.dart' as http;
import 'package:faker/faker.dart';

Future<void> main() async {
  final pb = PocketBase('http://127.0.0.1:8090');
  final faker = Faker();
  final rnd = Random();

  final fixed = [
    {
      'title': 'Like That',
      'artist': 'BABYMONSTER',
      'album': 'BABYMONS7ER',
      'genre': 'K-pop',
      'durationSec': 179,
      'released': '2024-05-31',
      'coverPath': 'assets/covers/babymonster_like_that.png',
    },
    {
      'title': 'Butter',
      'artist': 'BTS',
      'album': 'Butter (Single)',
      'genre': 'Pop',
      'durationSec': 164,
      'released': '2021-05-21',
      'coverPath': 'assets/covers/bts_butter.png',
    },
    {
      'title': 'Because of You',
      'artist': 'B.U.S',
      'album': 'Dream Route',
      'genre': 'Indie Pop',
      'durationSec': 205,
      'released': '2023-11-15',
      'coverPath': 'assets/covers/bus_because_of_you.png',
    },
  ];

  // ใส่เพลงจริง (ถ้ามีไฟล์รูปจะอัปโหลด, ถ้าไม่มีจะสร้าง record เฉย ๆ)
  for (final t in fixed) {
    final files = <http.MultipartFile>[];

    final coverPath = t['coverPath'] as String; // ✅ cast
    final f = File(coverPath);

    if (await f.exists()) {
      files.add(http.MultipartFile.fromBytes(
        'cover',
        await f.readAsBytes(),
        filename: f.uri.pathSegments.last,
      ));
    }

    await pb.collection('tracks').create(
      body: {
        'title': t['title'],
        'artist': t['artist'],
        'album': t['album'],
        'genre': t['genre'],
        'durationSec': t['durationSec'],
        'released': t['released'],
      },
      files: files,
    );
  }

  // เพิ่ม faker อีก 5 แถว (อยากเพิ่ม/ลด เปลี่ยนตัวเลขได้)
  final genres = [
    'Pop',
    'Rock',
    'Hip-hop',
    'EDM',
    'Jazz',
    'R&B',
    'Indie',
    'K-pop'
  ];
  final albums = [
    'Neon Nights',
    'Skyline',
    'Golden Hour',
    'Echoes',
    'Voyager',
    'Midnight',
    'Aurora'
  ];

  for (int i = 0; i < 5; i++) {
    final title = faker.lorem.words(rnd.nextInt(2) + 2).join(' ').toUpperCase();
    final artist = '${faker.person.firstName()} ${faker.person.lastName()}';
    final album = albums[rnd.nextInt(albums.length)];
    final genre = genres[rnd.nextInt(genres.length)];
    final duration = rnd.nextInt(240) + 120;
    final released = DateTime(
            2015 + rnd.nextInt(10), rnd.nextInt(12) + 1, rnd.nextInt(28) + 1)
        .toUtc()
        .toIso8601String();

    await pb.collection('tracks').create(body: {
      'title': title,
      'artist': artist,
      'album': album,
      'genre': genre,
      'durationSec': duration,
      'released': released,
    });
  }

  print('🎉 Seed mixed completed!');
}
