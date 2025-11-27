import 'package:flutter/material.dart';
import '../core/constants/app_theme.dart';
import '../core/services/encryption_service.dart';

class PasswordStrengthMeter extends StatelessWidget {
  final String password;

  const PasswordStrengthMeter({super.key, required this.password});

  @override
  Widget build(BuildContext context) {
    final strength = EncryptionService.calculatePasswordStrength(password);
    final label = EncryptionService.getStrengthLabel(strength);
    
    Color color;
    switch (strength) {
      case 0:
        color = AppTheme.strengthWeak;
        break;
      case 1:
        color = AppTheme.strengthMedium;
        break;
      case 2:
        color = AppTheme.strengthStrong;
        break;
      case 3:
        color = AppTheme.strengthVeryStrong;
        break;
      default:
        color = AppTheme.strengthWeak;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        Row(
          children: List.generate(4, (index) {
            return Expanded(
              child: Container(
                height: 4,
                margin: EdgeInsets.only(right: index < 3 ? 4 : 0),
                decoration: BoxDecoration(
                  color: index <= strength 
                      ? color 
                      : Theme.of(context).colorScheme.outline.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 6),
        if (password.isNotEmpty)
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: color,
            ),
          ),
      ],
    );
  }
}
