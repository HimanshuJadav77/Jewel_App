import 'package:flutter/material.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/cards/app_card.dart';
import '../../../core/widgets/home_drawer.dart';

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Help & Documentation', style: AppTypography.title),
        centerTitle: false,
      ),
      drawer: const HomeDrawer(),
      body: SingleChildScrollView(
        padding: AppSpacing.p24,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Help & System Documentation', style: AppTypography.headline),
            const SizedBox(height: AppSpacing.s4),
            Text('Guides, documentation, release notes, and technical support contacts.', style: AppTypography.caption),
            const SizedBox(height: AppSpacing.s24),

            Container(
              width: double.infinity,
              height: 160,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                boxShadow: const [
                  BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 3)),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: Image.asset(
                        'assets/images/app_poster.png',
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(color: Colors.black),
                      ),
                    ),
                    Positioned.fill(
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.black.withValues(alpha: 0.85),
                              Colors.black.withValues(alpha: 0.35),
                            ],
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: AppSpacing.p20,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Kuber Jewellery System Documentation',
                            style: AppTypography.subtitle.copyWith(color: Colors.white, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Software Architecture & Technical Support Portal',
                            style: AppTypography.caption.copyWith(color: Colors.white70),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.s24),

            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('System Overview', style: AppTypography.subtitle),
                  const SizedBox(height: AppSpacing.s8),
                  Text('Version 1.0.0 (Production Release)', style: AppTypography.bodySmall),
                  const SizedBox(height: AppSpacing.s16),
                  Text(
                    'Welcome to the Kuber Jewellery Management System. This platform provides end-to-end management of jewellery inventory, lot tagging, counter stock transfers, customer records, quality control inspection receipts, and executive business reporting.',
                    style: AppTypography.body,
                  ),
                  const SizedBox(height: AppSpacing.s24),
                  const Divider(),
                  const SizedBox(height: AppSpacing.s16),
                  Text('Technical Support & Contact', style: AppTypography.subtitle),
                  const SizedBox(height: AppSpacing.s8),
                  Text('Email: support@kuberjewellery.com', style: AppTypography.body),
                  Text('Phone: +91 (022) 2800-KUBER-HELP', style: AppTypography.body),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
