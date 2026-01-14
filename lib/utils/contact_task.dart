import 'package:url_launcher/url_launcher.dart';

class ContactTaskUtil {
  /// kategori dari "[Kategori] Judul"
  static String categoryOf(String title) {
    final t = title.trimLeft();
    if (t.startsWith('[')) {
      final end = t.indexOf(']');
      if (end > 0) return t.substring(1, end).trim();
    }
    return 'Lainnya';
  }

  
  static String stripCategory(String title) {
    final t = title.trimLeft();
    if (t.startsWith('[')) {
      final end = t.indexOf(']');
      if (end > 0 && end + 1 < t.length) return t.substring(end + 1).trim();
    }
    return title.trim();
  }

  /// Template WhatsApp yang menarik
  static String buildWhatsAppMessage({
    required String taskTitleRaw,
    required String description,
  }) {
    final cat = categoryOf(taskTitleRaw);
    final title = stripCategory(taskTitleRaw);

    final desc = description.trim().isEmpty ? '(tanpa deskripsi)' : description.trim();

    return '''
Halo 

Saya ingin koordinasi terkait task berikut:
📌 $title
🏷️ Kategori: $cat
📝 Catatan: $desc

Boleh dibantu update progress / konfirmasi ya? 🙏
Terima kasih banyak 😊
''';
  }

  /// Email
  static Map<String, String> buildEmail({
    required String taskTitleRaw,
    required String description,
  }) {
    final cat = categoryOf(taskTitleRaw);
    final title = stripCategory(taskTitleRaw);

    final desc = description.trim().isEmpty ? '(tanpa deskripsi)' : description.trim();

    final subject = 'Koordinasi Task: $title';

    final body = '''
Halo

Saya ingin melakukan koordinasi terkait task berikut:
📌 $title
🏷️ Kategori: $cat
📝 Catatan: $desc

Mohon arahan/konfirmasi jika ada hal yang perlu diperbaiki.
Terima kasih atas waktunya 

Hormat saya,
(Rama)
''';

    return {'subject': subject, 'body': body};
  }


  static Future<void> contactTask({
    required String channel,
    required String taskTitleRaw,
    required String taskDescription,
    String waPhone = '6281234567890',
    String emailTo = 'dosen@example.com',
  }) async {
    final ch = channel.trim().toLowerCase();

    if (ch == 'wa' || ch == 'whatsapp') {
      final msg = buildWhatsAppMessage(
        taskTitleRaw: taskTitleRaw,
        description: taskDescription,
      );

      final uri = Uri.parse(
        'https://wa.me/$waPhone?text=${Uri.encodeComponent(msg)}',
      );

      await launchUrl(uri, mode: LaunchMode.externalApplication);
      return;
    }

    if (ch == 'email') {
      final data = buildEmail(
        taskTitleRaw: taskTitleRaw,
        description: taskDescription,
      );

      final uri = Uri(
        scheme: 'mailto',
        path: emailTo,
        queryParameters: {
          'subject': data['subject']!,
          'body': data['body']!,
        },
      );

      await launchUrl(uri);
      return;
    }

    throw Exception('Channel tidak dikenal. Pakai "wa" atau "email".');
  }
}
