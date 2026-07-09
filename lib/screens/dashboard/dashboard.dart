import 'package:bhagwatiadmin/screens/drawer_screens/Master%20Pages/designmasterlist.dart';
import 'package:bhagwatiadmin/screens/drawer_screens/Master%20Pages/sub_product_master.dart';
import 'package:bhagwatiadmin/utils/theme.dart';
import 'package:flutter/cupertino.dart'; // Import for CupertinoIcons
import 'package:flutter/foundation.dart' show kIsWeb; // Import kIsWeb
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import "package:bhagwatiadmin/utils/custom_fields.dart";
import '../../service/shared_preference_service.dart';
import '../drawer_screens/Master Pages/DesignMasterPage.dart'; // Import for web navigation
import '../drawer_screens/Master Pages/categories_master.dart';
import '../drawer_screens/Master Pages/city_master.dart';
import '../drawer_screens/Master Pages/karat_master.dart';
import '../drawer_screens/Master Pages/polish_color_master.dart';
import '../drawer_screens/Master Pages/product_name_master.dart';
import '../drawer_screens/Master Pages/product_type_master.dart';
import '../drawer_screens/Master Pages/size_master.dart';
import '../drawer_screens/Master Pages/stock_counter_master.dart';
import '../drawer_screens/Master Pages/stone_color_master.dart';
import '../drawer_screens/Tag_modification.dart'; // Import for web navigation
import '../drawer_screens/change_password.dart'; // Import for web navigation
import '../drawer_screens/client_data.dart'; // Import for web navigation
import '../drawer_screens/client_entry.dart'; // Import for web navigation
import '../drawer_screens/home_drawer.dart';
import '../drawer_screens/inspection/Inspection_Receive.dart'; // Import for web navigation
import '../drawer_screens/inspection/inspection_issue.dart'; // Import for web navigation
import '../drawer_screens/lot_form.dart'; // Import for web navigation
import '../drawer_screens/lot_list_detail.dart'; // Import for web navigation
import '../drawer_screens/stock_change_counter/stock_change_counter_main.dart'; // Import for web navigation
import '../drawer_screens/stock_status.dart'; // Import for web navigation
import '../login/login_screen.dart';

/// The main dashboard screen of the Bhagwati Admin application.
class Dash extends StatefulWidget {
  /// Constructor for Dash.
  const Dash({super.key});

  @override
  State<Dash> createState() => _DashState();
}

class _DashState extends State<Dash> {
  /// The primary brand color, a deep brown.
  final Color primaryColor = const Color(0xFF5D3B1F);

  /// The secondary accent color, a rich gold.
  final Color goldColor = const Color(0xFFD4AC5E);

  /// The background color used for the dashboard screen.
  final Color backgroundColor = const Color(0xFFF8F5F0);

  /// The currently displayed page in the dashboard body.
  Widget _currentPage = const DashboardHome(); // Default to dashboard home

  @override
  void initState() {
    super.initState();
    checkLoginStatus();
  }

