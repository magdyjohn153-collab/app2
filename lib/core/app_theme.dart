import 'package:flutter/material.dart';

class ThemePalette {
  final String id;
  final String name;
  final Color bg;
  final Color accent;
  final Color panel;
  final Color panelAlt;
  final String rarity;

  const ThemePalette({
    required this.id,
    required this.name,
    required this.bg,
    required this.accent,
    required this.panel,
    required this.panelAlt,
    required this.rarity,
  });

  Color get muted => const Color(0xFFAAAAB8);
  Color get textPrimary => const Color(0xFFF5F5FA);
  Color get border => accent.withOpacity(0.24);
  Color get softAccent => accent.withOpacity(0.14);
  Color get success => const Color(0xFF34D399);
  Color get warning => const Color(0xFFFBBF24);
  Color get danger => const Color(0xFFFB7185);
}

const List<ThemePalette> appThemes = [
  ThemePalette(id: 'theme_0', name: 'بينك دح', bg: Color(0xFF0B0B10), accent: Color(0xFFFF4FA3), panel: Color(0xFF171720), panelAlt: Color(0xFF281322), rarity: 'أساسي'),
  ThemePalette(id: 'theme_1', name: 'سما الليل', bg: Color(0xFF07121D), accent: Color(0xFF38BDF8), panel: Color(0xFF122638), panelAlt: Color(0xFF16344D), rarity: 'أساسي'),
  ThemePalette(id: 'theme_2', name: 'دهب عربي', bg: Color(0xFF10100B), accent: Color(0xFFFFC857), panel: Color(0xFF242015), panelAlt: Color(0xFF332B19), rarity: 'أساسي'),
  ThemePalette(id: 'theme_3', name: 'بنفسجي هادي', bg: Color(0xFF100D18), accent: Color(0xFFB794F4), panel: Color(0xFF211A30), panelAlt: Color(0xFF2E2245), rarity: 'أساسي'),
  ThemePalette(id: 'theme_4', name: 'زمردي فريش', bg: Color(0xFF071713), accent: Color(0xFF34D399), panel: Color(0xFF132820), panelAlt: Color(0xFF18382C), rarity: 'أساسي'),
  ThemePalette(id: 'theme_5', name: 'فراولة غامق', bg: Color(0xFF1A0D0D), accent: Color(0xFFFB7185), panel: Color(0xFF30191D), panelAlt: Color(0xFF422026), rarity: 'نادر'),
  ThemePalette(id: 'theme_6', name: 'نيون إنديجو', bg: Color(0xFF101018), accent: Color(0xFF818CF8), panel: Color(0xFF202238), panelAlt: Color(0xFF2A2D4F), rarity: 'نادر'),
  ThemePalette(id: 'theme_7', name: 'كهرمان دافي', bg: Color(0xFF15100A), accent: Color(0xFFF59E0B), panel: Color(0xFF2B2114), panelAlt: Color(0xFF3D2E18), rarity: 'نادر'),
  ThemePalette(id: 'theme_8', name: 'تيل بحري', bg: Color(0xFF0A1718), accent: Color(0xFF2DD4BF), panel: Color(0xFF163033), panelAlt: Color(0xFF1D4145), rarity: 'نادر'),
  ThemePalette(id: 'theme_9', name: 'ماجنتا سايبر', bg: Color(0xFF160D17), accent: Color(0xFFE879F9), panel: Color(0xFF2A1930), panelAlt: Color(0xFF3B2145), rarity: 'نادر'),
  ThemePalette(id: 'theme_10', name: 'مونو أنيق', bg: Color(0xFF111111), accent: Color(0xFFE5E7EB), panel: Color(0xFF242424), panelAlt: Color(0xFF333333), rarity: 'نادر'),
  ThemePalette(id: 'theme_11', name: 'برتقالي طاقة', bg: Color(0xFF170F0A), accent: Color(0xFFFB923C), panel: Color(0xFF302016), panelAlt: Color(0xFF422B1C), rarity: 'مميز'),
  ThemePalette(id: 'theme_12', name: 'أزرق ملكي', bg: Color(0xFF0A111A), accent: Color(0xFF60A5FA), panel: Color(0xFF172638), panelAlt: Color(0xFF1E334D), rarity: 'مميز'),
  ThemePalette(id: 'theme_13', name: 'وردي ناعم', bg: Color(0xFF130B10), accent: Color(0xFFF472B6), panel: Color(0xFF2B1825), panelAlt: Color(0xFF3D2034), rarity: 'مميز'),
  ThemePalette(id: 'theme_14', name: 'لايم تركيز', bg: Color(0xFF0C1710), accent: Color(0xFFA3E635), panel: Color(0xFF1D2B1B), panelAlt: Color(0xFF293E23), rarity: 'مميز'),
  ThemePalette(id: 'theme_15', name: 'أيس سماوي', bg: Color(0xFF0C1219), accent: Color(0xFF67E8F9), panel: Color(0xFF1B2932), panelAlt: Color(0xFF233745), rarity: 'مميز'),
  ThemePalette(id: 'theme_16', name: 'قهوة لاتيه', bg: Color(0xFF15100F), accent: Color(0xFFD6A77A), panel: Color(0xFF30221B), panelAlt: Color(0xFF422E24), rarity: 'مميز'),
  ThemePalette(id: 'theme_17', name: 'جلاكسي أزرق', bg: Color(0xFF0E101B), accent: Color(0xFF93C5FD), panel: Color(0xFF202A3B), panelAlt: Color(0xFF2A384F), rarity: 'مميز'),
  ThemePalette(id: 'theme_18', name: 'عسلي فخم', bg: Color(0xFF160F0B), accent: Color(0xFFFDE68A), panel: Color(0xFF302718), panelAlt: Color(0xFF42351F), rarity: 'مميز'),
  ThemePalette(id: 'theme_19', name: 'مينت نقي', bg: Color(0xFF0B1417), accent: Color(0xFF5EEAD4), panel: Color(0xFF192A2E), panelAlt: Color(0xFF213A40), rarity: 'أسطوري'),
  ThemePalette(id: 'theme_20', name: 'كورال دافي', bg: Color(0xFF170B0D), accent: Color(0xFFFCA5A5), panel: Color(0xFF2D181B), panelAlt: Color(0xFF402126), rarity: 'أسطوري'),
  ThemePalette(id: 'theme_21', name: 'لافندر دريم', bg: Color(0xFF0E0E14), accent: Color(0xFFC4B5FD), panel: Color(0xFF211D30), panelAlt: Color(0xFF2F2945), rarity: 'أسطوري'),
  ThemePalette(id: 'theme_22', name: 'نيون أخضر', bg: Color(0xFF10140B), accent: Color(0xFFBEF264), panel: Color(0xFF222B17), panelAlt: Color(0xFF2F3D1E), rarity: 'أسطوري'),
  ThemePalette(id: 'theme_23', name: 'أكوا فيوتشر', bg: Color(0xFF101018), accent: Color(0xFF67E8F9), panel: Color(0xFF202438), panelAlt: Color(0xFF2B314D), rarity: 'أسطوري'),
  ThemePalette(id: 'theme_24', name: 'أوركيد ليلي', bg: Color(0xFF1A0D19), accent: Color(0xFFF0ABFC), panel: Color(0xFF321B31), panelAlt: Color(0xFF472546), rarity: 'أسطوري'),
];

