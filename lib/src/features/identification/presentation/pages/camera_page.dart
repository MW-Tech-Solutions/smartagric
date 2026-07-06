import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import '../bloc/identification_bloc.dart';
import 'result_page.dart';

class CameraPage extends StatefulWidget {
  const CameraPage({super.key});

  @override
  State<CameraPage> createState() => _CameraPageState();
}

class _CameraPageState extends State<CameraPage> {
  CameraController? _controller;
  List<CameraDescription>? _cameras;
  bool _isInitializing = true;

  @override
  void initState() {
    super.initState();
    _initCamera();
  }

  Future<void> _initCamera() async {
    _cameras = await availableCameras();
    if (_cameras!.isNotEmpty) {
      _controller = CameraController(_cameras![0], ResolutionPreset.high);
      await _controller!.initialize();
    }
    if (mounted) {
      setState(() {
        _isInitializing = false;
      });
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  Future<void> _takePicture() async {
    if (_controller == null || !_controller!.value.isInitialized) return;

    try {
      final XFile photo = await _controller!.takePicture();
      if (!mounted) return;

      final File imageFile = File(photo.path);
      context.read<IdentificationBloc>().add(IdentifyDiseaseEvent(imageFile));

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ResultPage(imageFile: imageFile),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error taking picture: $e')),
      );
    }
  }

  Future<void> _pickFromGallery() async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(source: ImageSource.gallery);
      
      if (image == null) return;
      if (!mounted) return;

      final File imageFile = File(image.path);
      context.read<IdentificationBloc>().add(IdentifyDiseaseEvent(imageFile));

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ResultPage(imageFile: imageFile),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error selecting image: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isInitializing) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_controller == null || !_controller!.value.isInitialized) {
      return const Scaffold(body: Center(child: Text('Camera not available')));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Capture Plant Image')),
      body: Stack(
        children: [
          Positioned.fill(child: CameraPreview(_controller!)),
          Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 40.0, left: 24.0, right: 24.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.black45,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white24, width: 1.5),
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.photo_library_rounded, size: 28, color: Colors.white),
                      onPressed: _pickFromGallery,
                      tooltip: 'Upload from Gallery',
                      padding: const EdgeInsets.all(12),
                    ),
                  ),
                  FloatingActionButton.large(
                    onPressed: _takePicture,
                    backgroundColor: Colors.white,
                    child: const Icon(Icons.camera, size: 40, color: Colors.green),
                  ),
                  const SizedBox(width: 56), // spacer to balance the gallery button
                ],
              ),
            ),
          ),
          const Positioned(
            top: 20,
            left: 20,
            right: 20,
            child: Text(
              'Align the leaf within the frame or upload from gallery',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white, backgroundColor: Colors.black45),
            ),
          ),
        ],
      ),
    );
  }
}
