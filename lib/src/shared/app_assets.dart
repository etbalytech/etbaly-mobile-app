class AppAssets {
  AppAssets._();

  static const String _basePath = 'assets';
  static const String _iconsPath = '$_basePath/icons';
  static const String _imagesPath = '$_basePath/images';

  // SVGs
  static const String googleIcon = '$_iconsPath/google.svg';
  static const String facebookIcon = '$_iconsPath/facebook.svg';
  static const String appleIcon = '$_iconsPath/apple.svg';

  // Images
  static const String logo = '$_imagesPath/logo.png';
  static const String logo3d = '$_imagesPath/logo_3d.png';
  static const String aboutCeo = '$_imagesPath/about/team/ceo.webp';
  static const String studioShoot = '$_imagesPath/studio/campaign-shoot.webp';
  static const String studioDesign = '$_imagesPath/studio/design-desk.webp';
  static String studioDesk({required bool isDark}) =>
      '$_imagesPath/studio/${isDark ? 'desk' : 'desk-light'}.webp';
  static String studioBrand({required bool isDark}) =>
      '$_imagesPath/studio/${isDark ? 'brand-dark' : 'brand'}.webp';
  static const String whatsapp = '$_iconsPath/whatsapp.png';

  static String careersIntro({required bool isArabic, required bool isDark}) =>
      '$_imagesPath/careers/${isArabic ? 'ar' : 'en'}_${isDark ? 'dark' : 'light'}.webp';
  static String teamMember(String fileName) =>
      '$_imagesPath/about/team/$fileName.webp';
}
