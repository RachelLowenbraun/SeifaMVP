class ChildPhoto {
  final String id;
  final String url;
  final String thumbnailUrl;
  final String? description;
  final DateTime? dateTaken;
  final bool isSelected;

  ChildPhoto({
    required this.id,
    required this.url,
    required this.thumbnailUrl,
    this.description,
    this.dateTaken,
    this.isSelected = false,
  });

  ChildPhoto copyWith({
    String? id,
    String? url,
    String? thumbnailUrl,
    String? description,
    DateTime? dateTaken,
    bool? isSelected,
  }) {
    return ChildPhoto(
      id: id ?? this.id,
      url: url ?? this.url,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      description: description ?? this.description,
      dateTaken: dateTaken ?? this.dateTaken,
      isSelected: isSelected ?? this.isSelected,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'url': url,
      'thumbnailUrl': thumbnailUrl,
      'description': description,
      'dateTaken': dateTaken?.toIso8601String(),
      'isSelected': isSelected,
    };
  }

  factory ChildPhoto.fromJson(Map<String, dynamic> json) {
    return ChildPhoto(
      id: json['id'] as String,
      url: json['url'] as String,
      thumbnailUrl: json['thumbnailUrl'] as String,
      description: json['description'] as String?,
      dateTaken: json['dateTaken'] != null 
          ? DateTime.parse(json['dateTaken'] as String)
          : null,
      isSelected: json['isSelected'] as bool? ?? false,
    );
  }
}
