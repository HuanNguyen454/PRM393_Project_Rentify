import 'package:flutter/material.dart';

import '../../../shared/widgets/status_badge.dart';
import '../models/contract_models.dart';

class ContractListCard extends StatelessWidget {
  const ContractListCard({
    super.key,
    required this.item,
    required this.onOpen,
    this.onRenew,
  });

  final ContractListItem item;
  final VoidCallback onOpen;
  final VoidCallback? onRenew;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tone = ContractStatusLabels.tone(item.status);

    return Card(
      child: InkWell(
        onTap: onOpen,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${item.roomName} · ${item.propertyName}',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          item.tenantName,
                          style: theme.textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  StatusBadge(
                    label: item.statusLabel,
                    color: Color(tone.colorValue),
                  ),
                  if (item.isActive)
                    StatusBadge(
                      label: item.remainingLabel,
                      icon: Icons.schedule_outlined,
                      color: item.daysRemaining <= 30
                          ? const Color(0xFFF59E0B)
                          : const Color(0xFF0EA5E9),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                '${formatContractDate(item.startDate)} - ${formatContractDate(item.endDate)}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              if (onRenew != null) ...[
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerRight,
                  child: FilledButton.tonalIcon(
                    onPressed: onRenew,
                    icon: const Icon(Icons.autorenew, size: 18),
                    label: const Text('Gia hạn'),
                    style: FilledButton.styleFrom(
                      foregroundColor: const Color(0xFFB45309),
                      backgroundColor: const Color(0xFFFFF7ED),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
