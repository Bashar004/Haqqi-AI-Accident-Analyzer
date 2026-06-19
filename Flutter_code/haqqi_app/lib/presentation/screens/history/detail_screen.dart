import 'package:flutter/material.dart';
import 'package:haqqi_app/data/models/vehicle.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../data/services/api_service.dart';
import '../../../data/models/accident.dart';
import 'package:cached_network_image/cached_network_image.dart';

class DetailScreen extends StatefulWidget {
  final int accidentId;
  const DetailScreen({super.key, required this.accidentId});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  final ApiService _apiService = ApiService();
  AccidentDetail? _detail;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadDetails();
  }

  Future<void> _loadDetails() async {
    try {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
      final detail = await _apiService.getAccidentDetail(widget.accidentId);
      setState(() {
        _detail = detail;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_detail != null
            ? 'تفاصيل ${_detail!.reportId}'
            : AppStrings.reportDetails),
        backgroundColor: AppColors.primaryDark,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
              ? _buildError()
              : _buildContent(),
    );
  }

  Widget _buildError() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 60, color: AppColors.error),
          const SizedBox(height: 20),
          Text(
            _errorMessage!,
            style: const TextStyle(fontSize: 16),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: _loadDetails,
            child: const Text(AppStrings.tryAgain),
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    if (_detail == null) return const SizedBox();
    
    final dateFormat = DateFormat('dd/MM/yyyy - HH:mm', 'ar');
    
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Info Section
          _buildSection(
            title: AppStrings.accidentInfo,
            child: Column(
              children: [
                _buildInfoRow(Icons.calendar_today, AppStrings.date,
                    dateFormat.format(_detail!.reportDate)),
                const Divider(),
                _buildInfoRow(
                  Icons.location_on,
                  AppStrings.location,
                  'Lat: ${_detail!.latitude.toStringAsFixed(4)}, '
                  'Lng: ${_detail!.longitude.toStringAsFixed(4)}',
                ),
                const Divider(),
                _buildInfoRow(Icons.info, AppStrings.status, _detail!.status),
              ],
            ),
          ),
          const SizedBox(height: 20),
          
          // Images
          if (_detail!.images.isNotEmpty) ...[
            _buildSection(
              title: '${AppStrings.images} (${_detail!.images.length})',
              child: SizedBox(
                height: 120,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: _detail!.images.length,
                  itemBuilder: (context, index) {
                    final image = _detail!.images[index];
                    return Padding(
                      padding: const EdgeInsets.only(left: 10),
                      child: GestureDetector(
                        onTap: () => _showImageDialog(image.imageUrl),
                        child: Column(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: CachedNetworkImage(
                                imageUrl: 'http://10.0.2.2:8081${image.imageUrl}',
                                width: 80,
                                height: 80,
                                fit: BoxFit.cover,
                                placeholder: (context, url) =>
                                    const Center(child: CircularProgressIndicator()),
                                errorWidget: (context, url, error) =>
                                    const Icon(Icons.error),
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              image.imageType,
                              style: const TextStyle(fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
          
          // Description
          _buildSection(
            title: AppStrings.accidentDescription,
            child: Text(
              _detail!.description,
              style: const TextStyle(
                fontSize: 15,
                height: 1.6,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          const SizedBox(height: 20),
          
          // Vehicles
          _buildSection(
            title: AppStrings.vehicles,
            child: Column(
              children: _detail!.vehicles.asMap().entries.map((entry) {
                final index = entry.key;
                final vehicle = entry.value;
                return Column(
                  children: [
                    if (index > 0) const Divider(height: 30),
                    _buildVehicleCard(vehicle, index + 1),
                  ],
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 20),
          
          // Liability
          if (_detail!.liabilityAssessment != null)
            _buildSection(
              title: AppStrings.liabilityAssessment,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildLiabilityRow(
                    AppStrings.atFault,
                    _detail!.liabilityAssessment!.atFaultParty,
                  ),
                  const SizedBox(height: 15),
                  _buildLiabilityRow(
                    AppStrings.reasoning,
                    _detail!.liabilityAssessment!.reasoning,
                  ),
                  const SizedBox(height: 15),
                  _buildLiabilityRow(
                    AppStrings.confidence,
                    _detail!.liabilityAssessment!.confidence,
                  ),
                ],
              ),
            ),
          const SizedBox(height: 30),
          
          // Actions
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.share),
                  label: const Text(AppStrings.shareReport),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 15),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.download),
                  label: const Text(AppStrings.downloadPDF),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 15),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSection({required String title, required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: AppColors.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.primaryDark,
            ),
          ),
          const SizedBox(height: 15),
          child,
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppColors.primaryDark),
          const SizedBox(width: 10),
          Text(
            '$label: ',
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVehicleCard(Vehicle vehicle, int number) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${AppStrings.vehicle} $number: ${vehicle.vehicleId}',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            '${AppStrings.damage}: ${vehicle.damageDescription}',
            style: const TextStyle(fontSize: 14),
          ),
          const SizedBox(height: 5),
          Row(
            children: [
              Text(
                '${AppStrings.severity}: ',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: _getSeverityColor(vehicle.damageSeverity),
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Text(
                  vehicle.damageSeverity,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLiabilityRow(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          value,
          style: const TextStyle(
            fontSize: 15,
            color: AppColors.textPrimary,
            height: 1.5,
          ),
        ),
      ],
    );
  }

  Color _getSeverityColor(String severity) {
    switch (severity) {
      case 'طفيف':
        return AppColors.success;
      case 'متوسط':
        return AppColors.warning;
      case 'بليغ':
      case 'بليغ جداً':
      case 'كلي':
        return AppColors.error;
      default:
        return Colors.grey;
    }
  }

  void _showImageDialog(String imageUrl) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        child: CachedNetworkImage(
          imageUrl: 'http://10.0.2.2:8081$imageUrl',
          placeholder: (context, url) => const Center(child: CircularProgressIndicator()),
          errorWidget: (context, url, error) => const Icon(Icons.error),
        ),
      ),
    );
  }
}
