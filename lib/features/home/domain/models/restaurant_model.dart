class RestaurantModel {
  final String id;
  final String name;
  final String imageUrl;
  final String cuisineType;
  final double rating;
  final int reviewCount;
  final int deliveryTimeMin;
  final double deliveryFee;
  final bool isOpen;
  final bool isFeatured;
  final String? offer;
  final String? address;
  final String? phone;

  final int busyExtraMinutes;

  bool get isBusy => busyExtraMinutes > 0;

  const RestaurantModel({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.cuisineType,
    required this.rating,
    required this.reviewCount,
    required this.deliveryTimeMin,
    required this.deliveryFee,
    required this.isOpen,
    this.isFeatured = false,
    this.offer,
    this.address,
    this.phone,
    this.busyExtraMinutes = 0,
  });

  bool get hasOffer => offer != null && offer!.trim().isNotEmpty;

  factory RestaurantModel.fromMap(Map<String, dynamic> map) {
    final busyUntil = map['busy_until'] is String
        ? DateTime.tryParse(map['busy_until'] as String)
        : null;
    final busy = busyUntil != null && busyUntil.isAfter(DateTime.now())
        ? (map['busy_extra_minutes'] as num?)?.toInt() ?? 0
        : 0;
    return RestaurantModel(
      id: map['id'] as String,
      name: map['name'] as String,
      imageUrl: map['image_url'] as String? ?? '',
      cuisineType: map['cuisine_type'] as String,
      rating: (map['rating'] as num).toDouble(),
      reviewCount: map['review_count'] as int,
      deliveryTimeMin: (map['delivery_time_min'] as int) + busy,
      deliveryFee: (map['delivery_fee'] as num).toDouble(),
      isOpen: map['is_open'] as bool,
      isFeatured: map['is_featured'] as bool? ?? false,
      offer: map['offer'] as String?,
      address: map['address'] as String?,
      phone: map['phone'] as String?,
      busyExtraMinutes: busy,
    );
  }
}
