import 'package:material_ui/material_ui.dart';

import '../../../../core/presentation/widgets/one_time_tip_dialog.dart';
import '../../../../core/utils/l10n_extensions.dart';

/// Shows the one-time tip pointing at the Galleries page's all-images button.
///
/// The button sits in the floating action pill at the bottom of the page,
/// except on Android TV, where list actions move into the top toolbar.
Future<void> showGalleryImagesTip(
  BuildContext context, {
  required bool androidTv,
}) => showDialog<void>(
  context: context,
  builder: (context) {
    final l10n = context.l10n;
    return OneTimeTipDialog(
      title: l10n.onboarding_gallery_images_title,
      hints: [
        (
          icon: Icons.image,
          text: androidTv
              ? l10n.onboarding_gallery_images_button_tv
              : l10n.onboarding_gallery_images_button,
        ),
        (
          icon: Icons.view_carousel_outlined,
          text: l10n.onboarding_gallery_images_details,
        ),
      ],
      footnote: l10n.onboarding_gallery_images_tabs,
    );
  },
);
