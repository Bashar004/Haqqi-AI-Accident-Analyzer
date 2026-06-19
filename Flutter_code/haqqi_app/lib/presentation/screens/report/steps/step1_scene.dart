import 'dart:io';
import 'package:flutter/foundation.dart'; // ✅ Required for kIsWeb
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart'; // ✅ Required for XFile
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../providers/accident_provider.dart';
import '../../../widgets/custom_button.dart';

class Step1Scene extends StatelessWidget {
  const Step1Scene({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AccidentProvider>(
      builder: (context, provider, child) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Title
              const Text(
                AppStrings.step1Title,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              
              // Subtitle
              const Text(
                AppStrings.step1Subtitle,
                style: TextStyle(
                  fontSize: 16,
                  color: AppColors.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 30),
              
              // Image Area
              Expanded(
                child: provider.sceneImage != null
                    ? _buildImagePreview(context, provider.sceneImage!) // ✅ Now accepts XFile
                    : _buildImagePlaceholder(context),
              ),
              const SizedBox(height: 20),
              
              // Tip
              Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  // ✅ FIXED: withOpacity -> withValues
                  color: AppColors.warning.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    // ✅ FIXED: withOpacity -> withValues
                    color: AppColors.warning.withValues(alpha: 0.3),
                  ),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.lightbulb_outline, color: AppColors.warning),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        AppStrings.tipScene,
                        style: TextStyle(
                          fontSize: 14,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              
              // Next Button
              CustomButton(
                text: AppStrings.next,
                onPressed: provider.sceneImage != null
                    ? () => provider.nextStep()
                    : null,
                icon: Icons.arrow_forward,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildImagePlaceholder(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.grey.shade300,
          width: 2,
          style: BorderStyle.solid,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.add_a_photo,
            size: 80,
            color: AppColors.textSecondary,
          ),
          const SizedBox(height: 20),
          const Text(
            AppStrings.takePhoto,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 30),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildImageButton(
                context,
                icon: Icons.camera_alt,
                label: 'الكاميرا',
                onTap: () => _takePhoto(context),
              ),
              const SizedBox(width: 20),
              _buildImageButton(
                context,
                icon: Icons.photo_library,
                label: 'المعرض',
                onTap: () => _pickImage(context),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ✅ FIXED: Changed File -> XFile and added Web logic
  Widget _buildImagePreview(BuildContext context, XFile image) {
    return Stack(
      children: [
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            image: DecorationImage(
              // ✅ FIXED: Check kIsWeb to avoid crashing
              image: kIsWeb
                  ? NetworkImage(image.path) as ImageProvider
                  : FileImage(File(image.path)),
              fit: BoxFit.cover,
            ),
          ),
        ),
        Positioned(
          top: 10,
          right: 10,
          child: Row(
            children: [
              _buildActionButton(
                icon: Icons.delete,
                color: AppColors.error,
                onTap: () {
                  context.read<AccidentProvider>().setSceneImage(null);
                },
              ),
              const SizedBox(width: 10),
              _buildActionButton(
                icon: Icons.edit,
                color: AppColors.primaryDark,
                onTap: () => _showImageOptions(context),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildImageButton(
    BuildContext context, {
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(15),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
        decoration: BoxDecoration(
          color: AppColors.primaryDark,
          borderRadius: BorderRadius.circular(15),
        ),
        child: Column(
          children: [
            Icon(icon, color: Colors.white, size: 30),
            const SizedBox(height: 5),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          boxShadow: AppColors.cardShadow,
        ),
        child: Icon(icon, color: Colors.white, size: 20),
      ),
    );
  }

  Future<void> _takePhoto(BuildContext context) async {
    try {
      final provider = context.read<AccidentProvider>();
      // ✅ Now returns XFile
      final image = await provider.takePhoto();
      if (image != null) {
        provider.setSceneImage(image);
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString()),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  Future<void> _pickImage(BuildContext context) async {
    try {
      final provider = context.read<AccidentProvider>();
      // ✅ Now returns XFile
      final image = await provider.pickImage();
      if (image != null) {
        provider.setSceneImage(image);
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString()),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  void _showImageOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt, color: AppColors.primaryDark),
              title: const Text('التقاط صورة جديدة'),
              onTap: () {
                Navigator.pop(context);
                _takePhoto(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library, color: AppColors.primaryDark),
              title: const Text('اختيار من المعرض'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(context);
              },
            ),
          ],
        ),
      ),
    );
  }
}