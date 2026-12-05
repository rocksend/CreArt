import 'package:creart/creart_store.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Artwork image URLs', () {
    test('keeps legacy single-image posts compatible', () {
      final artwork = Artwork.fromFirestore('legacy', {
        'imageUrl': 'https://example.com/artwork.jpg',
      });

      expect(artwork.imageUrl, 'https://example.com/artwork.jpg');
      expect(artwork.imageUrls, ['https://example.com/artwork.jpg']);
    });

    test('serializes multiple images and keeps the first as the cover', () {
      final artwork = Artwork.fromFirestore('multiple', {
        'imageUrl': 'https://example.com/first.jpg',
        'imageUrls': [
          'https://example.com/first.jpg',
          'https://example.com/second.jpg',
        ],
      });

      expect(artwork.imageUrls, [
        'https://example.com/first.jpg',
        'https://example.com/second.jpg',
      ]);
      expect(artwork.toMap()['imageUrl'], 'https://example.com/first.jpg');
      expect(artwork.toMap()['imageUrls'], artwork.imageUrls);
    });
  });
}
