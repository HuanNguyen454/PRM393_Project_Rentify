import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../shared/widgets/app_empty_state.dart';
import '../models/maintenance_models.dart';
import '../view_models/maintenance_view_model.dart';
import '../widgets/maintenance_list_card.dart';

class MaintenanceScreen extends ConsumerStatefulWidget {
  const MaintenanceScreen({super.key});

  @override
  ConsumerState<MaintenanceScreen> createState() =>
      _MaintenanceScreenState();
}

class _MaintenanceScreenState
    extends ConsumerState<MaintenanceScreen> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();

    final keyword = ref.read(maintenanceListQueryProvider).keyword;

    _searchController = TextEditingController(text: keyword);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final requestsAsync = ref.watch(maintenanceRequestsProvider);
    final query = ref.watch(maintenanceListQueryProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Yêu cầu sửa chữa'),
        actions: [
          IconButton(
            tooltip: 'Tạo yêu cầu',
            onPressed: () async {
              final created = await context.push<bool>(
                '/app/maintenance/create',
              );

              if (created == true) {
                ref.invalidate(maintenanceRequestsProvider);
              }
            },
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await ref.refresh(maintenanceRequestsProvider.future);
        },
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: TextField(
                  controller: _searchController,
                  onChanged: ref
                      .read(maintenanceListQueryProvider.notifier)
                      .setKeyword,
                  decoration: InputDecoration(
                    hintText: 'Tìm theo mã, tiêu đề, phòng...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: query.keyword.isEmpty
                        ? null
                        : IconButton(
                      onPressed: () {
                        _searchController.clear();

                        ref
                            .read(
                          maintenanceListQueryProvider.notifier,
                        )
                            .setKeyword('');
                      },
                      icon: const Icon(Icons.clear),
                    ),
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: _FilterSection(query: query),
            ),
            requestsAsync.when(
              loading: () => const SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: CircularProgressIndicator(),
                ),
              ),
              error: (error, stackTrace) => SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.error_outline,
                          size: 48,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Không thể tải danh sách.\n$error',
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        FilledButton.icon(
                          onPressed: () {
                            ref.invalidate(maintenanceRequestsProvider);
                          },
                          icon: const Icon(Icons.refresh),
                          label: const Text('Thử lại'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              data: (requests) {
                if (requests.isEmpty) {
                  return const SliverFillRemaining(
                    hasScrollBody: false,
                    child: AppEmptyState(
                      icon: Icons.home_repair_service_outlined,
                      title: 'Không có yêu cầu sửa chữa',
                      message:
                      'Không tìm thấy yêu cầu phù hợp với bộ lọc hiện tại.',
                    ),
                  );
                }

                return SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  sliver: SliverList.builder(
                    itemCount: requests.length,
                    itemBuilder: (context, index) {
                      final request = requests[index];

                      return MaintenanceListCard(
                        request: request,
                        onTap: () {
                          context.push(
                            '/app/maintenance/${request.id}',
                          );
                        },
                      );
                    },
                  ),
                );
              },
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final created = await context.push<bool>(
            '/app/maintenance/create',
          );

          if (created == true) {
            ref.invalidate(maintenanceRequestsProvider);
          }
        },
        icon: const Icon(Icons.add),
        label: const Text('Tạo yêu cầu'),
      ),
    );
  }
}

class _FilterSection extends ConsumerWidget {
  const _FilterSection({
    required this.query,
  });

  final MaintenanceListQuery query;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(
      maintenanceListQueryProvider.notifier,
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: Column(
        children: [
          DropdownButtonFormField<MaintenanceStatus?>(
            initialValue: query.status,
            decoration: const InputDecoration(
              labelText: 'Trạng thái',
              prefixIcon: Icon(Icons.flag_outlined),
            ),
            items: [
              const DropdownMenuItem<MaintenanceStatus?>(
                value: null,
                child: Text('Tất cả trạng thái'),
              ),
              ...MaintenanceStatus.values.map(
                    (status) => DropdownMenuItem<MaintenanceStatus?>(
                  value: status,
                  child: Text(status.label),
                ),
              ),
            ],
            onChanged: notifier.setStatus,
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<MaintenancePriority?>(
            initialValue: query.priority,
            decoration: const InputDecoration(
              labelText: 'Mức độ ưu tiên',
              prefixIcon: Icon(Icons.priority_high),
            ),
            items: [
              const DropdownMenuItem<MaintenancePriority?>(
                value: null,
                child: Text('Tất cả mức độ'),
              ),
              ...MaintenancePriority.values.map(
                    (priority) =>
                    DropdownMenuItem<MaintenancePriority?>(
                      value: priority,
                      child: Text(priority.label),
                    ),
              ),
            ],
            onChanged: notifier.setPriority,
          ),
          if (query.keyword.isNotEmpty ||
              query.status != null ||
              query.priority != null) ...[
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: notifier.clearFilters,
                icon: const Icon(Icons.filter_alt_off),
                label: const Text('Xóa bộ lọc'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}