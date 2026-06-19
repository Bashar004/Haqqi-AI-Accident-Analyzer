class LiabilityAssessment {
  final String atFaultParty;
  final String reasoning;
  final String confidence;

  LiabilityAssessment({
    required this.atFaultParty,
    required this.reasoning,
    required this.confidence,
  });

  factory LiabilityAssessment.fromJson(Map<String, dynamic> json) {
    return LiabilityAssessment(
      atFaultParty: json['atFaultParty'] ?? json['at_fault_party'] ?? '',
      reasoning: json['reasoning'] ?? '',
      confidence: json['confidence'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'at_fault_party': atFaultParty,
      'reasoning': reasoning,
      'confidence': confidence,
    };
  }
}
