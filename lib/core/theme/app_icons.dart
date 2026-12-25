class AppIcons {
  // Base Path
  static const String _base = 'assets/icons/android/';

  // Tab Icons
  static const String home = '${_base}home.svg';
  static const String songs = '${_base}songs.svg';
  static const String library = '${_base}library.svg';
  static const String search = '${_base}search.svg';
  static const String settings = '${_base}settings.svg';

  /// A tab icon's filled (selected) version: home.svg -> home_active.svg.
  static String active(String tabIcon) =>
      tabIcon.replaceFirst('.svg', '_active.svg');

  // Playback Controls
  static const String play = '${_base}play.svg';
  static const String pause = '${_base}pause.svg';
  static const String next = '${_base}next.svg';
  static const String miniNext = '${_base}mini_next.svg';
  static const String prev = '${_base}previous.svg';
  static const String shuffle = '${_base}shuffle.svg';
  static const String shuffleHome = '${_base}shuffle_home.svg';
  static const String repeat = '${_base}repeat_off.svg';
  static const String repeatAll = '${_base}repeat_all.svg';
  static const String repeatOne = '${_base}repeat_one.svg';
  static const String queue = '${_base}queue.svg';
  static const String lyrics = '${_base}lyrics.svg';

  // Common Actions
  static const String like = '${_base}heart.svg';
  static const String unlike = '${_base}heart.svg';
  static const String heart = '${_base}heart.svg';
  static const String more = '${_base}more.svg'; // more/menu
  static const String back = '${_base}back.svg';
  static const String close = '${_base}close.svg';

  // Looper Connect (Figma "iPhone 17 - 688"), in their own colors
  static const String connectPhone = '${_base}connect_phone.svg';
  static const String connectHeadphones = '${_base}connect_headphones.svg';
  static const String connectSelected = '${_base}connect_selected.svg';
  static const String connectUnselected = '${_base}connect_unselected.svg';
  static const String connectInUse = '${_base}connect_in_use.svg';
  static const String connectWaves = '${_base}connect_waves.svg';
  static const String connectPeople = '${_base}connect_people.svg';
  static const String connectMore = '${_base}connect_more.svg';
  static const String connectChat = '${_base}connect_chat.svg';
  static const String connectOfflineLocal = '${_base}connect_offline_local.svg';
  static const String connectSettings = '${_base}connect_settings.svg';
  static const String connectRefresh = '${_base}connect_refresh.svg';

  // Icon Sizes (Raw values, will be scaled using .s extension in UI)
  static const double sizeTiny = 14.0;
  static const double sizeSmall = 18.0;
  static const double sizeLarge = 28.0;
  // Specific UI component sizes
  static const double navbarIcon = 19.0;
  static const double miniPlayerIcon = 20.0;
  static const double expandedPlayerMainControl = 28.0;
  static const double expandedPlayerSecondaryControl = 16.0;
  static const double morebuttonsize = 24;
  static const double expandedPlayerPlayPauseIcon = 28.0;
  static const double sidebarIcon = 17.0;
  static const double headerIcon = 12.0;
}
