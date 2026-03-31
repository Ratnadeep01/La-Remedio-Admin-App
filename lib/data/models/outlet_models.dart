class Outlet {
  final String id;
  final String businessId;
  final String? name;
  final String? addressLine1;
  final String? addressLine2;
  final String? city;
  final String? state;
  final String? pincode;
  final double? latitude;
  final double? longitude;
  final String contactNumber;

  Outlet({
    required this.id,
    required this.businessId,
    this.name,
    this.addressLine1,
    this.addressLine2,
    this.city,
    this.state,
    this.pincode,
    this.latitude,
    this.longitude,
    required this.contactNumber,
  });

  factory Outlet.fromJson(Map<String, dynamic> json) {
    return Outlet(
      id: json['id'],
      businessId: json['business_id'],
      name: json['name'],
      addressLine1: json['address_line1'],
      addressLine2: json['address_line2'],
      city: json['city'],
      state: json['state'],
      pincode: json['pincode'],
      latitude: json['latitude'] != null ? double.tryParse(json['latitude'].toString()) : null,
      longitude: json['longitude'] != null ? double.tryParse(json['longitude'].toString()) : null,
      contactNumber: json['contact_number'],
    );
  }
}

class Schedule {
  final String id;
  final String outletId;
  final DateTime scheduleDate;
  final bool isOpen;
  final String? openingTime;
  final String? closingTime;

  Schedule({
    required this.id,
    required this.outletId,
    required this.scheduleDate,
    required this.isOpen,
    this.openingTime,
    this.closingTime,
  });

  factory Schedule.fromJson(Map<String, dynamic> json) {
    return Schedule(
      id: json['id'],
      outletId: json['outlet_id'],
      scheduleDate: DateTime.parse(json['schedule_date']),
      isOpen: json['is_open'] ?? true,
      openingTime: json['opening_time'],
      closingTime: json['closing_time'],
    );
  }
}
