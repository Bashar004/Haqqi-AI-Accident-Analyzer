import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../providers/accident_provider.dart';
import '../../../widgets/custom_button.dart';
import '../../../widgets/image_picker_card.dart';

class Step3VehicleB extends StatelessWidget {
  const Step3VehicleB({super.key});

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
                AppStrings.step3Title,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              const Text(
                AppStrings.step3Subtitle,
                style: TextStyle(
                  fontSize: 16,
                  color: AppColors.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 30),
              
              // Plate Image
              Expanded(
                child: ImagePickerCard(
                  title: AppStrings.platePhoto,
                  image: provider.carBPlateImage,
                  onImageSelected: (image) {
                    provider.setCarBPlateImage(image);
                  },
                  tip: AppStrings.tipPlate,
                ),
              ),
              const SizedBox(height: 20),
              
              // Damage Image
              Expanded(
                child: ImagePickerCard(
                  title: AppStrings.damagePhoto,
                  image: provider.carBDamageImage,
                  onImageSelected: (image) {
                    provider.setCarBDamageImage(image);
                  },
                  tip: AppStrings.tipDamage,
                ),
              ),
              const SizedBox(height: 20),
              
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
                      text: AppStrings.next,
                      onPressed: provider.carBPlateImage != null &&
                              provider.carBDamageImage != null
                          ? () => provider.nextStep()
                          : null,
                      icon: Icons.arrow_forward,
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
}