  Future<void> checkLoginStatus() async {
    bool? login = await SharedPreferenceService().getBool("login");

    if (login == null) {
      await SharedPreferenceService().setBool("login", false);
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const LoginScreen()),
      );
    } else if (!login) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const LoginScreen()),
      );
    }
  }

  // Define the text style for the navigation items
  final WidgetStateProperty<Color?> _navButtonContentColor =
      WidgetStateProperty.resolveWith((states) {
    if (states.contains(WidgetState.hovered) ||
        states.contains(WidgetState.focused)) {
      return Colors.amber.shade100; // Softer highlight for hover/focus
    }
    if (states.contains(WidgetState.selected)) {
      return Colors.yellow.shade600; // Brighter selected color
    }
    return Colors.white; // Default color
  });

  /// Updates the current page displayed in the dashboard body.
  void _updatePage(Widget page) {
    setState(() {
      _currentPage = page;
    });
  }

  @override
  Widget build(BuildContext context) {
    /// screenWidth: The current width of the screen.
    final double screenWidth = MediaQuery.of(context).size.width;

    /// Scaffold: Implements the basic Material Design visual layout structure.
    return Theme(
      data: Theme.of(context).copyWith(
        popupMenuTheme: PopupMenuThemeData(
          color: themecolors().primaryColor.withValues(alpha: 0.95),
          // Semi-transparent
          textStyle: GoogleFonts.poppins(
            color: Colors.yellow.shade600,
            fontWeight: FontWeight.w500,
            fontSize: 14,
          ),
          iconColor: Colors.yellow.shade600,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: themecolors().accentColor.withValues(alpha: 0.3)),
          ),
          elevation: 6,
        ),
        hoverColor: Colors.yellow.shade100.withValues(alpha: 0.2),
        focusColor: Colors.yellow.shade200.withValues(alpha: 0.3),
      ),
      child: Scaffold(
        backgroundColor: themecolors().backgroundColor,
        appBar: AppBar(
            iconTheme: const IconThemeData(color: Colors.white),
            backgroundColor: themecolors().primaryColor,
            title: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "Bhagwati Dashboard",
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: screenWidth > 900 ? 22 : 18,
                  letterSpacing: 0.5,
                ),
              ),
            ),
            centerTitle: true,
            elevation: 4,
            shadowColor: Colors.black45,
            actions: kIsWeb
                ? [
                    Tooltip(
                      message: 'Back to Dashboard',
                      child: TextButton(
                        onPressed: () => _updatePage(const DashboardHome()),
                        style: ButtonStyle(
                          foregroundColor: _navButtonContentColor,
                          overlayColor: WidgetStateProperty.all(
                            Colors.yellow.shade100.withValues(alpha: 0.2),
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              CupertinoIcons.house_fill,
                              color: themecolors().accentColor,
                              size: 22,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Dashboard',
                              style: GoogleFonts.poppins(
                                color: themecolors().accentColor,
                                fontWeight: FontWeight.w500,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Master Menu (NEWLY ADDED)
                    PopupMenuButton<String>(
                      tooltip: 'Master Data Management',
                      onSelected: (String result) {
                        if (result == 'Polish Color') {
                          _updatePage(const PolishColorPage());
                        } else if (result == 'Stone Color') {
                          _updatePage(const StoneColorPage());
                        }
                        // else if (result == 'Categories Master') {
                        //   _updatePage(const CategoryMasterPage());
                        // }
                        else if (result == 'Karat Master') {
                          _updatePage(const KaratMasterPage());
                        } else if (result == 'Stock Counter') {
                          _updatePage(const StockCounterPage());
                        } else if (result == 'Product Type') {
                          _updatePage(const ProductTypePage());
                        } else if (result == 'City') {
                          _updatePage(const CityMasterPage());
                        } else if (result == 'Product Name') {
                          _updatePage(const ProductNameMaster());
                        } else if (result == 'Size Master') {
                          _updatePage(const SizePage());
                        } else if (result == 'Sub Product Name') {
                          _updatePage(const SubProductMaster());
                        }
                        // else if (result == 'Design Master') {
                        //   _updatePage(const DesignMasterPage());
                        // }
                        // else if (result == 'Design Master List') {
                        //   _updatePage(const Designmasterlist());
                        // }
                      },
                      itemBuilder: (BuildContext context) =>
                          <PopupMenuEntry<String>>[
                            PopupMenuItem<String>(
                              value: 'Product Name',
                              child: Row(
                                children: [
                                  Icon(
                                    CupertinoIcons.cube_box, // Example icon
                                    color: themecolors().accentColor,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    'Product Name',
                                    style: GoogleFonts.poppins(
                                      color: themecolors().accentColor,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const PopupMenuDivider(),
                            PopupMenuItem<String>(
                              value: 'Sub Product Name',
                              child: Row(
                                children: [
                                  Icon(
                                    CupertinoIcons.tag, // Example icon
                                    color: themecolors().accentColor,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    'Sub Product Name',
                                    style: GoogleFonts.poppins(
                                      color: themecolors().accentColor,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const PopupMenuDivider(),
                            PopupMenuItem<String>(
                              value: 'Product Type',
                              child: Row(
                                children: [
                                  Icon(
                                    CupertinoIcons.tag_circle_fill, // Example icon
                                    color: themecolors().accentColor,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    'Product Type',
                                    style: GoogleFonts.poppins(
                                      color: themecolors().accentColor,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const PopupMenuDivider(),
                            PopupMenuItem<String>(
                              value: 'Stock Counter',
                              child: Row(
                                children: [
                                  Icon(
                                    CupertinoIcons.textformat_123, // Example icon
                                    color: themecolors().accentColor,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    'Stock Counter',
                                    style: GoogleFonts.poppins(
                                      color: themecolors().accentColor,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const PopupMenuDivider(),
                        PopupMenuItem<String>(
                          value: 'Polish Color',
                          child: Row(
                            children: [
                              Icon(
                                CupertinoIcons
                                    .color_filter_fill, // Example icon
                                color: themecolors().accentColor,
                                size: 20,
                              ),
                              const SizedBox(width: 10),
                              Text(
                                'Polish Color',
                                style: GoogleFonts.poppins(
                                  color: themecolors().accentColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const PopupMenuDivider(),
                        PopupMenuItem<String>(
                          value: 'Stone Color',
                          child: Row(
                            children: [
                              Icon(
                                CupertinoIcons.suit_diamond_fill,
                                color: themecolors().accentColor,
                                size: 20,
                              ),
                              const SizedBox(width: 10),
                              Text(
                                'Stone Color',
                                style: GoogleFonts.poppins(
                                  color: themecolors().accentColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                        // const PopupMenuDivider(),
                        // PopupMenuItem<String>(
                        //   value: 'Categories Master',
                        //   child: Row(
                        //     children: [
                        //       Icon(
                        //         CupertinoIcons.layers_alt,
                        //         color: themecolors().accentColor,
                        //         size: 20,
                        //       ),
                        //       const SizedBox(width: 10),
                        //       Text(
                        //         'Categories Master',
                        //         style: GoogleFonts.poppins(
                        //           color: themecolors().accentColor,
                        //         ),
                        //       ),
                        //     ],
                        //   ),
                        // ),
                        const PopupMenuDivider(),
                        PopupMenuItem<String>(
                          value: 'City',
                          child: Row(
                            children: [
                              Icon(
                                CupertinoIcons.building_2_fill, // Example icon
                                color: themecolors().accentColor,
                                size: 20,
                              ),
                              const SizedBox(width: 10),
                              Text(
                                'City',
                                style: GoogleFonts.poppins(
                                  color: themecolors().accentColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const PopupMenuDivider(),
                        PopupMenuItem<String>(
                          value: 'Size Master',
                          child: Row(
                            children: [
                              Icon(
                                CupertinoIcons.cube_box, // Example icon
                                color: themecolors().accentColor,
                                size: 20,
                              ),
                              const SizedBox(width: 10),
                              Text(
                                'Size Master',
                                style: GoogleFonts.poppins(
                                  color: themecolors().accentColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const PopupMenuDivider(),

                        // PopupMenuItem<String>(
                        //   value: 'Design Master',
                        //   child: Row(
                        //     children: [
                        //       Icon(
                        //         CupertinoIcons.color_filter, // Example icon
                        //         color: themecolors().accentColor,
                        //         size: 20,
                        //       ),
                        //       const SizedBox(width: 10),
                        //       Text(
                        //         'Design Master',
                        //         style: GoogleFonts.poppins(
                        //           color: themecolors().accentColor,
                        //         ),
                        //       ),
                        //     ],
                        //   ),
                        // ),
                        // PopupMenuItem<String>(
                        //   value: 'Design Master List',
                        //   child: Row(
                        //     children: [
                        //       Icon(
                        //         CupertinoIcons.list_bullet_below_rectangle,
                        //         // Example icon
                        //         color: themecolors().accentColor,
                        //         size: 20,
                        //       ),
                        //       const SizedBox(width: 10),
                        //       Text(
                        //         'Design Master List',
                        //         style: GoogleFonts.poppins(
                        //           color: themecolors().accentColor,
                        //         ),
                        //       ),
                        //     ],
                        //   ),
                        // ),
                        PopupMenuItem<String>(
                          value: 'Karat Master',
                          child: Row(
                            children: [
                              Icon(
                                Icons.keyboard_command_key,
                                // Example icon
                                color: themecolors().accentColor,
                                size: 20,
                              ),
                              const SizedBox(width: 10),
                              Text(
                                'Karat Master',
                                style: GoogleFonts.poppins(
                                  color: themecolors().accentColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10.0),
                        child: Row(
                          children: [
                            Icon(
                              CupertinoIcons
                                  .layers_fill, // Example icon for Master
                              color: themecolors().accentColor,
                              size: 22,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Master',
                              style: GoogleFonts.poppins(
                                color: themecolors().accentColor,
                                fontWeight: FontWeight.w500,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Icon(
                              CupertinoIcons.chevron_down,
                              color: _navButtonContentColor.resolve({}),
                              size: 18,
                            ),
                          ],
                        ),
                      ),
                    ),
                    PopupMenuButton<String>(
                      tooltip: 'Client Management',
                      onSelected: (String result) {
                        if (result == 'Client Entry') {
                          _updatePage(const CustomerDetailsPage());
                        } else if (result == 'Client Data') {
                          _updatePage(const ViewCustomersPage());
                        }
                      },
                      itemBuilder: (BuildContext context) =>
                          <PopupMenuEntry<String>>[
                        PopupMenuItem<String>(
                          value: 'Client Entry',
                          child: Row(
                            children: [
                              Icon(
                                CupertinoIcons.person_add_solid,
                                color: themecolors().accentColor,
                                size: 20,
                              ),
                              const SizedBox(width: 10),
                              Text(
                                'Client Entry',
                                style: GoogleFonts.poppins(
                                  color: themecolors().accentColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const PopupMenuDivider(),
                        PopupMenuItem<String>(
                          value: 'Client Data',
                          child: Row(
                            children: [
                              Icon(
                                CupertinoIcons.person_2_fill,
                                color: themecolors().accentColor,
                                size: 20,
                              ),
                              const SizedBox(width: 10),
                              Text(
                                'Client Data',
                                style: GoogleFonts.poppins(
                                  color: themecolors().accentColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10.0),
                        child: Row(
                          children: [
                            Icon(
                              CupertinoIcons.person_fill,
                              color: themecolors().accentColor,
                              size: 22,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Client',
                              style: GoogleFonts.poppins(
                                color: themecolors().accentColor,
                                fontWeight: FontWeight.w500,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Icon(
                              CupertinoIcons.chevron_down,
                              color: _navButtonContentColor.resolve({}),
                              size: 18,
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Lot Form with Lot List and Tag Modification sub-options
                    PopupMenuButton<String>(
                      tooltip: 'Lot & Tag Management',
                      onSelected: (String result) {
                        if (result == 'Lot Form') {
                          _updatePage(const LotForm());
                        } else if (result == 'Lot List') {
                          _updatePage(LotListDetail(
                            onNavigate:
                                _updatePage, // Pass _updatePage to LotListDetail
                          ));
                        } else if (result == 'Tag Modification') {
                          _updatePage(const tag_modification());
                        }
                      },
                      itemBuilder: (BuildContext context) =>
                          <PopupMenuEntry<String>>[
                        PopupMenuItem<String>(
                          value: 'Lot Form',
                          child: Row(
                            children: [
                              Icon(
                                CupertinoIcons.doc_append,
                                color: themecolors().accentColor,
                                size: 20,
                              ),
                              const SizedBox(width: 10),
                              Text(
                                'Lot Form',
                                style: GoogleFonts.poppins(
                                  color: themecolors().accentColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const PopupMenuDivider(),
                        PopupMenuItem<String>(
                          value: 'Lot List',
                          child: Row(
                            children: [
                              Icon(
                                CupertinoIcons.list_bullet_below_rectangle,
                                color: themecolors().accentColor,
                                size: 20,
                              ),
                              const SizedBox(width: 10),
                              Text(
                                'Lot List',
                                style: GoogleFonts.poppins(
                                  color: themecolors().accentColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const PopupMenuDivider(),
                        PopupMenuItem<String>(
                          value: 'Tag Modification',
                          child: SizedBox(
                            width: 180,
                            child: Row(
                              children: [
                                Icon(
                                  CupertinoIcons.tag_fill,
                                  color: themecolors().accentColor,
                                  size: 20,
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  'Tag Modification',
                                  style: GoogleFonts.poppins(
                                    color: themecolors().accentColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10.0),
                        child: Row(
                          children: [
                            Icon(
                              CupertinoIcons.cube_box_fill,
                              color: themecolors().accentColor,
                              size: 22,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Lot & Tag',
                              style: GoogleFonts.poppins(
                                color: themecolors().accentColor,
                                fontWeight: FontWeight.w500,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Icon(
                              CupertinoIcons.chevron_down,
                              color: _navButtonContentColor.resolve({}),
                              size: 18,
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Stock Change Counter with Stock Status sub-option
                    PopupMenuButton<String>(
                      tooltip: 'Stock Management',
                      onSelected: (String result) {
                        if (result == 'Stock Change Counter') {
                          _updatePage(const StockChangeCounter());
                        } else if (result == 'Stock Status') {
                          _updatePage(StockStatus());
                        }
                      },
                      itemBuilder: (BuildContext context) =>
                          <PopupMenuEntry<String>>[
                        PopupMenuItem<String>(
                          value: 'Stock Change Counter',
                          child: Row(
                            children: [
                              Icon(
                                CupertinoIcons.arrow_swap,
                                color: themecolors().accentColor,
                                size: 20,
                              ),
                              const SizedBox(width: 10),
                              Text(
                                'Stock Change Counter',
                                style: GoogleFonts.poppins(
                                  color: themecolors().accentColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const PopupMenuDivider(),
                        PopupMenuItem<String>(
                          value: 'Stock Status',
                          child: Row(
                            children: [
                              Icon(
                                CupertinoIcons.chart_bar_fill,
                                color: themecolors().accentColor,
                                size: 20,
                              ),
                              const SizedBox(width: 10),
                              Text(
                                'Stock Status',
                                style: GoogleFonts.poppins(
                                  color: themecolors().accentColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10.0),
                        child: Row(
                          children: [
                            Icon(
                              CupertinoIcons.cube_fill,
                              color: themecolors().accentColor,
                              size: 22,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Stock',
                              style: GoogleFonts.poppins(
                                color: themecolors().accentColor,
                                fontWeight: FontWeight.w500,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Icon(
                              CupertinoIcons.chevron_down,
                              color: _navButtonContentColor.resolve({}),
                              size: 18,
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Inspection
                    PopupMenuButton<String>(
                      tooltip: 'Inspection Management',
                      onSelected: (String result) {
                        if (result == 'Inspection Issue') {
                          _updatePage(const Inspection());
                        } else if (result == 'Inspection Receive') {
                          _updatePage(const InspectionReceive());
                        }
                      },
                      itemBuilder: (BuildContext context) =>
                          <PopupMenuEntry<String>>[
                        PopupMenuItem<String>(
                          value: 'Inspection Issue',
                          child: Row(
                            children: [
                              Icon(
                                CupertinoIcons.exclamationmark_triangle_fill,
                                color: themecolors().accentColor,
                                size: 20,
                              ),
                              const SizedBox(width: 10),
                              Text(
                                'Inspection Issue',
                                style: GoogleFonts.poppins(
                                  color: themecolors().accentColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const PopupMenuDivider(),
                        PopupMenuItem<String>(
                          value: 'Inspection Receive',
                          child: Row(
                            children: [
                              Icon(
                                CupertinoIcons.arrow_down_circle_fill,
                                color: themecolors().accentColor,
                                size: 20,
                              ),
                              const SizedBox(width: 10),
                              Text(
                                'Inspection Receive',
                                style: GoogleFonts.poppins(
                                  color: themecolors().accentColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10.0),
                        child: Row(
                          children: [
                            Icon(
                              CupertinoIcons.checkmark_seal_fill,
                              color: themecolors().accentColor,
                              size: 22,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Inspection',
                              style: GoogleFonts.poppins(
                                color: themecolors().accentColor,
                                fontWeight: FontWeight.w500,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Icon(
                              CupertinoIcons.chevron_down,
                              color: _navButtonContentColor.resolve({}),
                              size: 18,
                            ),
                          ],
                        ),
                      ),
                    ),
              PopupMenuButton<String>(
                tooltip: 'Design Management',
                onSelected: (String result) {
                  if (result == 'Design Master') {
                    _updatePage(const DesignMasterPage());
                  } else if (result == 'Design Master List') {
                    _updatePage(const Designmasterlist());
                  }
                },
                itemBuilder: (BuildContext context) =>
                <PopupMenuEntry<String>>[
                  PopupMenuItem<String>(
                    value: 'Design Master',
                    child: Row(
                      children: [
                        Icon(
                          CupertinoIcons.color_filter,
                          color: themecolors().accentColor,
                          size: 20,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          'Design Master',
                          style: GoogleFonts.poppins(
                            color: themecolors().accentColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const PopupMenuDivider(),
                  PopupMenuItem<String>(
                    value: 'Design Master List',
                    child: Row(
                      children: [
                        Icon(
                          CupertinoIcons.list_bullet_below_rectangle,
                          color: themecolors().accentColor,
                          size: 20,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          'Design Master List',
                          style: GoogleFonts.poppins(
                            color: themecolors().accentColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10.0),
                  child: Row(
                    children: [
                      Icon(
                        CupertinoIcons.wand_stars,
                        color: themecolors().accentColor,
                        size: 22,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Design',
                        style: GoogleFonts.poppins(
                          color: themecolors().accentColor,
                          fontWeight: FontWeight.w500,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(
                        CupertinoIcons.chevron_down,
                        color: _navButtonContentColor.resolve({}),
                        size: 18,
                      ),
                    ],
                  ),
                ),
              ),

              // Design Master Page
                    // Account/Logout with Change Password sub-option
                    PopupMenuButton<String>(
                      tooltip: 'Account Settings',
                      onSelected: (String result) async {
                        if (result == 'Change Password') {
                          _updatePage(const ChangePassword());
                        } else if (result == 'Logout') {
                          const CustomFields().showConfirmationDialog(
                            context,
                            "Logout",
                            "Are you sure to Logout?",
                            "No",
                            () {
                              Navigator.pop(context);
                            },
                            "Logout",
                            () {
                              SharedPreferenceService sp =
                                  SharedPreferenceService();
                              sp.setBool("login", false);
                              sp.saveString("token", "");
                              sp.saveString("username", "");
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const LoginScreen(),
                                ),
                              );
                            },
                          );
                        }
                      },
                      itemBuilder: (BuildContext context) =>
                          <PopupMenuEntry<String>>[
                        PopupMenuItem<String>(
                          value: 'Change Password',
                          child: Row(
                            children: [
                              Icon(
                                CupertinoIcons.lock_fill,
                                color: themecolors().accentColor,
                                size: 20,
                              ),
                              const SizedBox(width: 10),
                              Text(
                                'Change Password',
                                style: GoogleFonts.poppins(
                                  color: themecolors().accentColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const PopupMenuDivider(),
                        PopupMenuItem<String>(
                          value: 'Logout',
                          child: Row(
                            children: [
                              Icon(
                                CupertinoIcons.arrow_right_circle_fill,
                                color: Colors.red, // Distinct for logout
                                size: 20,
                              ),
                              const SizedBox(width: 10),
                              Text(
                                'Logout',
                                style: GoogleFonts.poppins(
                                  color: themecolors().accentColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10.0),
                        child: Row(
                          children: [
                            Icon(
                              CupertinoIcons.person_circle_fill,
                              color: themecolors().accentColor,
                              size: 22,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Account',
                              style: GoogleFonts.poppins(
                                color: themecolors().accentColor,
                                fontWeight: FontWeight.w500,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Icon(
                              CupertinoIcons.chevron_down,
                              color: _navButtonContentColor.resolve({}),
                              size: 18,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ]
                : []),
        drawer: kIsWeb ? null : const HomeDrawer(),
        body: SafeArea(
          child: _currentPage, // Display the current page
        ),
      ),
    );
  }
}

/// A separate widget for the default dashboard home content.
class DashboardHome extends StatelessWidget {
  const DashboardHome({super.key});

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final int crossAxisCount = screenWidth < 600
        ? 2
        : screenWidth < 900
            ? 3
            : screenWidth < 1200
                ? 4
                : 5;
    final double tileSpacing = screenWidth < 900 ? 16 : 24;
    final double padding = screenWidth < 900 ? 16 : 30;

    return Padding(
      padding: EdgeInsets.all(padding),
      child: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: GridView.builder(
            itemCount: 3, // Number of tiles
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: crossAxisCount,
              crossAxisSpacing: tileSpacing,
              mainAxisSpacing: tileSpacing,
              childAspectRatio: 1,
            ),
            itemBuilder: (context, index) {
              return buildTile(
                context,
                "Product ${index + 1}",
                Icons.shopping_bag,
                screenWidth > 900,
              );
            },
          ),
        ),
      ),
    );
  }

  Widget buildTile(
      BuildContext context, String title, IconData icon, bool isWide) {
    final Color goldColor = const Color(0xFFD4AC5E);
    return InkWell(
      onTap: () {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Clicked on $title")),
        );
      },
      borderRadius: BorderRadius.circular(16),
      child: Ink(
        decoration: BoxDecoration(
          color: goldColor.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
              color: themecolors().accentColor.withValues(alpha: 0.3), width: 1.2),
          boxShadow: [
            BoxShadow(
              color: themecolors().accentColor.withValues(alpha: 0.1),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon,
                size: isWide ? 48 : 40, color: themecolors().accentColor),
            const SizedBox(height: 8),
            Text(
              title,
              style: GoogleFonts.poppins(
                color: themecolors().accentColor,
                fontSize: isWide ? 16 : 14,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
