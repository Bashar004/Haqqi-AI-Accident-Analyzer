import 'dart:io';
import 'package:flutter/foundation.dart'; // ✅ Required for kIsWeb
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart'; // ✅ Required for XFile
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import 'package:provider/provider.dart';
import '../providers/accident_provider.dart';

class ImagePickerCard extends StatelessWidget {
  final String title;
  final XFile? image; // ✅ Changed from File to XFile
  final Function(XFile?) onImageSelected; // ✅ Changed from File to XFile
  final String? tip;

  const ImagePickerCard({
    super.key,
    required this.title,
    required this.image,
    required this.onImageSelected,
    this.tip,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: AppColors.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Title
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: AppColors.primaryDark.withValues(alpha: 0.1), // Fixed opacity
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(15),
                topRight: Radius.circular(15),
              ),
            ),
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.primaryDark,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          
          // Image Area
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: image != null
                  ? _buildImagePreview(context, image!)
                  : _buildImagePlaceholder(context),
            ),
          ),
          
          // Tip
          if (tip != null)
            Container(
              padding: const EdgeInsets.all(10),
              child: Row(
                children: [
                  const Icon(
                    Icons.lightbulb_outline,
                    size: 16,
                    color: AppColors.warning,
                  ),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Text(
                      tip!,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildImagePlaceholder(BuildContext context) {
    return InkWell(
      onTap: () => _showImageOptions(context),
      borderRadius: BorderRadius.circular(10),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: Colors.grey.shade300,
            width: 2,
            style: BorderStyle.solid,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.add_a_photo,
              size: 40,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 10),
            Text(
              AppStrings.takePhoto,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImagePreview(BuildContext context, XFile image) {
    return Stack(
      children: [
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            image: DecorationImage(
              // ✅ FIXED: Handle Web vs Mobile Image Display
              image: kIsWeb 
                  ? NetworkImage(image.path) as ImageProvider
                  : FileImage(File(image.path)),
              fit: BoxFit.cover,
            ),
          ),
        ),
        Positioned(
          top: 5,
          right: 5,
          child: Row(
            children: [
              _buildActionButton(
                icon: Icons.delete,
                color: AppColors.error,
                onTap: () => onImageSelected(null),
              ),
              const SizedBox(width: 5),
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

  Widget _buildActionButton({
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.2), // Fixed opacity
              blurRadius: 5,
            ),
          ],
        ),
        child: Icon(icon, color: Colors.white, size: 16),
      ),
    );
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
              leading: const Icon(
                Icons.camera_alt,
                color: AppColors.primaryDark,
              ),
              title: const Text('التقاط صورة جديدة'),
              onTap: () {
                Navigator.pop(context);
                _takePhoto(context);
              },
            ),
            ListTile(
              leading: const Icon(
                Icons.photo_library,
                color: AppColors.primaryDark,
              ),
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

  Future<void> _takePhoto(BuildContext context) async {
    try {
      final provider = context.read<AccidentProvider>();
      // ✅ Now returns XFile
      final image = await provider.takePhoto(); 
      if (image != null) {
        onImageSelected(image);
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
        onImageSelected(image);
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
}