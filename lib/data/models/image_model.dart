class BusinessImage {
  final String id;
  final String businessId;
  final String imageUrl;
  final int sortOrder;
  final String type;

  BusinessImage({
    required this.id,
    required this.businessId,
    required this.imageUrl,
    required this.sortOrder,
    required this.type,
  });

  factory BusinessImage.fromJson(Map<String, dynamic> json) {
    return BusinessImage(
      id: json['id'],
      businessId: json['business_id'],
      imageUrl: json['image_url'],
      sortOrder: json['sort_order'] ?? 0,
      type: json['type'] ?? 'normal',
    );
  }
}
