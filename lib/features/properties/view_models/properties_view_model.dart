import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../repositories/property_repository.dart';

final propertiesProvider = FutureProvider<Map<String, dynamic>>((ref) {
  return ref.watch(propertyRepositoryProvider).getProperties();
});
