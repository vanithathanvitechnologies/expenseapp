import 'logo_picker_stub.dart'
    if (dart.library.html) 'logo_picker_web.dart';

class LogoPicker {
  /// Opens the file picker on Web to select an image and returns a base64 Data URL (`data:image/png;base64,...`).
  static Future<String?> pickLogoAsDataUrl() => pickLogoAsDataUrlImpl();
}
