import 'package:flutter_test/flutter_test.dart';
import 'package:ruang_kita/models.dart';

void main() {
  group('isRealWelcomeMessage', () {
    test('kosong atau null bukan pesan sungguhan', () {
      expect(isRealWelcomeMessage(null), false);
      expect(isRealWelcomeMessage(''), false);
      expect(isRealWelcomeMessage('   \n '), false);
    });

    test('teks bawaan dari schema.sql bukan pesan sungguhan', () {
      expect(
        isRealWelcomeMessage('Isi pesan pembukamu di sini (ubah di tabel settings, key welcome_message).'),
        false,
      );
    });

    test('pesan yang sudah ditulis dianggap sungguhan', () {
      expect(isRealWelcomeMessage('Selamat ulang tahun, sayang.'), true);
    });
  });
}
