import 'dart:math';
import 'package:pocketbase/pocketbase.dart';
import 'package:faker/faker.dart';

Future<void> main() async {
  final pb = PocketBase('http://127.0.0.1:8090');

  // ถ้าเปิดสิทธิ์ public แล้วไม่ต้องล็อกอิน
  // ถ้าตั้ง auth ไว้ค่อยใช้ตรงนี้
  // await pb.admins.authWithPassword('admin@example.com', 'admin123');

  final faker = Faker();
  final rnd = Random();

  final genres = ['Pop', 'Rock', 'Hip-hop', 'EDM', 'Jazz', 'R&B', 'Indie'];
  final albums = ['Neon Nights', 'Skyline', 'Golden Hour', 'Echoes', 'Voyager'];

  for (int i = 0; i < 20; i++) {
    final title = faker.lorem.words(2).join(' ').toUpperCase();
    final artist = '${faker.person.firstName()} ${faker.person.lastName()}';
    final album = albums[rnd.nextInt(albums.length)];
    final genre = genres[rnd.nextInt(genres.length)];
    final duration = rnd.nextInt(240) + 120; // 120–360 วินาที
    final released = DateTime(2015 + rnd.nextInt(10), rnd.nextInt(12) + 1, rnd.nextInt(28) + 1)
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

  print('✅ Seed completed! 20 records added.');
}
