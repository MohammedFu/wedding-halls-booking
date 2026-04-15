import 'enums.dart';

class ProviderProfile {
  const ProviderProfile({
    required this.id,
    required this.userEmail,
    required this.businessName,
    required this.description,
    required this.city,
    required this.coverageAreas,
    required this.rating,
    required this.reviewCount,
    required this.verified,
    required this.responseTimeHours,
  });

  factory ProviderProfile.fromJson(Map<String, dynamic> json) {
    return ProviderProfile(
      id: '${json['id'] ?? json['_id']}',
      userEmail: json['userEmail'] as String,
      businessName: json['businessName'] as String,
      description: json['description'] as String,
      city: json['city'] as String,
      coverageAreas: (json['coverageAreas'] as List<dynamic>).cast<String>(),
      rating: (json['rating'] as num).toDouble(),
      reviewCount: json['reviewCount'] as int,
      verified: json['verified'] as bool,
      responseTimeHours: json['responseTimeHours'] as int,
    );
  }

  final String id;
  final String userEmail;
  final String businessName;
  final String description;
  final String city;
  final List<String> coverageAreas;
  final double rating;
  final int reviewCount;
  final bool verified;
  final int responseTimeHours;

  Map<String, dynamic> toJson() => {
        'id': id,
        'userEmail': userEmail,
        'businessName': businessName,
        'description': description,
        'city': city,
        'coverageAreas': coverageAreas,
        'rating': rating,
        'reviewCount': reviewCount,
        'verified': verified,
        'responseTimeHours': responseTimeHours,
      };
}

class ServicePackage {
  const ServicePackage({
    required this.id,
    required this.name,
    required this.description,
    required this.basePrice,
    required this.durationHours,
    required this.guestCapacity,
    required this.inclusions,
  });

  factory ServicePackage.fromJson(Map<String, dynamic> json) {
    return ServicePackage(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      basePrice: (json['basePrice'] as num).toDouble(),
      durationHours: json['durationHours'] as int,
      guestCapacity: json['guestCapacity'] as int?,
      inclusions: (json['inclusions'] as List<dynamic>).cast<String>(),
    );
  }

  final String id;
  final String name;
  final String description;
  final double basePrice;
  final int durationHours;
  final int? guestCapacity;
  final List<String> inclusions;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'basePrice': basePrice,
        'durationHours': durationHours,
        'guestCapacity': guestCapacity,
        'inclusions': inclusions,
      };
}

class PricingRule {
  const PricingRule({
    required this.basePrice,
    required this.depositPercentage,
    required this.weekendMultiplier,
    required this.overtimeHourlyRate,
    required this.currency,
  });

  factory PricingRule.fromJson(Map<String, dynamic> json) {
    return PricingRule(
      basePrice: (json['basePrice'] as num).toDouble(),
      depositPercentage: (json['depositPercentage'] as num).toDouble(),
      weekendMultiplier: (json['weekendMultiplier'] as num).toDouble(),
      overtimeHourlyRate: (json['overtimeHourlyRate'] as num).toDouble(),
      currency: json['currency'] as String,
    );
  }

  final double basePrice;
  final double depositPercentage;
  final double weekendMultiplier;
  final double overtimeHourlyRate;
  final String currency;

  Map<String, dynamic> toJson() => {
        'basePrice': basePrice,
        'depositPercentage': depositPercentage,
        'weekendMultiplier': weekendMultiplier,
        'overtimeHourlyRate': overtimeHourlyRate,
        'currency': currency,
      };
}

class BookingRules {
  const BookingRules({
    required this.mode,
    required this.slotMinutes,
    required this.minLeadHours,
    required this.maxBookingsPerSlot,
    required this.allowOvertime,
  });

  factory BookingRules.fromJson(Map<String, dynamic> json) {
    return BookingRules(
      mode:
          BookingMode.values.firstWhere((value) => value.name == json['mode']),
      slotMinutes: json['slotMinutes'] as int,
      minLeadHours: json['minLeadHours'] as int,
      maxBookingsPerSlot: json['maxBookingsPerSlot'] as int,
      allowOvertime: json['allowOvertime'] as bool,
    );
  }

  final BookingMode mode;
  final int slotMinutes;
  final int minLeadHours;
  final int maxBookingsPerSlot;
  final bool allowOvertime;

  Map<String, dynamic> toJson() => {
        'mode': mode.name,
        'slotMinutes': slotMinutes,
        'minLeadHours': minLeadHours,
        'maxBookingsPerSlot': maxBookingsPerSlot,
        'allowOvertime': allowOvertime,
      };
}

