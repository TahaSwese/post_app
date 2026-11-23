import 'package:flutter_secure_storage/flutter_secure_storage.dart';

const IOSOptions _defaultIOSOptions = IOSOptions(
  accessibility: KeychainAccessibility.first_unlock_this_device,
);

const AndroidOptions _defaultAndroidOptions = AndroidOptions();

final FlutterSecureStorage appSecureStorage = const FlutterSecureStorage(
  iOptions: _defaultIOSOptions,
  aOptions: _defaultAndroidOptions,
);
