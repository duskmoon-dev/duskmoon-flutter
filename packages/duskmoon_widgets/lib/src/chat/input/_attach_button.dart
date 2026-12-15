import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:duskmoon_icons/duskmoon_icons.dart';

import '../models/dm_chat_attachment.dart';

/// Opens the platform file picker and forwards selected files as attachments.
class AttachButton extends StatelessWidget {
  const AttachButton({
    super.key,
    required this.onPicked,
    this.enabled = true,
  });

  final ValueChanged<List<DmChatAttachment>> onPicked;
  final bool enabled;

  Future<void> _pick() async {
    final result = await FilePicker.pickFiles();
    final attachments = <DmChatAttachment>[];
    for (final f in result) {
      final bytes = await f.readAsBytes();
      attachments.add(
        DmChatAttachment(
          id: '${f.name}:${DateTime.now().microsecondsSinceEpoch}',
          name: f.name,
          sizeBytes: f.lengthSync() ?? bytes.length,
          mimeType: _mimeFromExtension(f.extension),
          bytes: Uint8List.fromList(bytes),
          status: DmChatAttachmentStatus.idle,
        ),
      );
    }
    onPicked(attachments);
  }

  String? _mimeFromExtension(String? ext) {
    if (ext == null) return null;
    return switch (ext.toLowerCase()) {
      'png' => 'image/png',
      'jpg' || 'jpeg' => 'image/jpeg',
      'gif' => 'image/gif',
      'webp' => 'image/webp',
      'pdf' => 'application/pdf',
      'txt' => 'text/plain',
      _ => null,
    };
  }

  @override
  Widget build(BuildContext context) => IconButton(
        tooltip: 'Attach',
        onPressed: enabled ? _pick : null,
        icon: const DmIcon(DmIcons.attachment),
      );
}