ThemePalette paletteFor(String themeId) {
  for (final t in appThemes) {
    if (t.id == themeId) return t;
  }
  return appThemes.first;
}

class AppPaletteScope extends InheritedWidget {
  final ThemePalette palette;

  const AppPaletteScope({
    super.key,
    required this.palette,
    required super.child,
  });

  static ThemePalette of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppPaletteScope>();
    return scope?.palette ?? appThemes.first;
  }

  @override
  bool updateShouldNotify(AppPaletteScope oldWidget) =>
      palette.id != oldWidget.palette.id;
}

extension ThemeContextExt on BuildContext {
  ThemePalette get palette => AppPaletteScope.of(this);
  Color get accent => palette.accent;
  Color get bg => palette.bg;
  Color get panel => palette.panel;
  Color get panelAlt => palette.panelAlt;
  Color get muted => palette.muted;
  Color get textPrimary => palette.textPrimary;
}

const List<String> avatarNames = [
  'كتكوت دح', 'الطالب الذكي', 'النابغة', 'ثعلب التركيز', 'باندا هادي',
  'قطة المذاكرة', 'ضفدع النجاح', 'أرنب سريع', 'نمر القوة', 'كوالا رايق',
  'شامبانزي شاطر', 'دب مجتهد', 'يونيكورن الحلم', 'تنين الأساطير', 'بيكسل برو',
  'روبوت الدح', 'شبح الليل', 'ساحر المعادلات', 'نينجا الوقت', 'سوبر هيرو',
  'فامباير الليل', 'جنية الإلهام', 'بطريق القطب', 'بومة الحكمة', 'ذئب القمة',
];

