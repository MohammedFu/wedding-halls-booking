import 'package:core/models/marketplace/catalog_models.dart';
import 'package:core/models/marketplace/enums.dart';
import 'package:mongo_dart/mongo_dart.dart';

import '../utils/extensions.dart';

abstract class CatalogRepository {
  Future<CatalogSearchResponse> listServices({
    ServiceCategory? category,
    String? city,
    bool? instantBookable,
  });

  Future<ServiceItem?> getService(String id);

  Future<bool> toggleFavorite({
    required String userEmail,
    required String serviceId,
  });
}

class MongoCatalogRepository implements CatalogRepository {
  const MongoCatalogRepository({required this.mongoDb});

  final Db mongoDb;

  @override
  Future<CatalogSearchResponse> listServices({
    ServiceCategory? category,
    String? city,
    bool? instantBookable,
  }) async {
    await _ensureSeedData();
    final rawServices = await mongoDb.servicesCollection.find().toList();
    final rawProviders =
        await mongoDb.providerProfilesCollection.find().toList();
    final providersById = {
      for (final raw in rawProviders)
        _stringId(raw['_id']): ProviderProfile.fromJson(
          Map<String, dynamic>.from(raw),
        ),
    };

    final items = rawServices
        .map(
          (raw) =>
              _serviceFromRaw(Map<String, dynamic>.from(raw), providersById),
        )
        .whereType<ServiceItem>()
        .where((service) {
      final categoryMatches = category == null || service.category == category;
      final cityMatches = city == null ||
          city.isEmpty ||
          service.city.toLowerCase() == city.toLowerCase();
      final instantMatches =
          instantBookable == null || service.instantBookable == instantBookable;
      return service.active && categoryMatches && cityMatches && instantMatches;
    }).toList()
      ..sort((a, b) => b.rating.compareTo(a.rating));

    return CatalogSearchResponse(
      items: items,
      total: items.length,
      availableCities: items.map((e) => e.city).toSet().toList()..sort(),
      availableTags: items.expand((e) => e.tags).toSet().toList()..sort(),
    );
  }

  @override
  Future<ServiceItem?> getService(String id) async {
    await _ensureSeedData();
    final rawService =
        await mongoDb.servicesCollection.findOne(where.eq('_id', id));
    if (rawService == null) return null;
    final rawProvider = await mongoDb.providerProfilesCollection.findOne(
      where.eq('_id', rawService['providerId']),
    );
    if (rawProvider == null) return null;
    return _serviceFromRaw(
      Map<String, dynamic>.from(rawService),
      {
        _stringId(rawProvider['_id']): ProviderProfile.fromJson(
          Map<String, dynamic>.from(rawProvider),
        ),
      },
    );
  }

  String _stringId(Object? rawId) {
    return rawId is ObjectId ? rawId.oid : rawId! as String;
  }

  @override
  Future<bool> toggleFavorite({
    required String userEmail,
    required String serviceId,
  }) async {
    final existing = await mongoDb.favoritesCollection.findOne(
      where
          .eq('userEmail', userEmail)
          .eq('targetType', FavoriteTargetType.service.name)
          .eq('targetId', serviceId),
    );
    if (existing != null) {
      final result = await mongoDb.favoritesCollection.deleteOne(
        where.id(existing['_id'] as ObjectId),
      );
      return result.isSuccess;
    }

    final result = await mongoDb.favoritesCollection.insertOne({
      '_id': ObjectId(),
      'userEmail': userEmail,
      'targetType': FavoriteTargetType.service.name,
      'targetId': serviceId,
      'createdAt': DateTime.now().toUtc().toIso8601String(),
    });
    return result.isSuccess;
  }

  ServiceItem? _serviceFromRaw(
    Map<String, dynamic> raw,
    Map<String, ProviderProfile> providersById,
  ) {
    final provider = providersById[raw['providerId']];
    if (provider == null) return null;
    return ServiceItem.fromJson({
      ...raw,
      'provider': provider.toJson(),
    });
  }

