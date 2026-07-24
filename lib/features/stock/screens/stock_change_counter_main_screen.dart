import 'package:bhagwatiadmin/features/stock/screens/counter_change_entry_screen.dart';
import 'package:bhagwatiadmin/features/stock/screens/update_counter_change_screen.dart';
import 'package:bhagwatiadmin/core/theme/app_colors.dart';
import 'package:bhagwatiadmin/core/theme/app_typography.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'package:bhagwatiadmin/features/stock/screens/bulk_counter_change_screen.dart';
import 'package:bhagwatiadmin/features/stock/screens/counter_change_report_screen.dart';
import 'package:bhagwatiadmin/features/stock/screens/counter_change_summary_screen.dart';

class StockChangeCounter extends StatefulWidget {
  const StockChangeCounter({super.key});

  @override
  State<StockChangeCounter> createState() => _StockChangeCounterState();
}

class _StockChangeCounterState extends State<StockChangeCounter> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  final List<Map<String, dynamic>> _tabs = [
    {'title': 'Counter Change Entry', 'widget': const CounterChangeEntry()},
    {'title': 'Bulk Counter Change', 'widget': Bulk_Counter_Change()},
    {'title': 'Counter Change Report', 'widget': const CounterChangePage()},
    {'title': 'Update Counter Change', 'widget': const UpdateCounterChange()},
    {'title': 'Counter Change Summary', 'widget': const CounterChangeSummery()},
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabs.length, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.darkBackground,
        iconTheme: const IconThemeData(color: Colors.white),
        leading: !kIsWeb
            ? IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(CupertinoIcons.back),
              )
            : null,
        centerTitle: true,
        title: Text(
          'Stock Counter Change',
          style: AppTypography.title.copyWith(color: Colors.white),
        ),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          indicatorColor: AppColors.primaryLight,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          labelStyle: AppTypography.subtitle.copyWith(fontWeight: FontWeight.w600),
          unselectedLabelStyle: AppTypography.subtitle,
          tabs: _tabs.map((tab) => Tab(text: tab['title'])).toList(),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: _tabs.map((tab) => tab['widget'] as Widget).toList(),
      ),
    );
  }
}
