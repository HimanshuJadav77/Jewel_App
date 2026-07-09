import 'package:bhagwatiadmin/screens/drawer_screens/stock_change_counter/CounterChangeEntry.dart';
import 'package:bhagwatiadmin/screens/drawer_screens/stock_change_counter/Update_Counter_Change.dart';
import 'package:bhagwatiadmin/utils/theme.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'Bulk_Counter_Change.dart';
import 'Counter_Change_Report.dart';
import 'Counter_Change_Summary.dart';

/// Main StatefulWidget for Stock Counter Change screen with tabs
/// * fun: StockChangeCounter
/// * description: This widget renders a tabbed UI with different counter change features like bulk update, reports, update, and summary.
/// * args/parameter: none
/// * return type: StatefulWidget
class StockChangeCounter extends StatefulWidget {
  const StockChangeCounter({super.key});

  /// * fun: createState
  /// * description: Creates the mutable state for the StockChangeCounter widget
  /// * args/parameter: none
  /// * return type: State<StockChangeCounter>
  @override
  State<StockChangeCounter> createState() => _StockChangeCounterState();
}

/// State class for StockChangeCounter
/// * fun: _StockChangeCounterState
/// * description: Holds TabController and builds the UI for tabbed content
/// * args/parameter: none
/// * return type: State
class _StockChangeCounterState extends State<StockChangeCounter>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  /// List of tab titles and their respective widget screens
  /// * var: _tabs
  /// * description: Contains tab title and the widget to render for each tab
  /// * type: List<Map<String, dynamic>>
  final List<Map<String, dynamic>> _tabs = [
    {'title': ' Counter Change Entry', 'widget': const CounterChangeEntry()},
    {'title': 'Bulk Counter Change', 'widget': Bulk_Counter_Change()},
    {'title': 'Counter Change Report', 'widget': const CounterChangePage()},
    {'title': 'Update Counter Change', 'widget': const UpdateCounterChange()},
    {'title': 'Counter Change Summary', 'widget': const CounterChangeSummery()},
  ];

  /// * fun: initState
  /// * description: Initializes the TabController for managing tab views
  /// * args/parameter: none
  /// * return type: void
  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabs.length, vsync: this);
  }

  /// * fun: dispose
  /// * description: Disposes the TabController to free resources
  /// * args/parameter: none
  /// * return type: void
  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  /// * fun: build
  /// * description: Builds the Scaffold UI containing AppBar and TabBarView
  /// * args/parameter: BuildContext context - the context in which the widget is built
  /// * return type: Widget
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: themecolors().backgroundColor,
      appBar: AppBar(
        leading: !kIsWeb ?  IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(CupertinoIcons.back,
              color: Colors.white, size: 30),
        ) : null,
        centerTitle: true,
        title: const Text(
          'Stock Counter Change',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),

        backgroundColor: themecolors().primaryColor,
        elevation: 4,

        /// TabBar displaying all the tabs for this screen
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          labelStyle: const TextStyle(fontWeight: FontWeight.bold),
          tabs: _tabs.map((tab) => Tab(text: tab['title'])).toList(),
        ),
      ),

      /// Displays the currently selected tab's content
      body: TabBarView(
        controller: _tabController,
        children: _tabs.map((tab) => tab['widget'] as Widget).toList(),
      ),
    );
  }
}
