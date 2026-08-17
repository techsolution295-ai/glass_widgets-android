import '../models/models.dart';

class WidgetCatalog {
  static const items = <WidgetItem>[
    WidgetItem(
      id: 'clock_minimal',
      name: 'Minimal Glass Clock',
      category: WidgetCategory.clock,
      description:
          'A quiet analog clock on a thin glass disc. Updates from your device clock automatically.',
      sizes: ['2 x 2', '4 x 4'],
      featured: true,
      popular: true,
      isNew: false,
      defaultStyle: GlassStyle.minimal,
    ),
    WidgetItem(
      id: 'clock_large',
      name: 'Large Glass Clock',
      category: WidgetCategory.clock,
      description:
          'A spacious analog face with generous padding — made for a calm, uncluttered home screen.',
      sizes: ['4 x 4'],
      featured: true,
      popular: false,
      isNew: false,
    ),
    WidgetItem(
      id: 'clock_digital',
      name: 'Digital Glass Clock',
      category: WidgetCategory.clock,
      description:
          'Crisp digital time on frosted glass. Follows your 12/24-hour system setting.',
      sizes: ['2 x 1', '4 x 2'],
      featured: false,
      popular: true,
      isNew: false,
      defaultStyle: GlassStyle.clear,
    ),
    WidgetItem(
      id: 'clock_date',
      name: 'Glass Clock + Date',
      category: WidgetCategory.clock,
      description: 'Digital time with the full date underneath, all drawn from local time.',
      sizes: ['4 x 2'],
      featured: true,
      popular: true,
      isNew: false,
    ),
    WidgetItem(
      id: 'clock_day',
      name: 'Glass Clock + Day',
      category: WidgetCategory.clock,
      description: 'Time plus weekday — a glanceable companion for the top of the screen.',
      sizes: ['2 x 2', '4 x 2'],
      featured: false,
      popular: false,
      isNew: true,
    ),
    WidgetItem(
      id: 'clock_premium',
      name: 'Premium Blur Clock',
      category: WidgetCategory.clock,
      description:
          'Layered glass, soft glow, and large numerals. A flagship clock for dark wallpapers.',
      sizes: ['4 x 2', '4 x 4'],
      featured: true,
      popular: true,
      isNew: true,
      defaultStyle: GlassStyle.gradient,
    ),
    WidgetItem(
      id: 'battery_percent',
      name: 'Glass Battery Percentage',
      category: WidgetCategory.battery,
      description: 'A large percentage readout using Android battery status. No network needed.',
      sizes: ['2 x 1', '2 x 2'],
      featured: true,
      popular: true,
      isNew: false,
    ),
    WidgetItem(
      id: 'battery_circular',
      name: 'Circular Glass Battery',
      category: WidgetCategory.battery,
      description: 'A circular ring that fills as your battery does, with a glass core.',
      sizes: ['2 x 2'],
      featured: false,
      popular: true,
      isNew: false,
      defaultStyle: GlassStyle.dark,
    ),
    WidgetItem(
      id: 'battery_status',
      name: 'Battery + Charging Status',
      category: WidgetCategory.battery,
      description: 'Percentage, charging state, and a short status line from the system battery.',
      sizes: ['4 x 2'],
      featured: false,
      popular: false,
      isNew: true,
    ),
    WidgetItem(
      id: 'calendar_date',
      name: 'Glass Date Calendar',
      category: WidgetCategory.calendar,
      description: 'Today’s day, date, and month on a compact glass tile.',
      sizes: ['2 x 2'],
      featured: true,
      popular: true,
      isNew: false,
    ),
    WidgetItem(
      id: 'calendar_month',
      name: 'Monthly Glass Calendar',
      category: WidgetCategory.calendar,
      description: 'A full month grid with today highlighted. Uses the device calendar date.',
      sizes: ['4 x 4'],
      featured: true,
      popular: false,
      isNew: false,
      defaultStyle: GlassStyle.light,
    ),
    WidgetItem(
      id: 'calendar_events',
      name: 'Today + Upcoming Events',
      category: WidgetCategory.calendar,
      description:
          'Today plus the next events from calendars on this device. Calendar permission is optional and only used here.',
      sizes: ['4 x 2', '4 x 4'],
      featured: false,
      popular: true,
      isNew: true,
    ),
    WidgetItem(
      id: 'photo_glass',
      name: 'Glass Photo',
      category: WidgetCategory.photo,
      description: 'Frame a local photo in a glass bezel. Photos never leave the device.',
      sizes: ['2 x 2', '4 x 4'],
      featured: true,
      popular: true,
      isNew: false,
    ),
    WidgetItem(
      id: 'photo_rounded',
      name: 'Rounded Photo',
      category: WidgetCategory.photo,
      description: 'A softly rounded photo tile with optional glass border.',
      sizes: ['2 x 2', '4 x 2'],
      featured: false,
      popular: false,
      isNew: false,
      defaultStyle: GlassStyle.minimal,
    ),
    WidgetItem(
      id: 'photo_slideshow',
      name: 'Photo Slideshow',
      category: WidgetCategory.photo,
      description: 'Cycle a small local album on the home screen. Images stay on-device.',
      sizes: ['4 x 2', '4 x 4'],
      featured: false,
      popular: true,
      isNew: true,
    ),
    WidgetItem(
      id: 'quote_motivation',
      name: 'Motivation Quote',
      category: WidgetCategory.quotes,
      description: 'A rotating set of original motivational lines stored inside the app.',
      sizes: ['4 x 2'],
      featured: true,
      popular: true,
      isNew: false,
    ),
    WidgetItem(
      id: 'quote_positive',
      name: 'Positive Quote',
      category: WidgetCategory.quotes,
      description: 'Short, warm lines for a gentler home screen. Chosen locally by date.',
      sizes: ['4 x 2'],
      featured: false,
      popular: true,
      isNew: false,
      defaultStyle: GlassStyle.light,
    ),
    WidgetItem(
      id: 'quote_wisdom',
      name: 'Daily Wisdom',
      category: WidgetCategory.quotes,
      description: 'A daily public-domain wisdom line plus original notes. Changes with the date.',
      sizes: ['4 x 2', '4 x 4'],
      featured: false,
      popular: false,
      isNew: true,
      defaultStyle: GlassStyle.dark,
    ),
    WidgetItem(
      id: 'compass_glass',
      name: 'Glass Compass',
      category: WidgetCategory.compass,
      description: 'A glass compass rose using the device magnetometer and accelerometer.',
      sizes: ['2 x 2', '4 x 4'],
      featured: true,
      popular: false,
      isNew: false,
    ),
    WidgetItem(
      id: 'compass_minimal',
      name: 'Minimal Compass',
      category: WidgetCategory.compass,
      description: 'Heading and a thin needle. Live in the app; the home widget updates while the device is active.',
      sizes: ['2 x 2'],
      featured: false,
      popular: true,
      isNew: true,
      defaultStyle: GlassStyle.minimal,
    ),
    WidgetItem(
      id: 'music_glass',
      name: 'Glass Music Player',
      category: WidgetCategory.music,
      description:
          'Play, pause, previous, and next using Android media keys. Title appears when a session is available.',
      sizes: ['4 x 2'],
      featured: true,
      popular: true,
      isNew: false,
    ),
    WidgetItem(
      id: 'music_minimal',
      name: 'Minimal Music Controls',
      category: WidgetCategory.music,
      description: 'Compact transport controls on a slim glass bar.',
      sizes: ['4 x 1', '4 x 2'],
      featured: false,
      popular: false,
      isNew: false,
      defaultStyle: GlassStyle.clear,
    ),
    WidgetItem(
      id: 'shortcut_app',
      name: 'App Shortcut',
      category: WidgetCategory.shortcuts,
      description: 'Pick any launchable app and place a glass shortcut on the home screen.',
      sizes: ['1 x 1', '2 x 2'],
      featured: true,
      popular: true,
      isNew: false,
    ),
    WidgetItem(
      id: 'shortcut_favorite',
      name: 'Favorite App',
      category: WidgetCategory.shortcuts,
      description: 'A highlighted glass tile for the app you open most.',
      sizes: ['2 x 2'],
      featured: false,
      popular: true,
      isNew: false,
      defaultStyle: GlassStyle.gradient,
    ),
    WidgetItem(
      id: 'shortcut_quick',
      name: 'Quick Launch',
      category: WidgetCategory.shortcuts,
      description: 'A wide glass chip with the app name — fast to find, easy to tap.',
      sizes: ['4 x 1', '2 x 1'],
      featured: false,
      popular: false,
      isNew: true,
      defaultStyle: GlassStyle.light,
    ),
  ];

  static WidgetItem byId(String id) => items.firstWhere((e) => e.id == id);

  static List<WidgetItem> byCategory(WidgetCategory category) =>
      items.where((e) => e.category == category).toList();

  static List<WidgetItem> get featured => items.where((e) => e.featured).toList();

  static List<WidgetItem> get popular => items.where((e) => e.popular).toList();

  static List<WidgetItem> get newest => items.where((e) => e.isNew).toList();

  static List<WidgetItem> search(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return items;
    return items.where((item) {
      return item.name.toLowerCase().contains(q) ||
          item.category.label.toLowerCase().contains(q) ||
          item.description.toLowerCase().contains(q) ||
          item.id.toLowerCase().contains(q);
    }).toList();
  }
}
