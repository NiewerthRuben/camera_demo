import 'package:camera/camera.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'camera_state.freezed.dart';

@freezed
class CameraState with _$CameraState {
  const factory CameraState.initial() = Initial;
  const factory CameraState.loading() = Loading;
  const factory CameraState.ready({
    required CameraController controller,
  }) = Ready;
  const factory CameraState.capturing() = Capturing;
  const factory CameraState.pictureTaken(String path) = PictureTaken;
  const factory CameraState.error(String message) = Error;
}