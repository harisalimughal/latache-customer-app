import 'package:flutter_test/flutter_test.dart';
import 'package:latache/Tasker/model/booking.dart';

void main() {
  group('a booking attachment', () {
    test('is a photo when read back as it was sent (name, size, type)', () {
      final BookingAttachment file = BookingAttachment.fromJson({
        'name': 'leak.jpg',
        'size': 120000,
        'type': 'image/jpeg',
        'publicId': 'latache/customer-attachments/a',
        'secureUrl': 'https://res.cloudinary.com/demo/image/upload/v1/a.jpg',
      });
      expect(file.isImage, isTrue);
      expect(file.fileName, 'leak.jpg');
      expect(file.bytes, 120000);
    });

    test('is a photo when only the address says so', () {
      final BookingAttachment file = BookingAttachment.fromJson({
        'publicId': 'a',
        'secureUrl': 'https://res.cloudinary.com/demo/image/upload/v1/a',
      });
      expect(file.isImage, isTrue);
    });

    test('a document is not a photo', () {
      final BookingAttachment file = BookingAttachment.fromJson({
        'name': 'quote.pdf',
        'type': 'application/pdf',
        'secureUrl': 'https://res.cloudinary.com/demo/raw/upload/v1/quote.pdf',
      });
      expect(file.isImage, isFalse);
    });

    test('keeps reading the upload\'s own field names', () {
      final BookingAttachment file = BookingAttachment.fromJson({
        'originalFileName': 'a.png',
        'bytes': 5,
        'mimeType': 'image/png',
        'resourceType': 'image',
        'secureUrl': 'https://x/a.png',
      });
      expect(file.isImage, isTrue);
      expect(file.fileName, 'a.png');
    });
  });
}
