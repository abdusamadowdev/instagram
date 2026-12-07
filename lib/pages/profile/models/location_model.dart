import 'package:team3/shared/helpers/json_reader.dart';

/// Схемаи Swagger: city, state, zipCode, country (+ locationId).
class LocationModel {
  LocationModel({
    required this.id,
    required this.city,
    required this.state,
    required this.zipCode,
    required this.country,
  });

  final int id;
  final String city;
  final String state;
  final String zipCode;
  final String country;

  String get label => [city, country].where((s) => s.isNotEmpty).join(', ');

  factory LocationModel.fromJson(Map<String, dynamic> json) => LocationModel(
    id: JsonReader.integer(json, const ['locationId', 'id']),
    city: JsonReader.string(json, const ['city']),
    state: JsonReader.string(json, const ['state']),
    zipCode: JsonReader.string(json, const ['zipCode']),
    country: JsonReader.string(json, const ['country']),
  );
}
