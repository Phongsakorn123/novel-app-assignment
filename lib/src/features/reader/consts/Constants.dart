abstract final class ReaderConstants {
  static const routePath = '/reader/:id';
  static const defaultFontSize = 18.0;
  static const minimumFontSize = 14;
  static const maximumFontSize = 28;
  static const fontSizeStep = 1.0;
  static const chapterGroupParagraphCount = 50;
  static const chapterAdvanceOverscrollThreshold = 12.0;
  static const fontSizeStorageKey = 'reader.fontSize';
  static const nightModeStorageKey = 'reader.night';

  static String location(int id) => '/reader/$id';
}
