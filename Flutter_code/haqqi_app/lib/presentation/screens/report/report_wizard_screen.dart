import 'dart:io';
import 'package:flutter/foundation.dart'; // Required for kIsWeb
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart'; // Required for XFile
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../data/services/api_service.dart';
import '../../providers/accident_provider.dart'; 

class ReportWizardScreen extends StatefulWidget {
  const ReportWizardScreen({super.key});

  @override
  State<ReportWizardScreen> createState() => _ReportWizardScreenState();
}

class _ReportWizardScreenState extends State<ReportWizardScreen> {
  final ApiService _apiService = ApiService();
  int _currentStep = 0;
  bool _isUploading = false;

  // ✅ FIXED: Changed File? to XFile? (Cross-platform compatible)
  XFile? _sceneImage;
  XFile? _plateAImage;
  XFile? _damageAImage;
  XFile? _plateBImage;
  XFile? _damageBImage;

  // Step Data (Title & Subtitle)
  final List<Map<String, String>> _steps = [
    {
      'title': 'صورة الحادث العامة',
      'subtitle': 'التقط صورة شاملة تظهر موقع السيارتين معاً',
    },
    {
      'title': 'رقم لوحة المركبة (أ)',
      'subtitle': 'السيارة الأولى: صورة واضحة للوحة الأرقام',
    },
    {
      'title': 'ضرر المركبة (أ)',
      'subtitle': 'السيارة الأولى: صورة مقربة لمكان الضربة',
    },
    {
      'title': 'رقم لوحة المركبة (ب)',
      'subtitle': 'السيارة الثانية: صورة واضحة للوحة الأرقام',
    },
    {
      'title': 'ضرر المركبة (ب)',
      'subtitle': 'السيارة الثانية: صورة مقربة لمكان الضربة',
    },
  ];

