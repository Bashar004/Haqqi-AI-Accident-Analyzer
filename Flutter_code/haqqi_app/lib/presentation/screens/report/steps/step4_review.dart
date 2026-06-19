import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../providers/accident_provider.dart';
import '../../../widgets/custom_button.dart';
import '../loading_screen.dart';

class Step4Review extends StatefulWidget {
  const Step4Review({super.key});

  @override
  State<Step4Review> createState() => _Step4ReviewState();
}

class _Step4ReviewState extends State<Step4Review> {
  bool _showReporterInfo = false;
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AccidentProvider>(
      builder: (context, provider, child) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Title
              const Text(
                AppStrings.step4Title,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              const Text(
                AppStrings.step4Subtitle,
                style: TextStyle(
                  fontSize: 16,
                  color: AppColors.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 30),
              
              // Location Info
              _buildInfoCard(
                icon: Icons.location_on,
                title: AppStrings.location,
                subtitle: provider.currentLocation != null
                    ? 'Lat: \n'
                      'Lng: '
                    : 'غير متوفر',
              ),
              const SizedBox(height: 15),
              
              // Images
              _buildImagesCard(provider),
              const SizedBox(height: 15),
              
              // Reporter Info
              _buildReporterInfoSection(provider),
              const SizedBox(height: 15),
              
              // Note
              Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: AppColors.warning.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.warning.withOpacity(0.3),
                  ),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.info_outline, color: AppColors.warning),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        AppStrings.analysisNote,
                        style: TextStyle(
                          fontSize: 14,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 30),
              
              // Buttons
              Row(
                children: [
                  Expanded(
                    child: CustomButton(
                      text: AppStrings.previous,
                      onPressed: () => provider.previousStep(),
                      icon: Icons.arrow_back,
                      isPrimary: false,
                    ),
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: CustomButton(
                      text: AppStrings.submit,
                      onPressed: () => _submitReport(context, provider),
                      icon: Icons.send,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: AppColors.cardShadow,
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primaryDark, size: 30),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImagesCard(AccidentProvider provider) {
    final images = [
      {'title': 'المشهد', 'image': provider.sceneImage},
      {'title': 'لوحة A', 'image': provider.carAPlateImage},
      {'title': 'ضرر A', 'image': provider.carADamageImage},
      {'title': 'لوحة B', 'image': provider.carBPlateImage},
      {'title': 'ضرر B', 'image': provider.carBDamageImage},
    ];

    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: AppColors.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.photo_library, color: AppColors.primaryDark),
              SizedBox(width: 10),
              Text(
                ' (5)',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          SizedBox(
            height: 100,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: images.length,
              itemBuilder: (context, index) {
                final item = images[index];
                return Padding(
                  padding: const EdgeInsets.only(left: 10),
                  child: Column(
                    children: [
                      Container(
                        width: 70,
                        height: 70,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          image: item['image'] != null
                              ? DecorationImage(
                                  image: FileImage(item['image'] as File),
                                  fit: BoxFit.cover,
                                )
                              : null,
                          color: Colors.grey.shade200,
                        ),
                        child: item['image'] == null
                            ? const Icon(Icons.image, color: Colors.grey)
                            : null,
                      ),
                      const SizedBox(height: 5),
                      Text(
                        item['title'] as String,
                        style: const TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReporterInfoSection(AccidentProvider provider) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: AppColors.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.person, color: AppColors.primaryDark),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  AppStrings.reporterInfo,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Switch(
                value: _showReporterInfo,
                onChanged: (value) {
                  setState(() {
                    _showReporterInfo = value;
                  });
                },
                activeColor: AppColors.success,
              ),
            ],
          ),
          if (_showReporterInfo) ...[
            const SizedBox(height: 15),
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: AppStrings.reporterName,
                prefixIcon: Icon(Icons.person_outline),
              ),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: _phoneController,
              decoration: const InputDecoration(
                labelText: AppStrings.reporterPhone,
                prefixIcon: Icon(Icons.phone_outlined),
              ),
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 15),
            TextField(
              controller: _emailController,
              decoration: const InputDecoration(
                labelText: AppStrings.reporterEmail,
                prefixIcon: Icon(Icons.email_outlined),
              ),
              keyboardType: TextInputType.emailAddress,
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _submitReport(
      BuildContext context, AccidentProvider provider) async {
    // Save info
    if (_showReporterInfo) {
      provider.setReporterInfo(
        name: _nameController.text.trim(),
        phone: _phoneController.text.trim(),
        email: _emailController.text.trim(),
      );
    }

    // Go to Loading
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const LoadingScreen(),
        fullscreenDialog: true,
      ),
    );
  }
}
