class AppConstants {
  // Chunk size for description splitting
  static const int descriptionChunkSize = 1000;

  // Search debounce duration
  static const Duration searchDebounceDuration = Duration(milliseconds: 200);

  // Animation durations
  static const Duration fastAnimation = Duration(milliseconds: 160);
  static const Duration normalAnimation = Duration(milliseconds: 280);
  static const Duration slowAnimation = Duration(milliseconds: 420);

  // Image constraints
  static const double maxImageWidth = 1920;
  static const double maxImageHeight = 1080;
  static const double thumbnailSize = 200;

  // Export/Import
  static const List<String> supportedExportFormats = ['JSON', 'CSV', 'IFC'];
  static const List<String> supportedImportFormats = ['json', 'csv', 'zip', 'ifczip'];
}

