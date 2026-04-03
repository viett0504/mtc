import 'package:flutter/material.dart';

class AssetInventoryStatusProgress extends StatelessWidget {
  final String currentState; // draft | in_progress | submitted | approved

  const AssetInventoryStatusProgress({
    super.key,
    required this.currentState,
  });

  @override
  Widget build(BuildContext context) {
    final steps = _getStepsByState(currentState);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFFE0E0E0),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Tiến trình',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1A1A1A),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              // Step 1: Draft
              Expanded(
                child: _buildStep(
                  isActive: steps >= 1,
                  isCompleted: steps > 1,
                  label: 'Nháp',
                  icon: Icons.edit_document,
                ),
              ),
              _buildConnector(isActive: steps > 1),

              // Step 2: In Progress
              Expanded(
                child: _buildStep(
                  isActive: steps >= 2,
                  isCompleted: steps > 2,
                  label: 'Đang kiểm',
                  icon: Icons.pending_actions,
                ),
              ),
              _buildConnector(isActive: steps > 2),

              // Step 3: Submitted
              Expanded(
                child: _buildStep(
                  isActive: steps >= 3,
                  isCompleted: steps > 3,
                  label: 'Đã nộp',
                  icon: Icons.send,
                ),
              ),
              _buildConnector(isActive: steps > 3),

              // Step 4: Approved
              Expanded(
                child: _buildStep(
                  isActive: steps >= 4,
                  isCompleted: steps >= 4,
                  label: 'Đã duyệt',
                  icon: Icons.check_circle,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  int _getStepsByState(String state) {
    switch (state) {
      case 'draft':
        return 1;
      case 'in_progress':
        return 2;
      case 'submitted':
        return 3;
      case 'approved':
        return 4;
      default:
        return 0;
    }
  }

  Widget _buildStep({
    required bool isActive,
    required bool isCompleted,
    required String label,
    required IconData icon,
  }) {
    final Color color =
        isActive ? (isCompleted ? const Color(0xFF4CAF50) : const Color(0xFF2196F3)) : const Color(0xFFBDBDBD);

    return Column(
      children: [
        // Icon với animation
        AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: isActive ? color.withOpacity(0.1) : const Color(0xFFF5F5F5),
            shape: BoxShape.circle,
            border: Border.all(
              color: color,
              width: isActive ? 3 : 2,
            ),
            boxShadow: isActive
                ? [
                    BoxShadow(
                      color: color.withOpacity(0.3),
                      blurRadius: 8,
                      spreadRadius: 2,
                    ),
                  ]
                : [],
          ),
          child: Icon(
            isCompleted ? Icons.check : icon,
            color: color,
            size: 24,
          ),
        ),
        const SizedBox(height: 8),
        // Label
        Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 11,
            fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
            color: isActive ? color : const Color(0xFF9E9E9E),
          ),
        ),
      ],
    );
  }

  Widget _buildConnector({required bool isActive}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 28),
      height: 3,
      width: 20,
      decoration: BoxDecoration(
        color: isActive ? const Color(0xFF4CAF50) : const Color(0xFFE0E0E0),
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }
}

// Phiên bản compact hơn cho header
class AssetInventoryStatusProgressCompact extends StatelessWidget {
  final String currentState;

  const AssetInventoryStatusProgressCompact({
    super.key,
    required this.currentState,
  });

  @override
  Widget build(BuildContext context) {
    final steps = _getStepsByState(currentState);

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _buildTick(steps >= 1, steps > 1),
        _buildLine(steps > 1),
        _buildTick(steps >= 2, steps > 2),
        _buildLine(steps > 2),
        _buildTick(steps >= 3, steps > 3),
        _buildLine(steps > 3),
        _buildTick(steps >= 4, steps >= 4),
      ],
    );
  }

  int _getStepsByState(String state) {
    switch (state) {
      case 'draft':
        return 1;
      case 'in_progress':
        return 2;
      case 'submitted':
        return 3;
      case 'approved':
        return 4;
      default:
        return 0;
    }
  }

  Widget _buildTick(bool isActive, bool isCompleted) {
    final Color color =
        isActive ? (isCompleted ? const Color(0xFF4CAF50) : const Color(0xFF2196F3)) : const Color(0xFFBDBDBD);

    return Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        color: isActive ? color : Colors.transparent,
        shape: BoxShape.circle,
        border: Border.all(
          color: color,
          width: 2,
        ),
      ),
      child: isCompleted
          ? const Icon(
              Icons.check,
              color: Colors.white,
              size: 16,
            )
          : null,
    );
  }

  Widget _buildLine(bool isActive) {
    return Container(
      width: 30,
      height: 2,
      color: isActive ? const Color(0xFF4CAF50) : const Color(0xFFE0E0E0),
      margin: const EdgeInsets.symmetric(horizontal: 4),
    );
  }
}
