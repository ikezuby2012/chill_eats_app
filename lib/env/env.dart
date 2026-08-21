// lib/env/env.dart
import 'package:envied/envied.dart';

part 'env.g.dart'; // This will be the generated file

@Envied(path: '.env')
abstract class Env {
  @EnviedField(varName: 'GOOGLE_MAPS_API_KEY', obfuscate: true)
  // Use 'static final' for obfuscated values
  static final String googleMapsApiKey = _Env.googleMapsApiKey;
}