  @override
  Widget build(BuildContext context) {
    // 1. WillPopScope handles the Android "Back" button behavior
    // Updated to PopScope for Flutter 3.12+ compatibility
    return PopScope(
      canPop: _currentStep == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        setState(() => _currentStep--);
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text('خطوة ${_currentStep + 1} من ${_steps.length}'),
          centerTitle: true,
          backgroundColor: AppColors.primaryDark,
          iconTheme: const IconThemeData(color: Colors.white),
          titleTextStyle: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
            fontFamily: 'Cairo', // Ensure font consistency
          ),
        ),
        body: Column(
          children: [
            // 2. YOUR CUSTOM DESIGN: Segmented Progress Indicator
            _buildCustomProgressIndicator(),

            // 3. Current Step Content
            Expanded(
              child: _buildCurrentStepContent(),
            ),

            // 4. Bottom Navigation Buttons
            _buildBottomControls(),
          ],
        ),
      ),
    );
  }

  // ✅ Keeps your exact Progress Bar Design
  Widget _buildCustomProgressIndicator() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 30),
      color: Colors.white,
      child: Row(
        children: List.generate(_steps.length, (index) {
          final isCompleted = index < _currentStep;
          final isCurrent = index == _currentStep;

          return Expanded(
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    height: 4,
                    decoration: BoxDecoration(
                      color: isCompleted || isCurrent
                          ? AppColors.success
                          : Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                if (index < _steps.length - 1) const SizedBox(width: 8),
              ],
            ),
          );
        }),
      ),
    );
  }

  // ✅ Step Content (Updated to handle XFile display safely)
  Widget _buildCurrentStepContent() {
    final stepData = _steps[_currentStep];
    final currentImage = _getImageForStep(_currentStep);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SizedBox(height: 20),
          Text(
            stepData['title']!,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppColors.primaryDark,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 10),
          Text(
            stepData['subtitle']!,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 40),

          // Image Card
          GestureDetector(
            onTap: () => _pickImage(_currentStep),
            child: Container(
              height: 280,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: AppColors.primaryDark.withValues(alpha: 0.2),
                  width: 2,
                  style: BorderStyle.solid,
                ),
                // ✅ FIXED: Conditionally render image provider based on Web vs Mobile
                image: currentImage != null
                    ? DecorationImage(
                        image: kIsWeb 
                            ? NetworkImage(currentImage.path) as ImageProvider
                            : FileImage(File(currentImage.path)),
                        fit: BoxFit.cover,
                      )
                    : null,
              ),
              child: currentImage == null
                  ? Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Icon(Icons.add_a_photo, size: 50, color: AppColors.primaryDark),
                        SizedBox(height: 15),
                        Text(
                          "اضغط لالتقاط الصورة",
                          style: TextStyle(
                            color: AppColors.primaryDark,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    )
                  : Stack(
                      children: [
                        Positioned(
                          top: 10,
                          left: 10,
                          child: CircleAvatar(
                            backgroundColor: Colors.white,
                            child: IconButton(
                              icon: const Icon(Icons.edit, color: AppColors.primaryDark),
                              onPressed: () => _pickImage(_currentStep),
                            ),
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }

  // ✅ Bottom Buttons
  Widget _buildBottomControls() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, -5),
          )
        ],
      ),
      child: Row(
        children: [
          if (_currentStep > 0)
            TextButton(
              onPressed: () {
                setState(() => _currentStep--);
              },
              child: const Text("السابق", style: TextStyle(fontSize: 16)),
            ),
          const Spacer(),
          ElevatedButton(
            onPressed: _isUploading ? null : _handleNext,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryDark,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
            ),
            child: _isUploading
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                : Text(
                    _currentStep == _steps.length - 1 ? "إرسال التقرير" : "التالي",
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
          ),
        ],
      ),
    );
  }

  // --- Logic Helpers ---

  // ✅ FIXED: Return Type is XFile?
  XFile? _getImageForStep(int index) {
    switch (index) {
      case 0: return _sceneImage;
      case 1: return _plateAImage;
      case 2: return _damageAImage;
      case 3: return _plateBImage;
      case 4: return _damageBImage;
      default: return null;
    }
  }

  Future<void> _pickImage(int index) async {
    final ImagePicker picker = ImagePicker();
    // ✅ FIXED: Keep as XFile
    final XFile? image = await picker.pickImage(source: ImageSource.camera, imageQuality: 60);

    if (image != null) {
      setState(() {
        switch (index) {
          case 0: _sceneImage = image; break;
          case 1: _plateAImage = image; break;
          case 2: _damageAImage = image; break;
          case 3: _plateBImage = image; break;
          case 4: _damageBImage = image; break;
        }
      });
    }
  }

  void _handleNext() async {
    if (_getImageForStep(_currentStep) == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("يرجى التقاط الصورة للمتابعة"), backgroundColor: AppColors.error),
      );
      return;
    }

    if (_currentStep < _steps.length - 1) {
      setState(() => _currentStep++);
    } else {
      await _submitReport();
    }
  }

  Future<void> _submitReport() async {
    setState(() => _isUploading = true);

    try {
      final provider = context.read<AccidentProvider>();
      
      // ✅ FIXED: Sending XFile objects to API Service
      await _apiService.reportAccident(
        latitude: provider.latitude ?? 0.0,
        longitude: provider.longitude ?? 0.0,
        sceneImage: _sceneImage!,
        carAPlateImage: _plateAImage!,
        carADamageImage: _damageAImage!,
        carBPlateImage: _plateBImage!,
        carBDamageImage: _damageBImage!,
      );

      if (mounted) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (ctx) => AlertDialog(
            title: const Text("تم الإرسال بنجاح"),
            content: const Text("جاري تحليل الحادث... انتقل للسجل لمشاهدة النتيجة."),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(ctx);
                  Navigator.pop(context);
                  Navigator.pushReplacementNamed(context, '/history');
                },
                child: const Text("موافق"),
              )
            ],
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("خطأ: $e"), backgroundColor: AppColors.error),
        );
      }
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }
}