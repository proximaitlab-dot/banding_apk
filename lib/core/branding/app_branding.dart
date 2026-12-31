/// ─────────────────────────────────────────────────────────────
///  APP BRANDING — white-label এর একমাত্র উৎস (single source of truth)
///  এই ফাইলের মান বদলালে অ্যাপের ভেতরের নাম/ট্যাগলাইন বদলায়।
///  সাধারণত হাতে না বদলে `tool/rebrand.py` স্ক্রিপ্ট দিয়ে বদলানো হয়
///  (branding/brand.json → নাম, logo, রং, package সব একসাথে)।
/// ─────────────────────────────────────────────────────────────
class AppBranding {
  /// অ্যাপের ব্র্যান্ড নাম (header, splash, drawer, settings-এ দেখায়)
  static const String name = 'Beacon Academic Care';

  /// splash-এর নিচের ট্যাগলাইন
  static const String tagline = 'উৎকর্ষতা • সততা • ধারাবাহিকতা';

  /// ডেভেলপার ক্রেডিট (সব ব্র্যান্ডে এক)
  static const String poweredBy = 'Proxima IT Lab';

  /// প্রযুক্তি সহযোগিতা — প্ল্যাটফর্ম প্রোভাইডার (সব ব্র্যান্ডে এক, rebrand বদলায় না)
  static const String techProvider = 'Coaching Sheba';
}
