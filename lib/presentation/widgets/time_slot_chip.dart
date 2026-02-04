import 'package:flutter/material.dart';
import '../../core/themes/app_colors.dart';
import '../../core/utils/extensions.dart';
import '../../domain/entities/time_slot.dart';

/// Time slot chip widget with availability status
class TimeSlotChip extends StatelessWidget {
  const TimeSlotChip({
    super.key,
    required this.slot,
    required this.isSelected,
    required this.onTap,
  });

  final TimeSlot slot;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final isBookable = slot.isBookable;

    Color backgroundColor;
    Color foregroundColor;
    Color borderColor;

    if (isSelected) {
      backgroundColor = colorScheme.primary;
      foregroundColor = colorScheme.onPrimary;
      borderColor = colorScheme.primary;
    } else if (!isBookable) {
      backgroundColor = colorScheme.surfaceContainerHighest.withOpacity(0.5);
      foregroundColor = colorScheme.onSurface.withOpacity(0.4);
      borderColor = Colors.transparent;
    } else {
      backgroundColor = colorScheme.surface;
      foregroundColor = colorScheme.onSurface;
      borderColor = colorScheme.outline.withOpacity(0.3);
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeInOut,
      child: Material(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: isBookable ? onTap : null,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: borderColor),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  slot.time,
                  style: context.textTheme.titleSmall?.copyWith(
                    color: foregroundColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                _StatusIndicator(
                  status: slot.status,
                  isSelected: isSelected,
                  foregroundColor: foregroundColor,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StatusIndicator extends StatelessWidget {
  const _StatusIndicator({
    required this.status,
    required this.isSelected,
    required this.foregroundColor,
  });

  final SlotStatus status;
  final bool isSelected;
  final Color foregroundColor;

  @override
  Widget build(BuildContext context) {
    Color indicatorColor;
    String text;

    switch (status) {
      case SlotStatus.available:
        indicatorColor = isSelected ? foregroundColor : AppColors.slotAvailable;
        text = 'Available';
        break;
      case SlotStatus.limited:
        indicatorColor = isSelected ? foregroundColor : AppColors.slotLimited;
        text = 'Limited';
        break;
      case SlotStatus.soldOut:
        indicatorColor = AppColors.slotSoldOut.withOpacity(0.5);
        text = 'Sold Out';
        break;
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: indicatorColor,
          ),
        ),
        const SizedBox(width: 4),
        Text(
          text,
          style: context.textTheme.labelSmall?.copyWith(
            color: foregroundColor.withOpacity(status == SlotStatus.soldOut ? 0.5 : 1),
            fontSize: 10,
          ),
        ),
      ],
    );
  }
}

/// Grid view of time slots
class TimeSlotGrid extends StatelessWidget {
  const TimeSlotGrid({
    super.key,
    required this.slots,
    required this.selectedSlot,
    required this.onSlotSelected,
    this.isLoading = false,
  });

  final List<TimeSlot> slots;
  final TimeSlot? selectedSlot;
  final ValueChanged<TimeSlot> onSlotSelected;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 32),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(
                  context.colorScheme.primary,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Loading time slots...',
                style: context.textTheme.bodyMedium?.copyWith(
                  color: context.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (slots.isEmpty && !isLoading) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.event_busy,
                size: 48,
                color: context.colorScheme.onSurfaceVariant.withOpacity(0.5),
              ),
              const SizedBox(height: 12),
              Text(
                'No time slots available',
                style: context.textTheme.bodyLarge?.copyWith(
                  color: context.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 20),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        childAspectRatio: 1.3,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemCount: slots.length,
      itemBuilder: (context, index) {
        final slot = slots[index];
        final isSelected = selectedSlot?.time == slot.time;

        return TimeSlotChip(
          slot: slot,
          isSelected: isSelected,
          onTap: () => onSlotSelected(slot),
        );
      },
    );
  }
}
