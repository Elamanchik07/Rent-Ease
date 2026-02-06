class Property {
  final String id;
  final String title;
  final String description;
  final String type;
  final num price;
  final String city; // Renamed from location
  final String address;
  final List<String> images;
  final String ownerId;
  final String status;
  final int? rooms;
  final int? area;
  final List<String> amenities;
  final String? district;
  final String? currency;
  final String? rentalType;
  final int? floor;
  final int? totalFloors;
  final bool? isFurnished;
  final bool? petsAllowed;
  final Map<String, dynamic>? ownerData; // Store populated owner data
  final Map<String, double>? coordinates;

  String get location => city; // Alias for backward compatibility

  Property({
    required this.id,
    required this.title,
    required this.description,
    required this.type,
    required this.price,
    required this.city, // Renamed
    required this.address,
    required this.images,
    required this.ownerId,
    required this.status,
    this.rooms,
    this.area,
    this.amenities = const [],
    this.district,
    this.currency,
    this.rentalType,
    this.floor,
    this.totalFloors,
    this.isFurnished,
    this.petsAllowed,
    this.ownerData,
    this.coordinates,
  });

  factory Property.fromJson(Map<String, dynamic> json) {
    return Property(
      id: json['_id'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      type: json['type'] ?? 'apartment',
      price: json['price'] ?? 0,
      city: json['city'] ?? '', // Renamed
      address: json['address'] ?? '',
      images: List<String>.from(json['images'] ?? []),
      ownerId: json['ownerId'] is Map ? json['ownerId']['_id'] : (json['ownerId'] ?? ''),
      status: json['status'] ?? 'active',
      rooms: json['rooms'],
      area: json['area'],
      amenities: List<String>.from(json['amenities'] ?? []),
      district: json['district'],
      currency: json['currency'],
      rentalType: json['rentalType'],
      floor: json['floor'],
      totalFloors: json['totalFloors'],
      isFurnished: json['isFurnished'],
      petsAllowed: json['petsAllowed'],
      ownerData: json['ownerId'] is Map ? json['ownerId'] : null,
      coordinates: json['coordinates'] != null
          ? {
              'lat': (json['coordinates']['lat'] as num).toDouble(),
              'lng': (json['coordinates']['lng'] as num).toDouble(),
            }
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'description': description,
      'type': type,
      'price': price,
      'city': city, // Renamed
      'address': address,
      'images': images,
      'rooms': rooms,
      'area': area,
      'amenities': amenities,
      'district': district,
      'currency': currency,
      'rentalType': rentalType,
      'floor': floor,
      'totalFloors': totalFloors,
      'isFurnished': isFurnished,
      'petsAllowed': petsAllowed,
      'ownerId': ownerData ?? ownerId, // Use ownerData if available for full export, or just ID
    };
  }
}
