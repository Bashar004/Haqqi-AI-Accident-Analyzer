import 'vehicle.dart';
import 'liability.dart';

class AccidentReport {
  final String accidentDescription;
  final List<Vehicle> vehicles;
  final LiabilityAssessment liabilityAssessment;

  AccidentReport({
    required this.accidentDescription,
    required this.vehicles,
    required this.liabilityAssessment,
  });

  factory AccidentReport.fromJson(Map<String, dynamic> json) {
    return AccidentReport(
      accidentDescription: json['accident_description'] ?? '',
      vehicles: (json['vehicles'] as List?)
              ?.map((v) => Vehicle.fromJson(v))
              .toList() ??
          [],
      liabilityAssessment: LiabilityAssessment.fromJson(
          json['liability_assessment'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'accident_description': accidentDescription,
      'vehicles': vehicles.map((v) => v.toJson()).toList(),
      'liability_assessment': liabilityAssessment.toJson(),
    };
  }
}

class AccidentSummary {
  final int id;
  final String reportId;
  final DateTime reportDate;
  final double latitude;
  final double longitude;
  final String status;
  final String atFaultParty;

  AccidentSummary({
    required this.id,
    required this.reportId,
    required this.reportDate,
    required this.latitude,
    required this.longitude,
    required this.status,
    required this.atFaultParty,
  });

  factory AccidentSummary.fromJson(Map<String, dynamic> json) {
    return AccidentSummary(
      id: json['id'],
      reportId: json['reportId'] ?? '',
      reportDate: DateTime.parse(json['reportDate']),
      latitude: json['latitude']?.toDouble() ?? 0.0,
      longitude: json['longitude']?.toDouble() ?? 0.0,
      status: json['status'] ?? '',
      atFaultParty: json['atFaultParty'] ?? '',
    );
  }
}

class AccidentDetail {
  final int id;
  final String reportId;
  final DateTime reportDate;
  final double latitude;
  final double longitude;
  final String status;
  final String description;
  final List<Vehicle> vehicles;
  final LiabilityAssessment? liabilityAssessment;
  final List<AccidentImage> images;

  AccidentDetail({
    required this.id,
    required this.reportId,
    required this.reportDate,
    required this.latitude,
    required this.longitude,
    required this.status,
    required this.description,
    required this.vehicles,
    this.liabilityAssessment,
    required this.images,
  });

  factory AccidentDetail.fromJson(Map<String, dynamic> json) {
    return AccidentDetail(
      id: json['id'],
      reportId: json['reportId'] ?? '',
      reportDate: DateTime.parse(json['reportDate']),
      latitude: json['latitude']?.toDouble() ?? 0.0,
      longitude: json['longitude']?.toDouble() ?? 0.0,
      status: json['status'] ?? '',
      description: json['description'] ?? '',
      vehicles: (json['vehicles'] as List?)
              ?.map((v) => Vehicle.fromJson(v))
              .toList() ??
          [],
      liabilityAssessment: json['liabilityAssessment'] != null
          ? LiabilityAssessment.fromJson(json['liabilityAssessment'])
          : null,
      images: (json['images'] as List?)
              ?.map((img) => AccidentImage.fromJson(img))
              .toList() ??
          [],
    );
  }
}

class AccidentImage {
  final String imageType;
  final String imageUrl;

  AccidentImage({
    required this.imageType,
    required this.imageUrl,
  });

  factory AccidentImage.fromJson(Map<String, dynamic> json) {
    return AccidentImage(
      imageType: json['imageType'] ?? '',
      imageUrl: json['imageUrl'] ?? '',
    );
  }
}
