import 'package:flutter/material.dart';
import 'package:openstreetmap/main.dart';

class NavigationBottomBar extends StatelessWidget {
  final List<NavigationStep> steps;
  final double totalDistance;
  final double totalDuration;
  final VoidCallback onClose;

  const NavigationBottomBar({
    super.key,
    required this.steps,
    required this.totalDistance,
    required this.totalDuration,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    if (steps.isEmpty) return const SizedBox.shrink();

    final currentStep = steps.first;
    
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Instruction principale
              Row(
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      _getInstructionIcon(currentStep.type),
                      color: Colors.blue.shade700,
                      size: 32,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          currentStep.instruction,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Dans ${(currentStep.distance).toStringAsFixed(0)} m',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: onClose,
                  ),
                ],
              ),
              
              const SizedBox(height: 12),
              
              // Infos trajet
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildInfoChip(
                      Icons.route,
                      '${totalDistance.toStringAsFixed(1)} km',
                      'Distance',
                    ),
                    Container(
                      width: 1,
                      height: 30,
                      color: Colors.grey[300],
                    ),
                    _buildInfoChip(
                      Icons.access_time,
                      '${totalDuration.toStringAsFixed(0)} min',
                      'Durée',
                    ),
                    Container(
                      width: 1,
                      height: 30,
                      color: Colors.grey[300],
                    ),
                    _buildInfoChip(
                      Icons.turn_right,
                      '${steps.length}',
                      'Étapes',
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoChip(IconData icon, String value, String label) {
    return Column(
      children: [
        Icon(icon, size: 20, color: Colors.grey[700]),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }

  IconData _getInstructionIcon(int type) {
    switch (type) {
      case 0: return Icons.straight;
      case 1: return Icons.turn_right;
      case 2: return Icons.turn_left;
      case 3: return Icons.turn_sharp_right;
      case 4: return Icons.turn_sharp_left;
      case 5: return Icons.turn_slight_right;
      case 6: return Icons.turn_slight_left;
      case 7: return Icons.straight;
      case 8: return Icons.u_turn_left;
      case 9: return Icons.u_turn_right;
      case 10: return Icons.flag;
      case 11: return Icons.location_on;
      case 12: return Icons.merge;
      case 13: return Icons.fork_right;
      case 14: return Icons.fork_left;
      default: return Icons.navigation;
    }
  }
}
