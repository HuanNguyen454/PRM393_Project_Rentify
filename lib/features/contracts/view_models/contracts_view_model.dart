import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../repositories/contract_repository.dart';

final contractsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) {
  return ref.watch(contractRepositoryProvider).getContracts();
});
