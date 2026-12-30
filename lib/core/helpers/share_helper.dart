import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

/// Cross-platform share helper that always supplies `sharePositionOrigin`
/// to prevent `UIPopoverPresentationController` crashes on iPad.
class ShareHelper {
  ShareHelper._();

  static Rect _originFromContext(BuildContext context) {
    final renderObject = context.findRenderObject();
    if (renderObject is RenderBox && renderObject.hasSize && !renderObject.size.isEmpty) {
      final offset = renderObject.localToGlobal(Offset.zero);
      return offset & renderObject.size;
    }

    final size = MediaQuery.maybeSizeOf(context);
    if (size != null && !size.isEmpty) {
      return Rect.fromCenter(
        center: Offset(size.width / 2, size.height / 2),
        width: 1,
        height: 1,
      );
    }

    return const Rect.fromLTWH(0, 0, 1, 1);
  }

  static Future<ShareResult> shareText(BuildContext context, String text) {
    return Share.share(
      text,
      sharePositionOrigin: _originFromContext(context),
    );
  }

  static Future<ShareResult> shareUri(BuildContext context, Uri uri) {
    return Share.shareUri(
      uri,
      sharePositionOrigin: _originFromContext(context),
    );
  }

  static Future<ShareResult> shareImageFile(
    BuildContext context,
    String filePath, {
    String? text,
  }) {
    return Share.shareXFiles(
      [XFile(filePath)],
      text: text,
      sharePositionOrigin: _originFromContext(context),
    );
  }

  static Future<ShareResult> shareMultipleImageFiles(
    BuildContext context,
    List<String> filePaths, {
    String? text,
  }) {
    return Share.shareXFiles(
      filePaths.map(XFile.new).toList(growable: false),
      text: text,
      sharePositionOrigin: _originFromContext(context),
    );
  }

  static Future<ShareResult> shareFile(
    BuildContext context,
    String filePath, {
    String? mimeType,
    String? text,
  }) {
    return Share.shareXFiles(
      [XFile(filePath, mimeType: mimeType)],
      text: text,
      sharePositionOrigin: _originFromContext(context),
    );
  }
}
