import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:camera/camera.dart';
import 'package:flutter_email_sender/flutter_email_sender.dart';
import 'cubit/camera_cubit.dart';
import 'cubit/camera_state.dart';

class CameraScreen extends StatelessWidget {
  const CameraScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => CameraCubit()..initCamera(),
      child: BlocBuilder<CameraCubit, CameraState>(
        builder: (context, state) {
          Widget body = Container(); // Default-Fallback

          if (state is Initial || state is Loading) {
            body = const Center(
              child: CircularProgressIndicator(color: Colors.white),
            );
          }

          if (state is Ready) {
            body = Stack(
              fit: StackFit.expand,
              children: [
                CameraPreview(state.controller),
                Positioned(
                  bottom: 30,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: FloatingActionButton(
                      onPressed: () => context.read<CameraCubit>().takePicture(),
                      backgroundColor: Colors.white,
                      child: const Icon(Icons.camera_alt, color: Colors.black),
                    ),
                  ),
                ),
              ],
            );
          }

          if (state is Capturing) {
            body = const Center(
              child: CircularProgressIndicator(color: Colors.white),
            );
          }

          if (state is PictureTaken) {

            void sendEmail(String filePath, BuildContext context) async {
              final Email email = Email(
                body: 'Anbei das mit OpenCV bearbeitete Dokument/Foto.',
                subject: 'OpenCV-Dokument',
                recipients: ['niewerth.ruben@gmail.com'], // DEINE ZIELADRESSE
                attachmentPaths: [filePath], // Der temporäre Pfad des bearbeiteten Bildes
                isHTML: false,
              );

              try {
                await FlutterEmailSender.send(email);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('E-Mail-Entwurf erstellt. Weiter in der Mail-App.')),
                );
              } catch (error) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Fehler beim Öffnen der E-Mail-App: $error')),
                );
              }
            }

            body = Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Expanded(
                  child: Image.file(File(state.path), fit: BoxFit.contain),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    ElevatedButton(
                      onPressed: () => context.read<CameraCubit>().initCamera(),
                      child: const Text('Erneut aufnehmen'),
                    ),
                    ElevatedButton(
                      onPressed: () {
                        sendEmail(state.path, context);
                      },
                      child: const Text('Foto per E-Mail senden'),
                    ),
                  ],
                ),
                const SizedBox(height: 30),
              ],
            );
          }

          if (state is Error) {
            body = Center(
              child: Text(
                'Fehler: ${state.message}',
                style: const TextStyle(color: Colors.red),
              ),
            );
          }

          return Scaffold(
            backgroundColor: Colors.black,
            appBar: AppBar(
              title: const Text('Kamera'),
              backgroundColor: Colors.black,
            ),
            body: body,
          );
        },
      ),
    );
  }
}
