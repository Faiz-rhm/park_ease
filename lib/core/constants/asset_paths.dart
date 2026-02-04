/// Asset paths used throughout the application
class AssetPaths {
  AssetPaths._();

  // Base paths
  static const String _imagesBase = 'assets/images/';
  static const String _animationsBase = 'assets/animations/';

  // Images
  static const String dubaiFrameHero = '${_imagesBase}dubai_frame_hero.png';
  static const String dubaiFrameGallery1 = '${_imagesBase}gallery_1.png';
  static const String dubaiFrameGallery2 = '${_imagesBase}gallery_2.png';
  static const String dubaiFrameGallery3 = '${_imagesBase}gallery_3.png';
  static const String ticketBackground = '${_imagesBase}ticket_bg.png';
  static const String logo = '${_imagesBase}logo.png';

  // Animations (Lottie)
  static const String loadingAnimation = '${_animationsBase}loading.json';
  static const String successAnimation = '${_animationsBase}success.json';
  static const String errorAnimation = '${_animationsBase}error.json';
  static const String confettiAnimation = '${_animationsBase}confetti.json';
  static const String emptyStateAnimation = '${_animationsBase}empty.json';
}
