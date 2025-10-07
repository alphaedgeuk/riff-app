import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'dart:typed_data';
import 'dart:html' as html if (dart.library.html) 'dart:html';

class ProfilePhotoUploadWidget extends StatefulWidget {
  const ProfilePhotoUploadWidget({super.key});

  @override
  State<ProfilePhotoUploadWidget> createState() => _ProfilePhotoUploadWidgetState();
}

class _ProfilePhotoUploadWidgetState extends State<ProfilePhotoUploadWidget> {
  bool _isUploading = false;

  Future<Uint8List?> _pickImageWeb() async {
    final html.FileUploadInputElement uploadInput = html.FileUploadInputElement();
    uploadInput.accept = 'image/*';
    uploadInput.click();

    await uploadInput.onChange.first;
    final files = uploadInput.files;
    if (files == null || files.isEmpty) return null;

    final reader = html.FileReader();
    reader.readAsArrayBuffer(files[0]);
    await reader.onLoad.first;

    return reader.result as Uint8List;
  }

  Future<void> _uploadProfilePhoto() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No user logged in'),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }

    try {
      setState(() => _isUploading = true);

      Uint8List? imageData;

      // Use HTML file picker for web - no image_picker dependency
      imageData = await _pickImageWeb();

      if (imageData == null) {
        setState(() => _isUploading = false);
        return;
      }

      // Upload to Firebase Storage
      final storageRef = FirebaseStorage.instance
          .ref()
          .child('profile_photos')
          .child('${user.uid}.jpg');

      final uploadTask = await storageRef.putData(
        imageData,
        SettableMetadata(contentType: 'image/jpeg'),
      );

      // Get download URL with cache busting
      final photoURL = await uploadTask.ref.getDownloadURL();

      // Add a small delay to ensure Firebase processes the upload
      await Future.delayed(const Duration(milliseconds: 500));

      // Update Firebase Auth profile
      await user.updatePhotoURL(photoURL);

      // Reload user to get updated photoURL
      await user.reload();

      // Force UI refresh by calling setState
      if (mounted) {
        setState(() => _isUploading = false);

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Profile photo updated successfully! Refreshing...'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e, stackTrace) {
      setState(() => _isUploading = false);
      // Print to console for debugging
      print('Photo upload error: $e');
      print('Stack trace: $stackTrace');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to upload photo: ${e.toString()}'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final photoURL = user?.photoURL;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Profile Photo',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                CircleAvatar(
                  radius: 40,
                  backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                  backgroundImage: photoURL != null && photoURL.isNotEmpty
                      ? NetworkImage(photoURL)
                      : null,
                  onBackgroundImageError: photoURL != null
                      ? (exception, stackTrace) {
                          print('Error loading profile image: $exception');
                        }
                      : null,
                  child: photoURL == null || photoURL.isEmpty
                      ? Icon(
                          Icons.person,
                          size: 40,
                          color: Theme.of(context).colorScheme.primary,
                        )
                      : null,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _isUploading ? null : _uploadProfilePhoto,
                    icon: _isUploading
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.upload),
                    label: Text(_isUploading ? 'Uploading...' : 'Upload Photo'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
