import 'package:creart/creart_store.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Artwork image URLs', () {
    test('supports legacy single-image documents', () {
      final artwork = Artwork.fromFirestore('legacy', {
        'imageUrl': 'https://example.com/legacy.jpg',
      });

      expect(artwork.imageUrls, ['https://example.com/legacy.jpg']);
      expect(artwork.imageUrl, 'https://example.com/legacy.jpg');
    });

    test('preserves multiple image URLs and the first image as cover', () {
      const imageUrls = [
        'https://example.com/first.jpg',
        'https://example.com/second.jpg',
      ];
      final artwork = Artwork.fromFirestore('multi', {
        'imageUrl': imageUrls.first,
        'imageUrls': imageUrls,
      });

      expect(artwork.imageUrls, imageUrls);
      expect(artwork.imageUrl, imageUrls.first);

      final stored = artwork.toMap();
      expect(stored['imageUrls'], imageUrls);
      expect(stored['imageUrl'], imageUrls.first);
    });
  });
}