class ServiceItem {
  const ServiceItem({
    required this.id,
    required this.providerId,
    required this.category,
    required this.title,
    required this.description,
    required this.city,
    required this.location,
    required this.imageUrl,
    required this.tags,
    required this.themes,
    required this.active,
    required this.instantBookable,
    required this.rating,
    required this.reviewCount,
    required this.pricingRule,
    required this.bookingRules,
    required this.packages,
    required this.provider,
  });

  factory ServiceItem.fromJson(Map<String, dynamic> json) {
    return ServiceItem(
      id: json['id'] as String? ?? json['_id'] as String,
      providerId: json['providerId'] as String,
      category: ServiceCategory.values.firstWhere(
        (value) => value.name == json['category'],
      ),
      title: json['title'] as String,
      description: json['description'] as String,
      city: json['city'] as String,
      location: json['location'] as String,
      imageUrl: json['imageUrl'] as String,
      tags: (json['tags'] as List<dynamic>).cast<String>(),
      themes: (json['themes'] as List<dynamic>).cast<String>(),
      active: json['active'] as bool,
      instantBookable: json['instantBookable'] as bool,
      rating: (json['rating'] as num).toDouble(),
      reviewCount: json['reviewCount'] as int,
      pricingRule: PricingRule.fromJson(
        Map<String, dynamic>.from(json['pricingRule'] as Map),
      ),
      bookingRules: BookingRules.fromJson(
        Map<String, dynamic>.from(json['bookingRules'] as Map),
      ),
      packages: (json['packages'] as List<dynamic>)
          .map((item) =>
              ServicePackage.fromJson(Map<String, dynamic>.from(item as Map)))
          .toList(),
      provider: ProviderProfile.fromJson(
        Map<String, dynamic>.from(json['provider'] as Map),
      ),
    );
  }

  final String id;
  final String providerId;
  final ServiceCategory category;
  final String title;
  final String description;
  final String city;
  final String location;
  final String imageUrl;
  final List<String> tags;
  final List<String> themes;
  final bool active;
  final bool instantBookable;
  final double rating;
  final int reviewCount;
  final PricingRule pricingRule;
  final BookingRules bookingRules;
  final List<ServicePackage> packages;
  final ProviderProfile provider;

  Map<String, dynamic> toJson() => {
        'id': id,
        'providerId': providerId,
        'category': category.name,
        'title': title,
        'description': description,
        'city': city,
        'location': location,
        'imageUrl': imageUrl,
        'tags': tags,
        'themes': themes,
        'active': active,
        'instantBookable': instantBookable,
        'rating': rating,
        'reviewCount': reviewCount,
        'pricingRule': pricingRule.toJson(),
        'bookingRules': bookingRules.toJson(),
        'packages': packages.map((item) => item.toJson()).toList(),
        'provider': provider.toJson(),
      };
}

class CatalogSearchResponse {
  const CatalogSearchResponse({
    required this.items,
    required this.total,
    required this.availableCities,
    required this.availableTags,
  });

  factory CatalogSearchResponse.fromJson(Map<String, dynamic> json) {
    return CatalogSearchResponse(
      items: (json['items'] as List<dynamic>)
          .map((item) =>
              ServiceItem.fromJson(Map<String, dynamic>.from(item as Map)))
          .toList(),
      total: json['total'] as int,
      availableCities:
          (json['availableCities'] as List<dynamic>).cast<String>(),
      availableTags: (json['availableTags'] as List<dynamic>).cast<String>(),
    );
  }

  final List<ServiceItem> items;
  final int total;
  final List<String> availableCities;
  final List<String> availableTags;

  Map<String, dynamic> toJson() => {
        'items': items.map((item) => item.toJson()).toList(),
        'total': total,
        'availableCities': availableCities,
        'availableTags': availableTags,
      };
}

class ProviderRegistrationRequest {
  const ProviderRegistrationRequest({
    required this.businessName,
    required this.description,
    required this.city,
    required this.coverageAreas,
    this.responseTimeHours = 4,
  });

  factory ProviderRegistrationRequest.fromJson(Map<String, dynamic> json) {
    return ProviderRegistrationRequest(
      businessName: json['businessName'] as String,
      description: json['description'] as String,
      city: json['city'] as String,
      coverageAreas: (json['coverageAreas'] as List<dynamic>).cast<String>(),
      responseTimeHours: json['responseTimeHours'] as int? ?? 4,
    );
  }

  final String businessName;
  final String description;
  final String city;
  final List<String> coverageAreas;
  final int responseTimeHours;

