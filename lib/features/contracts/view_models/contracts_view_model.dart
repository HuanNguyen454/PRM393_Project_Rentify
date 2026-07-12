import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/contract_models.dart';
import '../repositories/contract_repository.dart';

class ContractListQuery {
  const ContractListQuery({
    this.propertyId,
    this.filter = ContractStatusFilter.active,
  });

  final int? propertyId;
  final ContractStatusFilter filter;

  ContractListQuery copyWith({
    int? propertyId,
    bool clearPropertyId = false,
    ContractStatusFilter? filter,
  }) {
    return ContractListQuery(
      propertyId: clearPropertyId ? null : (propertyId ?? this.propertyId),
      filter: filter ?? this.filter,
    );
  }

  String? get apiStatus => switch (filter) {
    ContractStatusFilter.active => 'active',
    ContractStatusFilter.expired => 'expired',
    ContractStatusFilter.cancelled => 'cancelled',
    ContractStatusFilter.all => 'all',
    ContractStatusFilter.expiring => null,
  };

  bool get expiringOnly => filter == ContractStatusFilter.expiring;
}

class ContractListQueryNotifier extends Notifier<ContractListQuery> {
  @override
  ContractListQuery build() => const ContractListQuery();

  void setFilter(ContractStatusFilter filter) {
    state = state.copyWith(filter: filter);
  }

  void setPropertyId(int? propertyId) {
    state = state.copyWith(
      propertyId: propertyId,
      clearPropertyId: propertyId == null,
    );
  }
}

final contractListQueryProvider =
    NotifierProvider<ContractListQueryNotifier, ContractListQuery>(
      ContractListQueryNotifier.new,
    );

final contractsProvider = FutureProvider<List<ContractListItem>>((ref) {
  final query = ref.watch(contractListQueryProvider);
  return ref
      .watch(contractRepositoryProvider)
      .getContracts(
        propertyId: query.propertyId,
        status: query.apiStatus,
        expiringOnly: query.expiringOnly,
      );
});

class ContractHistoryQuery {
  const ContractHistoryQuery({this.propertyId, this.roomId, this.tenantId});

  final int? propertyId;
  final int? roomId;
  final int? tenantId;

  @override
  bool operator ==(Object other) {
    return other is ContractHistoryQuery &&
        other.propertyId == propertyId &&
        other.roomId == roomId &&
        other.tenantId == tenantId;
  }

  @override
  int get hashCode => Object.hash(propertyId, roomId, tenantId);
}

final contractHistoryProvider =
    FutureProvider.family<List<ContractListItem>, ContractHistoryQuery>((
      ref,
      query,
    ) {
      return ref
          .watch(contractRepositoryProvider)
          .getHistory(
            propertyId: query.propertyId,
            roomId: query.roomId,
            tenantId: query.tenantId,
          );
    });

final contractDetailProvider = FutureProvider.family<ContractDetail, int>((
  ref,
  id,
) {
  return ref.watch(contractRepositoryProvider).getDetail(id);
});
