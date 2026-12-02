class OrderContact {
  const OrderContact({
    required this.name,
    this.phone,
    this.address,
    this.vehicleType,
    this.vehicleNumber,
  });

  final String name;
  final String? phone;
  final String? address;
  final String? vehicleType;
  final String? vehicleNumber;

  bool get hasPhone => (phone ?? '').trim().isNotEmpty;

  static OrderContact? fromMap(Object? raw) {
    if (raw is! Map) return null;
    final m = Map<String, dynamic>.from(raw);
    String? text(String key) {
      final v = (m[key] as String?)?.trim();
      return (v == null || v.isEmpty) ? null : v;
    }

    return OrderContact(
      name: text('name') ?? '',
      phone: text('phone'),
      address: text('address'),
      vehicleType: text('vehicle_type'),
      vehicleNumber: text('vehicle_number'),
    );
  }
}

class OrderContacts {
  const OrderContacts({this.customer, this.restaurant, this.rider});

  final OrderContact? customer;
  final OrderContact? restaurant;
  final OrderContact? rider;

  factory OrderContacts.fromMap(Map<String, dynamic> map) => OrderContacts(
        customer: OrderContact.fromMap(map['customer']),
        restaurant: OrderContact.fromMap(map['restaurant']),
        rider: OrderContact.fromMap(map['rider']),
      );
}
