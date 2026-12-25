import 'package:hadith_books/config/local/l10n.dart';
import 'package:hadith_books/core/core.dart';
import 'package:url_launcher/url_launcher.dart';

abstract class IMailSenderManager {
  Future<bool> sendEmail(String senderName, String message, {String? subject});
}

class MailSenderManager implements IMailSenderManager {
  @override
  Future<bool> sendEmail(String senderName, String message, {String? subject}) async {
    try {
      final isArabic = AppConstants.context.isArabicLang;
      final trimmedName = senderName.trim();
      final trimmedMessage = message.trim();
      final emailSubject = (subject != null && subject.trim().isNotEmpty)
          ? subject.trim()
          : AppStrings.of(AppConstants.context).emailTitle;

      final bodyBuffer = StringBuffer();
      if (trimmedName.isNotEmpty) {
        bodyBuffer.writeln(isArabic ? 'الاسم: $trimmedName' : 'Name: $trimmedName');
        bodyBuffer.writeln();
      }
      if (trimmedMessage.isNotEmpty) {
        bodyBuffer.writeln(trimmedMessage);
      } else {
        bodyBuffer.write(AppStrings.of(AppConstants.context).emailMessage);
      }

      final encodedQuery = <String, String>{
        'subject': emailSubject,
        'body': bodyBuffer.toString(),
      }.entries.map((e) => '${Uri.encodeComponent(e.key)}=${Uri.encodeComponent(e.value)}').join('&');

      final uri = Uri(
        scheme: 'mailto',
        path: AppConstants.developerEmail,
        query: encodedQuery,
      );

      final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
      return launched;
    } catch (error) {
      PrinterHelper.printError('Failed to send email: $error');
      return false;
    }
  }
}
