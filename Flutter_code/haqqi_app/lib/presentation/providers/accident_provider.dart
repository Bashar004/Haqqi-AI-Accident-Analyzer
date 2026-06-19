import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart'; // ✅ Required for XFile
import '../../data/models/accident.dart';
import '../../data/services/api_service.dart';
import '../../data/services/location_service.dart';
import '../../data/services/image_service.dart';

class AccidentProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  final LocationService _locationService = LocationService();
  final ImageService _imageService = ImageService();

  // Location Data
  double? _latitude;
  double? _longitude;
  Position? _currentLocation;

  // Wizard State
  int _currentStep = 0;
  
  // ✅ Images (Changed all to XFile for Web compatibility)
  XFile? _sceneImage;
  XFile? _carAPlateImage;
  XFile? _carADamageImage;
  XFile? _carBPlateImage;
  XFile? _carBDamageImage;
  
  // Reporter Info
  String? _reporterName;
  String? _reporterPhone;
  String? _reporterEmail;
  
  // Report Result
  AccidentReport? _reportResult;
  
  // History
  List<AccidentSummary> _accidentHistory = [];
  
  // Loading & Error
  bool _isLoading = false;
  String? _errorMessage;
  int _uploadProgress = 0;

  // Getters
  double? get latitude => _latitude;
  double? get longitude => _longitude;
  int get currentStep => _currentStep;
  Position? get currentLocation => _currentLocation;
  
  // ✅ Updated Image Getters
  XFile? get sceneImage => _sceneImage;
  XFile? get carAPlateImage => _carAPlateImage;
  XFile? get carADamageImage => _carADamageImage;
  XFile? get carBPlateImage => _carBPlateImage;
  XFile? get carBDamageImage => _carBDamageImage;
  
  String? get reporterName => _reporterName;
  String? get reporterPhone => _reporterPhone;
  String? get reporterEmail => _reporterEmail;
  AccidentReport? get reportResult => _reportResult;
  List<AccidentSummary> get accidentHistory => _accidentHistory;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  int get uploadProgress => _uploadProgress;

  // Check if step is complete
  bool isStepComplete(int step) {
    switch (step) {
      case 0:
        return _sceneImage != null;
      case 1:
        return _carAPlateImage != null && _carADamageImage != null;
      case 2:
        return _carBPlateImage != null && _carBDamageImage != null;
      case 3:
        return true; // Review step
      default:
        return false;
    }
  }

  /// Next Step
  void nextStep() {
    if (_currentStep < 3) {
      _currentStep++;
      notifyListeners();
    }
  }

  /// Previous Step
  void previousStep() {
    if (_currentStep > 0) {
      _currentStep--;
      notifyListeners();
    }
  }

  /// Get Current Location
  Future<void> fetchCurrentLocation() async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();
      
      _currentLocation = await _locationService.getCurrentLocation();
      
      if (_currentLocation != null) {
        _latitude = _currentLocation!.latitude;
        _longitude = _currentLocation!.longitude;
      }

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }
  

  // ✅ Updated Setters to accept XFile
  void setSceneImage(XFile? image) {
    _sceneImage = image;
    notifyListeners();
  }

  void setCarAPlateImage(XFile? image) {
    _carAPlateImage = image;
    notifyListeners();
  }

  void setCarADamageImage(XFile? image) {
    _carADamageImage = image;
    notifyListeners();
  }

  void setCarBPlateImage(XFile? image) {
    _carBPlateImage = image;
    notifyListeners();
  }

  void setCarBDamageImage(XFile? image) {
    _carBDamageImage = image;
    notifyListeners();
  }

  /// Set Reporter Info
  void setReporterInfo({
    String? name,
    String? phone,
    String? email,
  }) {
    _reporterName = name;
    _reporterPhone = phone;
    _reporterEmail = email;
    notifyListeners();
  }

  /// Submit Report
  Future<void> submitReport() async {
    // Validate all required fields
    if (_latitude == null || _longitude == null) {
       throw 'لم يتم تحديد الموقع. يرجى تفعيل الموقع والمحاولة مرة أخرى.';
    }
    
    if (_sceneImage == null ||
        _carAPlateImage == null ||
        _carADamageImage == null ||
        _carBPlateImage == null ||
        _carBDamageImage == null) {
      throw 'يرجى إكمال جميع الخطوات والتقاط كافة الصور';
    }

    try {
      _isLoading = true;
      _errorMessage = null;
      _uploadProgress = 0;
      notifyListeners();

      _reportResult = await _apiService.reportAccident(
        latitude: _latitude!,
        longitude: _longitude!,
        reporterName: _reporterName,
        reporterPhone: _reporterPhone,
        reporterEmail: _reporterEmail,
        // ✅ Images are now correctly passed as XFile
        sceneImage: _sceneImage!,
        carAPlateImage: _carAPlateImage!,
        carADamageImage: _carADamageImage!,
        carBPlateImage: _carBPlateImage!,
        carBDamageImage: _carBDamageImage!,
        onSendProgress: (sent, total) {
          _uploadProgress = ((sent / total) * 100).toInt();
          notifyListeners();
        },
      );

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  /// Fetch History
  Future<void> fetchAccidentHistory() async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();
      _accidentHistory = await _apiService.getAccidentHistory();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  /// Reset Wizard
  void resetWizard() {
    _currentStep = 0;
    _currentLocation = null;
    _latitude = null;
    _longitude = null;
    _sceneImage = null;
    _carAPlateImage = null;
    _carADamageImage = null;
    _carBPlateImage = null;
    _carBDamageImage = null;
    _reporterName = null;
    _reporterPhone = null;
    _reporterEmail = null;
    _reportResult = null;
    _errorMessage = null;
    _uploadProgress = 0;
    notifyListeners();
  }

  /// Pick Image (Updated to return XFile)
  Future<XFile?> pickImage() async {
    final ImagePicker picker = ImagePicker();
    return await picker.pickImage(source: ImageSource.gallery);
  }

  Future<XFile?> takePhoto() async {
    final ImagePicker picker = ImagePicker();
    return await picker.pickImage(source: ImageSource.camera, imageQuality: 60);
  }

}
