import 'dart:io';

import 'package:depi_final_project/presentation/utils/app_colors.dart';
import 'package:depi_final_project/presentation/utils/app_styles.dart';
import 'package:depi_final_project/presentation/utils/auth_validators.dart';
import 'package:depi_final_project/presentation/widgets/app_bar_widgets/wordly_appbar_widget.dart';
import 'package:depi_final_project/presentation/widgets/custom_widgets/custom_button.dart';
import 'package:depi_final_project/presentation/widgets/custom_widgets/custom_text_filed.dart';
import 'package:depi_final_project/presentation/widgets/profile_widgets/profile_avatar.dart';
import 'package:depi_final_project/services/auth_service.dart';
import 'package:depi_final_project/services/profile_photo_service.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

/// Edit Profile: photo, full name and email.
///
/// Every part is independent. Change only what you want (one or several)
/// and press "Save Changes": only what was edited is sent to Firebase.
///
/// - Photo: stored on the phone (see [ProfilePhotoService]).
/// - Name: saved as the Firebase display name.
/// - Email: Firebase sends a confirmation link to the NEW address; the
///   account email changes after the user taps it. The current password is
///   asked in a dialog first (Firebase requires it for this change).
class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _emailController;

  /// Photo picked but not saved yet.
  File? _pendingPhoto;

  /// The user chose "Remove photo" (applied on save).
  bool _removePhoto = false;

  bool _isSaving = false;

  String get _savedName =>
      AuthService.instance.currentUser?.displayName?.trim() ?? '';
  String get _savedEmail => AuthService.instance.currentUser?.email ?? '';

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: _savedName);
    _emailController = TextEditingController(text: _savedEmail);
    // Rebuild when typing, so the changed-state of each field stays up to date.
    _nameController.addListener(_refresh);
    _emailController.addListener(_refresh);
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  // ----- what changed ------------------------------------------------------

  bool get _nameChanged => _nameController.text.trim() != _savedName;

  bool get _emailChanged =>
      _emailController.text.trim().toLowerCase() != _savedEmail.toLowerCase();

  bool get _photoChanged =>
      _pendingPhoto != null ||
      (_removePhoto && ProfilePhotoService.instance.photo.value != null);

  bool get _hasChanges => _nameChanged || _emailChanged || _photoChanged;

  // ----- photo -------------------------------------------------------------

  Future<void> _pickPhoto(ImageSource source) async {
    try {
      final picked = await ImagePicker().pickImage(
        source: source,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 85,
      );
      if (picked == null || !mounted) return;
      setState(() {
        _pendingPhoto = File(picked.path);
        _removePhoto = false;
      });
    } catch (_) {
      _showMessage('Could not open the camera or gallery');
    }
  }

  void _showPhotoOptions() {
    final hasPhoto = _pendingPhoto != null ||
        (!_removePhoto && ProfilePhotoService.instance.photo.value != null);

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.white,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Choose from gallery'),
              onTap: () {
                Navigator.pop(sheetContext);
                _pickPhoto(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('Take a photo'),
              onTap: () {
                Navigator.pop(sheetContext);
                _pickPhoto(ImageSource.camera);
              },
            ),
            if (hasPhoto)
              ListTile(
                leading: const Icon(Icons.delete_outline, color: AppColors.red),
                title: const Text(
                  'Remove photo',
                  style: TextStyle(color: AppColors.red),
                ),
                onTap: () {
                  Navigator.pop(sheetContext);
                  setState(() {
                    _pendingPhoto = null;
                    _removePhoto = true;
                  });
                },
              ),
          ],
        ),
      ),
    );
  }

  // ----- save --------------------------------------------------------------

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  /// Asks for the current password (needed by Firebase to change the email).
  /// Returns null when the user cancels.
  Future<String?> _askCurrentPassword() {
    final controller = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.white,
        title: const Text('Confirm it is you'),
        content: TextField(
          controller: controller,
          obscureText: true,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Current password'),
          onSubmitted: (v) => Navigator.pop(dialogContext, v),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, controller.text),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
  }

  Future<void> _save() async {
    if (_isSaving) return;
    FocusScope.of(context).unfocus();

    if (!_hasChanges) {
      _showMessage('No changes to save');
      return;
    }
    if (!_formKey.currentState!.validate()) return;

    // Ask first, so nothing is saved if the user changes their mind.
    String? currentPassword;
    if (_emailChanged) {
      currentPassword = await _askCurrentPassword();
      if (currentPassword == null || !mounted) return;
    }

    setState(() => _isSaving = true);

    final auth = AuthService.instance;
    final photos = ProfilePhotoService.instance;
    final done = <String>[];
    String? error;

    try {
      // Changing the email needs a fresh login, so confirm it first.
      if (currentPassword != null) {
        await auth.reauthenticate(currentPassword);
      }

      if (_nameChanged) {
        await auth.updateDisplayName(_nameController.text);
        done.add('Name updated');
      }

      if (_photoChanged) {
        if (_pendingPhoto != null) {
          await photos.save(_pendingPhoto!);
        } else {
          await photos.remove();
        }
        _pendingPhoto = null;
        _removePhoto = false;
        done.add('Photo updated');
      }

      // Last, because it is the one most likely to be refused
      // (e.g. the email already belongs to another account).
      if (_emailChanged) {
        final newEmail = _emailController.text.trim();
        await auth.updateEmail(newEmail);
        _emailController.text = _savedEmail; // keep showing the current email
        done.add('Confirmation link sent to $newEmail');
      }
    } on AuthException catch (e) {
      error = e.message;
    } catch (_) {
      error = 'Something went wrong. Try again';
    }

    if (!mounted) return;
    setState(() => _isSaving = false);

    if (error == null) {
      final messenger = ScaffoldMessenger.of(context);
      Navigator.of(context).pop();
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(done.join('\n'))));
    } else {
      // Stay on the screen; also tell the user what already went through.
      _showMessage(done.isEmpty ? error : '${done.join(', ')}. But: $error');
    }
  }

  // ----- UI ----------------------------------------------------------------

  File? get _shownPhoto {
    if (_pendingPhoto != null) return _pendingPhoto;
    if (_removePhoto) return null;
    return ProfilePhotoService.instance.photo.value;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const WordlyAppbarWidget(showProfile: false),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(top: 16, bottom: 16),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // ----- photo -----
                  Stack(
                    alignment: AlignmentDirectional.bottomEnd,
                    children: [
                      ProfileAvatarView(file: _shownPhoto, radius: 90),
                      GestureDetector(
                        onTap: _showPhotoOptions,
                        child: const CircleAvatar(
                          radius: 25,
                          backgroundColor: AppColors.darkBlue,
                          child: Icon(
                            Icons.camera_alt_outlined,
                            size: 30,
                            color: AppColors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // ----- name + email -----
                  _SectionCard(
                    children: [
                      _label('Full Name', trailing: 'Required'),
                      CustomTextField(
                        controller: _nameController,
                        hintText: 'Enter Full Name',
                        prefixIcon: Icons.person_outline,
                        textInputAction: TextInputAction.next,
                        // Only checked when the name was edited, so editing
                        // another section never fails because of this one.
                        validator: (v) =>
                            _nameChanged ? AuthValidators.fullName(v) : null,
                      ),
                      const SizedBox(height: 12),
                      _label('Email Address'),
                      CustomTextField(
                        controller: _emailController,
                        hintText: 'Enter Email Address',
                        prefixIcon: Icons.email_outlined,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        validator: (v) =>
                            _emailChanged ? AuthValidators.email(v) : null,
                      ),
                      if (_emailChanged)
                        Padding(
                          padding: const EdgeInsets.only(top: 6, left: 4),
                          child: Text(
                            'We will send a confirmation link to the new '
                            'address. Your email changes after you tap it.',
                            style: AppStyles.blackInterSemiBoldDarkGrey14
                                .copyWith(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w400,
                                ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CustomButton(
                textButton: _isSaving ? 'Saving...' : 'Save Changes',
                font: AppStyles.blackInterSemiBoldWhite14,
                backGroundColor: const Color(0xff2563EB),
                onPressed: _isSaving ? null : _save,
              ),
              const SizedBox(height: 4),
              CustomButton(
                textButton: 'Cancel',
                font: AppStyles.blackInterSemiBoldBlack14,
                backGroundColor: const Color(0xffEAEDFF),
                onPressed: _isSaving ? null : () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _label(String text, {String? trailing}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(text, style: AppStyles.blackInterSemiBoldDarkGrey14),
          if (trailing != null)
            Text(trailing, style: AppStyles.blackInterSemiBoldDarkGrey14),
        ],
      ),
    );
  }
}

/// White rounded card used by every section of the screen.
class _SectionCard extends StatelessWidget {
  final List<Widget> children;

  const _SectionCard({required this.children});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      color: AppColors.white,
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children,
        ),
      ),
    );
  }
}