  Future<void> _ensureSeedData() async {
    final hasServices = await mongoDb.servicesCollection.findOne() != null;
    if (hasServices) return;

    const providers = [
      ProviderProfile(
        id: 'provider-rose',
        userEmail: 'rose@example.com',
        businessName: 'Rose Palace Venues',
        description: 'Premium wedding halls with floral staging packages.',
        city: 'Sanaa',
        coverageAreas: ['Sanaa', 'Aden'],
        rating: 4.9,
        reviewCount: 128,
        verified: true,
        responseTimeHours: 2,
      ),
      ProviderProfile(
        id: 'provider-noor',
        userEmail: 'noor@example.com',
        businessName: 'Noor Lens Studio',
        description: 'Photography and cinematic coverage for modern weddings.',
        city: 'Aden',
        coverageAreas: ['Aden', 'Taiz'],
        rating: 4.8,
        reviewCount: 94,
        verified: true,
        responseTimeHours: 3,
      ),
      ProviderProfile(
        id: 'provider-dream',
        userEmail: 'dream@example.com',
        businessName: 'Dream Ride Collection',
        description: 'Luxury wedding cars with chauffeur and decor upgrades.',
        city: 'Aden',
        coverageAreas: ['Aden', 'Sanaa'],
        rating: 4.7,
        reviewCount: 67,
        verified: true,
        responseTimeHours: 4,
      ),
      ProviderProfile(
        id: 'provider-sada',
        userEmail: 'sada@example.com',
        businessName: 'Sada Entertainers',
        description: 'Live singers, traditional performers, and stage hosts.',
        city: 'Sanaa',
        coverageAreas: ['Sanaa'],
        rating: 4.6,
        reviewCount: 51,
        verified: false,
        responseTimeHours: 6,
      ),
    ];
    await mongoDb.providerProfilesCollection.insertAll(
      providers.map((e) => {'_id': e.id, ...e.toJson()}..remove('id')).toList(),
    );

    const services = [
      {
        '_id': 'service-hall-1',
        'providerId': 'provider-rose',
        'category': 'hall',
        'title': 'Rose Grand Hall',
        'description':
            'A 400-guest ballroom with staging, valet access, '
            'and bridal suite.',
        'city': 'Sanaa',
        'location': 'Hadda Street',
        'imageUrl':
            'https://images.unsplash.com/photo-1519167758481-83f550bb49b3'
                '?auto=format&fit=crop&w=900&q=80',
        'tags': ['floral', 'luxury', 'indoor'],
        'themes': ['Royal', 'Classic'],
        'active': true,
        'instantBookable': true,
        'rating': 4.9,
        'reviewCount': 128,
        'pricingRule': {
          'basePrice': 2200.0,
          'depositPercentage': 0.3,
          'weekendMultiplier': 1.15,
          'overtimeHourlyRate': 120.0,
          'currency': 'USD',
        },
        'bookingRules': {
          'mode': 'instant',
          'slotMinutes': 120,
          'minLeadHours': 48,
          'maxBookingsPerSlot': 1,
          'allowOvertime': true,
        },
        'packages': [
          {
            'id': 'pkg-hall-classic',
            'name': 'Classic Hall',
            'description': 'Venue with lighting and standard decor.',
            'basePrice': 2200.0,
            'durationHours': 6,
            'guestCapacity': 400,
            'inclusions': ['Lighting', 'Bridal room', 'Reception seating'],
          },
        ],
      },
      {
        '_id': 'service-photo-1',
        'providerId': 'provider-noor',
        'category': 'photographer',
        'title': 'Noor Signature Coverage',
        'description':
            'Two shooters, edited album, teaser reel, and same-day highlights.',
        'city': 'Aden',
        'location': 'Khormaksar',
        'imageUrl':
            'https://images.unsplash.com/photo-1520854221256-17451cc331bf'
                '?auto=format&fit=crop&w=900&q=80',
        'tags': ['cinematic', 'photo', 'video'],
        'themes': ['Modern', 'Editorial'],
        'active': true,
        'instantBookable': false,
        'rating': 4.8,
        'reviewCount': 94,
        'pricingRule': {
          'basePrice': 900.0,
          'depositPercentage': 0.25,
          'weekendMultiplier': 1.1,
          'overtimeHourlyRate': 80.0,
          'currency': 'USD',
        },
        'bookingRules': {
          'mode': 'approvalRequired',
          'slotMinutes': 60,
          'minLeadHours': 24,
          'maxBookingsPerSlot': 1,
          'allowOvertime': true,
        },
        'packages': [
          {
            'id': 'pkg-photo-signature',
            'name': 'Signature',
            'description': 'Full event coverage with album and reel.',
            'basePrice': 900.0,
            'durationHours': 8,
            'guestCapacity': null,
            'inclusions': ['2 photographers', '1 videographer', 'Album'],
          },
        ],
      },
      {
        '_id': 'service-car-1',
        'providerId': 'provider-dream',
        'category': 'car',
        'title': 'Pearl White Sedan',
        'description':
            'Luxury sedan with chauffeur, ribbons, and hourly standby.',
        'city': 'Aden',
        'location': 'Al Mansoura',
        'imageUrl':
            'https://images.unsplash.com/photo-1503376780353-7e6692767b70'
                '?auto=format&fit=crop&w=900&q=80',
        'tags': ['luxury', 'chauffeur', 'sedan'],
        'themes': ['Classic'],
        'active': true,
        'instantBookable': true,
        'rating': 4.7,
        'reviewCount': 67,
        'pricingRule': {
          'basePrice': 350.0,
          'depositPercentage': 0.4,
          'weekendMultiplier': 1.1,
          'overtimeHourlyRate': 45.0,
          'currency': 'USD',
        },
        'bookingRules': {
          'mode': 'instant',
          'slotMinutes': 60,
          'minLeadHours': 12,
          'maxBookingsPerSlot': 1,
          'allowOvertime': true,
        },
        'packages': [
          {
            'id': 'pkg-car-standard',
            'name': 'Standard Ride',
            'description': '4-hour service with decor kit.',
            'basePrice': 350.0,
            'durationHours': 4,
            'guestCapacity': 4,
            'inclusions': ['Chauffeur', 'Ribbons', 'Water service'],
          },
        ],
      },
      {
        '_id': 'service-ent-1',
        'providerId': 'provider-sada',
        'category': 'entertainer',
        'title': 'Sada Live Ensemble',
        'description':
            'Traditional welcome act with singer and percussion team.',
        'city': 'Sanaa',
        'location': 'Al Zubairi',
        'imageUrl':
            'https://images.unsplash.com/photo-1501386761578-eac5c94b800a'
                '?auto=format&fit=crop&w=900&q=80',
        'tags': ['live', 'traditional', 'stage'],
        'themes': ['Traditional', 'Celebration'],
        'active': true,
        'instantBookable': false,
        'rating': 4.6,
        'reviewCount': 51,
        'pricingRule': {
          'basePrice': 500.0,
          'depositPercentage': 0.35,
          'weekendMultiplier': 1.05,
          'overtimeHourlyRate': 70.0,
          'currency': 'USD',
        },
        'bookingRules': {
          'mode': 'approvalRequired',
          'slotMinutes': 60,
          'minLeadHours': 24,
          'maxBookingsPerSlot': 1,
          'allowOvertime': false,
        },
        'packages': [
          {
            'id': 'pkg-ent-live',
            'name': 'Live Ensemble',
            'description': '3-hour performance with stage arrival setup.',
            'basePrice': 500.0,
            'durationHours': 3,
            'guestCapacity': null,
            'inclusions': ['Singer', 'Percussion', 'MC intro'],
          },
        ],
      },
    ];
    await mongoDb.servicesCollection.insertAll(services);
  }
}
