
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:camera/camera.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:opencv_dart/opencv_dart.dart' as cv;
import 'camera_state.dart';

class CameraCubit extends Cubit<CameraState> {
  CameraCubit() : super(const CameraState.initial());

  CameraController? _controller;

  Future<void> initCamera() async {
    emit(const CameraState.loading());
    try {
      final status = await Permission.camera.request();
      if (!status.isGranted) {
        emit(const CameraState.error('Kamerazugriff verweigert'));
        return;
      }

      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        emit(const CameraState.error('Keine Kamera gefunden'));
        return;
      }

      final controller = CameraController(cameras.first, ResolutionPreset.high);
      await controller.initialize();

      _controller = controller;
      emit(CameraState.ready(controller: controller));
    } catch (e) {
      emit(CameraState.error(e.toString()));
    }
  }


  Future<String> _processImageWithOpenCV(String originalPath) async {
    try {
      final src = cv.imread(originalPath);
      if (src.isEmpty) {
        throw Exception('Bild konnte nicht geladen werden');
      }

      const int rows = 3;
      const int cols = 3;

// Die flache Liste der Daten
      final List<double> kernelData = [
        0.0, -1.0, 0.0,
        -1.0, 5.0, -1.0,
        0.0, -1.0, 0.0,
      ];

// 2. cv.Mat.fromList korrekt aufrufen
// (Basierend auf typischer opencv_dart Struktur)
      final cv.Mat kernel = cv.Mat.fromList(
          rows,
          cols,
          cv.MatType.CV_32FC1, // 1. Argument: Muss ein int sein (der Typ).
          kernelData,        // 2. Argument: Die Daten (List<double>).
      );

      // Wende den Filter an (Konvolution)
      final sharpened = cv.Mat.empty(); // Erstelle eine leere Mat für das Ergebnis
      cv.filter2D(src, -1, kernel);

      final gray = cv.cvtColor(src, cv.COLOR_BGR2GRAY);

      final tempDir = await getTemporaryDirectory();
      final newPath = '${tempDir.path}/processed_${DateTime.now().millisecondsSinceEpoch}.jpg';

      cv.imwrite(newPath, gray);

      return newPath;

    } catch (e) {
      print('OpenCV Verarbeitung fehlgeschlagen: $e');
      return originalPath;
    }
  }


  Future<void> takePicture() async {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) return;

    emit(const CameraState.capturing());
    try {
      final file = await controller.takePicture();

      final processedPath = await _processImageWithOpenCV(file.path);

      emit(CameraState.pictureTaken(processedPath));
    } catch (e) {
      emit(CameraState.error(e.toString()));
    }
  }

  @override
  Future<void> close() {
    _controller?.dispose();
    return super.close();
  }
}