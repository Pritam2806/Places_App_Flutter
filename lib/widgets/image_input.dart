import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class ImageInput extends StatefulWidget {                  // Stateful widget
  const ImageInput({super.key, required this.onPickImage});

  final void Function(File image) onPickImage;             // Important function
  // Sends selected image back to parent widget

  @override
  State<ImageInput> createState() {
    return _ImageInputState();
  }
}

class _ImageInputState extends State<ImageInput> {
  File? _selectedImage;                                    // Stores the picked image.

  void _takePicture() async {                              // Async function because (camera takes time)
    final imagePicker = ImagePicker();                     // Instance of Imagepicker
    final pickedImage = await imagePicker.pickImage(source: ImageSource.camera, maxWidth: 600);
    // Above opens the camera and captures the image. [ Source is Camera ]

    if (pickedImage == null) {
      return;
    }

    setState(() {
      _selectedImage = File(pickedImage.path);             // [Converts picked image → File] and [Updates UI]
    });

    widget.onPickImage(_selectedImage!);                   // Calls the parent callback (selected image is not null too)
  }

  @override
  Widget build(BuildContext context) {
    Widget content = TextButton.icon(
      icon: const Icon(Icons.camera),                      // Camera Icon
      label: const Text('Take Picture'),
      onPressed: _takePicture,                             // calls the takepicture function
    );

    if (_selectedImage != null) {
      content = GestureDetector(                           // Wraps image to make it clickable
        onTap: _takePicture,                               // Again take the picture
        child: Image.file(                                 // displays the selected image
          _selectedImage!,
          fit: BoxFit.cover,                               // Image fills the container
          width: double.infinity,                          // Take as much width and height as much possible
          height: double.infinity,
        ),
      );
    }

    return Container(                                      // Rectangular box for the image
      decoration: BoxDecoration(
        border: Border.all(
          width: 1,
          color: Theme.of(context).colorScheme.primary.withAlpha(51),
        ),
      ),
      height: 250,
      width: double.infinity,                              // Covers all available width
      alignment: Alignment.center,
      child: content,
    );
  }
}
