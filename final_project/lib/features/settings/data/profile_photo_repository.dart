import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

import 'photo_outcome.dart';
import 'photo_result.dart';

class ProfilePhotoRepository {
  ProfilePhotoRepository([ImagePicker? picker])
    : _picker = picker ?? ImagePicker();

  static const _maxPhotoWidth = 512.0;

  final ImagePicker _picker;

  Future<PhotoResult> takePhoto() async {
    final status = await Permission.camera.request();
    if (status.isPermanentlyDenied) {
      return const PhotoResult(PhotoOutcome.permanentlyDenied);
    }
    if (!status.isGranted && !status.isLimited) {
      return const PhotoResult(PhotoOutcome.denied);
    }
    final file = await _picker.pickImage(
      source: ImageSource.camera,
      maxWidth: _maxPhotoWidth,
    );
    if (file == null) return const PhotoResult(PhotoOutcome.cancelled);
    final dir = await getApplicationDocumentsDirectory();
    final path =
        '${dir.path}/profile_${DateTime.now().millisecondsSinceEpoch}.jpg';
    await file.saveTo(path);
    return PhotoResult(PhotoOutcome.saved, path);
  }

  Future<bool> openSettings() => openAppSettings();
}
