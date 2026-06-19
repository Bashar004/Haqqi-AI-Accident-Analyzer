class Vehicle {
  final String vehicleId;
  final String damageDescription;
  final String damageSeverity;

  Vehicle({
    required this.vehicleId,
    required this.damageDescription,
    required this.damageSeverity,
  });

  factory Vehicle.fromJson(Map<String, dynamic> json) {
    return Vehicle(
      vehicleId: json['vehicleId'] ?? json['vehicle_id'] ?? '',
      damageDescription:
          json['damageDescription'] ?? json['damage_description'] ?? '',
      damageSeverity:
          json['damageSeverity'] ?? json['damage_severity'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'vehicle_id': vehicleId,
      'damage_description': damageDescription,
      'damage_severity': damageSeverity,
    };
  }
}