const List<String> avatarFallbackEmojis = [
  '🐥', '🧑🏻‍🎓', '👩🏻‍🎓', '🦊', '🐼',
  '🐱', '🐸', '🐰', '🐯', '🐨',
  '🐵', '🐻', '🦄', '🐲', '👾',
  '🤖', '👻', '🧙', '🥷', '🦸',
  '🧛', '🧚', '🐧', '🦉', '🐺',
];

const List<String> wearNames = [
  'تيشيرت دح', 'كاب التركيز', 'نظارة الدحيحة', 'شنطة الكتب', 'كوتشي الانطلاق',
  'جاكيت الشتاء', 'سماعة عازلة', 'تاج التفوق', 'كوفية دافية', 'جوانتي مريح',
  'فيونكة أنيقة', 'نظارة شمس', 'كاب رياضي', 'شراب مريح', 'بوت المغامرة',
  'شنطة لابتوب', 'ساعة ذكية', 'خاتم الحظ', 'عصا السحر', 'أجنحة الإنجاز',
  'درع الصبر', 'سيف العزيمة', 'باك باك سفر', 'دبدوب لطيف', 'زهرة الربيع',
  'نجمة ساطعة', 'لمعة الأبطال', 'عملة ذهبية', 'يد تحكم', 'سماعة برو',
];

const List<String> wearEmojis = [
  '👕', '🧢', '👓', '🎒', '👟',
  '🧥', '🎧', '👑', '🧣', '🧤',
  '🎀', '🕶️', '🪖', '🧦', '🥾',
  '👜', '⌚', '💍', '🪄', '🪽',
  '🛡️', '⚔️', '🧳', '🧸', '🌸',
  '⭐', '💫', '🪙', '🎮', '🎙️',
];

String rarityForIndex(int index) {
  if (index == 0) return 'أساسي';
  if (index < 8) return 'أساسي';
  if (index < 16) return 'نادر';
  if (index < 23) return 'مميز';
  return 'أسطوري';
}

Color rarityColor(String rarity) {
  switch (rarity) {
    case 'أسطوري':
      return const Color(0xFFF59E0B);
    case 'مميز':
      return const Color(0xFFA78BFA);
    case 'نادر':
      return const Color(0xFF38BDF8);
    default:
      return const Color(0xFF94A3B8);
  }
}

const List<Color> subjectColors = [
  Color(0xFFFF4FA3),
  Color(0xFF38BDF8),
  Color(0xFF34D399),
  Color(0xFFFBBF24),
  Color(0xFFA78BFA),
  Color(0xFFFB7185),
  Color(0xFF2DD4BF),
  Color(0xFFFB923C),
];
