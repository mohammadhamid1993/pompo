import 'dart:typed_data';

import 'package:bombo_core/bombo_core.dart';
import 'package:bombo_design/bombo_design.dart';
import 'package:bombo_l10n/bombo_l10n.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import 'basics.dart';

/// A picture of the shop, or a bubble while there is none.
class MediaPicture extends ConsumerWidget {
  const MediaPicture(this.id, {super.key, required this.size, this.icon});
  final String? id;
  final double size;
  final String? icon;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final api = ref.watch(apiProvider);
    final placeholder = Container(
      width: size,
      height: size,
      color: BomboColors.sky,
      alignment: Alignment.center,
      child: BomboIcon(
        icon ?? 'shop',
        size: size * .45,
        color: BomboColors.deep,
      ),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: id == null
          ? placeholder
          : Image.network(
              api.mediaUrl(id!),
              headers: api.mediaHeaders,
              width: size,
              height: size,
              fit: BoxFit.cover,
              cacheWidth: (size * MediaQuery.devicePixelRatioOf(context))
                  .round(),
              excludeFromSemantics: true,
              errorBuilder: (_, _, _) => placeholder,
            ),
    );
  }
}

/// A picture from the device, shrunk before it is sent. Null when none was
/// chosen, or when the device refused and the person has been told.
Future<Uint8List?> pickPicture(BuildContext context) async {
  try {
    final file = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 1600,
      maxHeight: 1600,
      imageQuality: 75,
    );
    return await file?.readAsBytes();
  } on Exception {
    if (context.mounted) say(context, AppTexts.of(context).errorPhoto);
    return null;
  }
}