  Map<String, dynamic> toJson() => {
        'businessName': businessName,
        'description': description,
        'city': city,
        'coverageAreas': coverageAreas,
        'responseTimeHours': responseTimeHours,
      };
}

class ProviderServiceUpsertRequest {
  const ProviderServiceUpsertRequest({
    required this.category,
    required this.title,
    required this.description,
    required this.city,
    required this.location,
    required this.imageUrl,
    required this.tags,
    required this.themes,
    required this.basePrice,
    required this.depositPercentage,
    required this.weekendMultiplier,
    required this.overtimeHourlyRate,
    required this.currency,
    required this.packageName,
    required this.packageDescription,
    required this.durationHours,
    required this.guestCapacity,
    required this.inclusions,
    required this.slotMinutes,
    required this.minLeadHours,
    required this.maxBookingsPerSlot,
    required this.allowOvertime,
    required this.instantBookable,
    this.active = true,
  });

  factory ProviderServiceUpsertRequest.fromJson(Map<String, dynamic> json) {
    return ProviderServiceUpsertRequest(
      category: ServiceCategory.values.firstWhere(
        (value) => value.name == json['category'],
      ),
      title: json['title'] as String,
      description: json['description'] as String,
      city: json['city'] as String,
      location: json['location'] as String,
      imageUrl: json['imageUrl'] as String,
      tags: (json['tags'] as List<dynamic>).cast<String>(),
      themes: (json['themes'] as List<dynamic>).cast<String>(),
      basePrice: (json['basePrice'] as num).toDouble(),
      depositPercentage: (json['depositPercentage'] as num).toDouble(),
      weekendMultiplier: (json['weekendMultiplier'] as num).toDouble(),
      overtimeHourlyRate: (json['overtimeHourlyRate'] as num).toDouble(),
      currency: json['currency'] as String? ?? 'USD',
      packageName: json['packageName'] as String,
      packageDescription: json['packageDescription'] as String,
      durationHours: json['durationHours'] as int,
      guestCapacity: json['guestCapacity'] as int?,
      inclusions: (json['inclusions'] as List<dynamic>).cast<String>(),
      slotMinutes: json['slotMinutes'] as int,
      minLeadHours: json['minLeadHours'] as int,
      maxBookingsPerSlot: json['maxBookingsPerSlot'] as int,
      allowOvertime: json['allowOvertime'] as bool,
      instantBookable: json['instantBookable'] as bool,
      active: json['active'] as bool? ?? true,
    );
  }

  final ServiceCategory category;
  final String title;
  final String description;
  final String city;
  final String location;
  final String imageUrl;
  final List<String> tags;
  final List<String> themes;
  final double basePrice;
  final double depositPercentage;
  final double weekendMultiplier;
  final double overtimeHourlyRate;
  final String currency;
  final String packageName;
  final String packageDescription;
  final int durationHours;
  final int? guestCapacity;
  final List<String> inclusions;
  final int slotMinutes;
  final int minLeadHours;
  final int maxBookingsPerSlot;
  final bool allowOvertime;
  final bool instantBookable;
  final bool active;

  Map<String, dynamic> toJson() => {
        'category': category.name,
        'title': title,
        'description': description,
        'city': city,
        'location': location,
        'imageUrl': imageUrl,
        'tags': tags,
        'themes': themes,
        'basePrice': basePrice,
        'depositPercentage': depositPercentage,
        'weekendMultiplier': weekendMultiplier,
        'overtimeHourlyRate': overtimeHourlyRate,
        'currency': currency,
        'packageName': packageName,
        'packageDescription': packageDescription,
        'durationHours': durationHours,
        'guestCapacity': guestCapacity,
        'inclusions': inclusions,
        'slotMinutes': slotMinutes,
        'minLeadHours': minLeadHours,
        'maxBookingsPerSlot': maxBookingsPerSlot,
        'allowOvertime': allowOvertime,
        'instantBookable': instantBookable,
        'active': active,
      };
}

class ProviderServicesResponse {
  const ProviderServicesResponse({required this.items});

  factory ProviderServicesResponse.fromJson(Map<String, dynamic> json) {
    return ProviderServicesResponse(
      items: (json['items'] as List<dynamic>)
          .map((item) =>
              ServiceItem.fromJson(Map<String, dynamic>.from(item as Map)))
          .toList(),
    );
  }

  final List<ServiceItem> items;

  Map<String, dynamic> toJson() => {
        'items': items.map((item) => item.toJson()).toList(),
      };
}
