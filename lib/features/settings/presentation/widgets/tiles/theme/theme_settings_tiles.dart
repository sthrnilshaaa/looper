import 'package:flutter_svg/flutter_svg.dart';
import 'package:looper_player/core/utils/ui_utils.dart';
import 'package:looper_player/ui/android/player/expanded/quality_badge_spot.dart';
import 'dart:math' as math;

import 'package:looper_player/core/motion/looper_scroll_physics.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:looper_player/core/theme/app_fonts.dart';
import 'package:looper_player/core/theme/imported_fonts.dart';
import 'package:looper_player/features/settings/domain/app_defaults.dart';
import 'package:looper_player/core/theme/theme_provider.dart';
import 'package:looper_player/core/utils/ui_scale_steps.dart';
import 'package:looper_player/core/utils/artwork_colors.dart' show boostChroma;
import 'package:looper_player/features/playback/presentation/widgets/lyrics/advanced_lyric_line/advanced_lyric_line.dart'
    show
        activeLyricsColor,
        activeLyricsIsWhite,
        AdvancedLyricLine,
        inactiveLyricsOpacity;
import 'package:looper_player/features/library/domain/models/models.dart';
import 'package:looper_player/features/settings/presentation/providers/settings_notifier.dart';
import 'package:looper_player/features/settings/domain/settings_visibility.dart';
import 'package:looper_player/l10n/app_localizations.dart';
import '../../settings_widgets.dart';
import '../../settings_dialogs.dart';
import '../../settings_previews.dart';
import '../../avatar_picker_sheet.dart';
import '../../navbar_order_sheet.dart';
import '../../artwork_visualizer_sheet.dart';
import '../../progress_bar_style_sheet.dart';
import 'package:looper_player/features/settings/domain/progress_bar_style.dart';
import '../../quality_badge_sheet.dart';
import 'package:looper_player/features/settings/domain/artwork_visualizer_style.dart';
import 'package:looper_player/core/services/haptics/app_haptics.dart';
import 'package:looper_player/ui/android/player/expanded/player_style_picker.dart';
import 'package:looper_player/ui/android/player/expanded/styled_player_layout.dart'
    show ArtBlurStyle, PlayerLayoutStyle;
import 'package:looper_player/ui/android/player/lyrics/lyrics_screen_style.dart';
import 'package:looper_player/ui/android/player/lyrics/lyrics_style_picker.dart';
import 'package:looper_player/ui/android/shell/bar_styles.dart';
import 'package:looper_player/core/theme/app_tokens.dart';
export 'blur_intensity_sliders.dart';
export 'darkness_sliders.dart';
export 'package:looper_player/features/playback/presentation/widgets/lyrics/advanced_lyric_line/advanced_lyric_line.dart'
    show activeLyricsIsWhite, AdvancedLyricLine, inactiveLyricsOpacity;
part 'appearance_tiles.dart';
part 'lyrics_appearance_tiles.dart';
part 'player_appearance_tiles.dart';
part 'font_tiles.dart';

TextStyle _tileTitleStyle() =>
    AppFonts.settingsStyle(color: Colors.white, fontWeight: FontWeight.w500);

TextStyle _tileSubtitleStyle() =>
    AppFonts.settingsStyle(color: Colors.white54, fontSize: 12);
