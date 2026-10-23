class ManagementRecommendation {
  final String id;
  final String title;
  final String description;
  final String priority; // 'Tinggi', 'Sedang', 'Rendah'
  final String actionType; // 'quota', 'rotation', 'guides', 'closure'
  final String targetZone;
  final String implementationDetail;

  const ManagementRecommendation({
    required this.id,
    required this.title,
    required this.description,
    required this.priority,
    required this.actionType,
    required this.targetZone,
    required this.implementationDetail,
  });

  factory ManagementRecommendation.fromJson(Map<String, dynamic> json) {
    return ManagementRecommendation(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      priority: json['priority'] as String,
      actionType: json['action_type'] as String,
      targetZone: json['target_zone'] as String? ?? 'Pulau Pari',
      implementationDetail: json['implementation_detail'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'priority': priority,
      'action_type': actionType,
      'target_zone': targetZone,
      'implementation_detail': implementationDetail,
    };
  }
}
