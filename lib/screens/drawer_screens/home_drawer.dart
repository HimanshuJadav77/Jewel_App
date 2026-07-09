import 'package:bhagwatiadmin/screens/drawer_screens/Master%20Pages/DesignMasterPage.dart';
import 'package:bhagwatiadmin/screens/drawer_screens/Master%20Pages/categories_master.dart';
import 'package:bhagwatiadmin/screens/drawer_screens/Master%20Pages/designmasterlist.dart';
import 'package:bhagwatiadmin/screens/drawer_screens/Tag_modification.dart';
import 'package:bhagwatiadmin/screens/drawer_screens/stock_change_counter/stock_change_counter_main.dart';
import 'package:bhagwatiadmin/service/shared_preference_service.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../utils/custom_fields.dart';
import '../login/login_screen.dart';
import 'Master Pages/city_master.dart';
import 'Master Pages/karat_master.dart';
import 'Master Pages/polish_color_master.dart';
import 'Master Pages/product_name_master.dart';
import 'Master Pages/product_type_master.dart';
import 'Master Pages/size_master.dart';
import 'Master Pages/stock_counter_master.dart';
import 'Master Pages/stone_color_master.dart';
import 'Master Pages/sub_product_master.dart';
import 'change_password.dart';
import 'client_data.dart';
import 'client_entry.dart';
import 'inspection/Inspection_Receive.dart';
import 'inspection/inspection_issue.dart';
import 'lot_form.dart';
import 'lot_list_detail.dart';
import 'stock_status.dart';

/// A navigation drawer for the Bhagwati Admin dashboard.
///
/// This drawer provides access to various sections of the application,
/// including dashboard, lot list, tag modification, inspection functionalities,
/// client management (entry and data), and a logout option.
/// It also displays the application's version information and logo at the bottom.
class HomeDrawer extends StatefulWidget {
  /// Constructor for HomeDrawer.
  const HomeDrawer({super.key});

  /// Creates the mutable state for this widget.
  @override
  State<HomeDrawer> createState() => _HomeDrawerState();
}

/// The state class for [HomeDrawer], managing the app version.
class _HomeDrawerState extends State<HomeDrawer> {
  /// Stores the current version of the application.
  String _version = "";
  final sp = SharedPreferenceService();
  var username = "";

  /// Called once when the state is inserted into the tree.
  @override
  void initState() {
    super.initState();
    _loadAppVersion();
    getUserName();
  }

  Future<void> getUserName() async {
    username = (await sp.getString("username"))!;
  }

  /// Loads the current application version asynchronously.
  ///
  /// This function uses the `package_info_plus` plugin to retrieve the
  /// application's version and updates the `_version` state variable.
  /// Any errors during the process are silently caught.
  ///
  /// @param None
  /// @return Future<void>
  Future<void> _loadAppVersion() async {
    try {
      /// info: Contains package information like version, build number, etc.
      final info = await PackageInfo.fromPlatform();

      /// setState: Notifies the framework that the internal state of this object has changed.
      setState(() {
        /// _version: Updates the stored app version.
        _version = info.version;
      });
    } catch (_) {}
  }

  /// Describes the part of the user interface represented by this widget.
  ///
  /// @param context: The BuildContext for the widget.
  /// @return Widget: A Drawer widget containing a header, navigation items, and an app version footer.
  @override
  Widget build(BuildContext context) {
    /// primaryColor: The primary brand color.
    const Color primaryColor = Color(0xFF3B2F2F);

    /// backgroundColor: The background color of the icon.
    const Color accentColor = Color(0xFFF4C07A);

    /// size: The size of the current media.
    final size = MediaQuery.of(context).size;

    /// isLargeScreen: A boolean indicating if the screen width is greater than 600 logical pixels.
    final bool isLargeScreen = size.width > 600;

    /// fontScale: A scaling factor for font sizes, adjusted for larger screens.
    final double fontScale = isLargeScreen ? 1.2 : 1.0;

    /// Drawer: A material design panel that slides in from the side of a Scaffold.
    return Drawer(
      backgroundColor: const Color(0xFF231F20),

      /// width: The width of the drawer, responsive to screen size.
      width: isLargeScreen ? 320 : null,

      /// child: The widget below this widget in the tree.
      child: Column(
        /// children: The list of widgets to display in the column.
        children: [
          /// Container: A rectangular visual element.
          Container(
            /// height: The height of the container, responsive to screen size.
            height: isLargeScreen ? 180 : 140,

            /// padding: Adds padding around the content inside the container.
            padding: EdgeInsets.symmetric(
                horizontal: 16, vertical: isLargeScreen ? 24 : 16),

            /// color: The background color of the container.
            color: primaryColor,

            /// width: Sets the width of the container to fill available space.
            width: double.infinity,

            /// child: The widget below this widget in the tree.
            child: Row(
              /// children: The list of widgets to display in the row.
              children: [
                /// CircleAvatar: A circle that represents a user.
                CircleAvatar(
                  /// radius: The radius of the circle.
                  radius: isLargeScreen ? 30 : 25,
                  backgroundColor: Colors.white,

                  /// backgroundImage: The image to display in the circle.
                  backgroundImage: const AssetImage(
                    'assets/images/app_logo.png',
                  ),
                ),

                /// SizedBox: A box with a specified size.
                const SizedBox(width: 16),

                /// Column: A widget that displays its children in a vertical array.
                Column(
                  /// mainAxisAlignment: How the children should be placed along the main axis.
                  mainAxisAlignment: MainAxisAlignment.center,

                  /// crossAxisAlignment: How the children should be placed along the cross axis.
                  crossAxisAlignment: CrossAxisAlignment.start,

                  /// children: The list of widgets to display in the column.
                  children: [
                    /// Text: A widget that displays a string of text.
                    Text(
                      /// 'Welcome,': The text content.
                      'Welcome,',

                      /// style: The style to use for the text.
                      style: TextStyle(
                        /// color: The color of the text.
                        color: Colors.white70,

                        /// fontSize: The size of the font, scaled by fontScale.
                        fontSize: 14 * fontScale,
                      ),
                    ),

                    /// Text: A widget that displays a string of text.
                    username == ""
                        ? const Center(
                            child: CircularProgressIndicator(),
                          )
                        : Text(
                            /// 'User': The text content.
                            "${username.characters.first.toUpperCase()}${username.substring(1).toLowerCase()}",

                            /// style: The style to use for the text.
                            style: TextStyle(
                              /// color: The color of the text.
                              color: Colors.white,

                              /// fontWeight: The thickness of the font.
                              fontWeight: FontWeight.bold,

                              /// fontSize: The size of the font, scaled by fontScale.
                              fontSize: 18 * fontScale,
                            ),
                          ),
                  ],
                ),
              ],
            ),
          ),

          /// Expanded: A widget that expands a child of a Row, Column, or Flex so that the child fills the available space along the main axis.
          Expanded(
            /// child: The widget below this widget in the tree.
            child: SingleChildScrollView(
              /// SingleChildScrollView: A box in which a single widget can be scrolled.
              padding: const EdgeInsets.symmetric(horizontal: 8),

              /// child: The widget below this widget in the tree.
              child: Column(
                /// children: The list of widgets to display in the column.
                children: [
                  /// customLT: A custom list tile widget from CustomFields.
                  const CustomFields()
                      .customLT(Icons.dashboard_outlined, "Dashboard", () {
                    /// Navigator.pop: Pops the current route off the navigator.
                    Navigator.pop(context);
                  }),

                  /// customLT: A custom list tile widget from CustomFields.
                  const CustomFields()
                      .customLT(Icons.web_rounded, "Client Entry Form", () {
                    /// Navigator.push: Pushes a new route onto the navigator.
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const CustomerDetailsPage()));
                  }),

                  /// customLT: A custom list tile widget from CustomFields.
                  const CustomFields().customLT(
                      CupertinoIcons.square_list_fill, "Client Data List", () {
                    /// Navigator.push: Pushes a new route onto the navigator.
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const ViewCustomersPage()));
                  }),

                  /// customLT: A custom list tile widget from CustomFields.
                  if (kIsWeb)
                    const CustomFields().customLT(Icons.web_rounded, "Lot Form",
                        () {
                      /// Navigator.push: Pushes a new route onto the navigator.
                      Navigator.push(context,
                          MaterialPageRoute(builder: (_) => const LotForm()));
                    }),

                  /// customLT: A custom list tile widget from CustomFields.
                  const CustomFields().customLT(
                      CupertinoIcons.list_bullet, "Lot List Details", () {
                    /// Navigator.push: Pushes a new route onto the navigator.
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => LotListDetail(
                                  onNavigate: (p0) => null,
                                )));
                  }),

                  /// customLT: A custom list tile widget from CustomFields.
                  const CustomFields().customLT(
                      Icons.generating_tokens, "Tag Modification", () {
                    /// Navigator.push: Pushes a new route onto the navigator.
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const tag_modification()));
                  }),

                  /// customLT: A custom list tile widget from CustomFields.
                  const CustomFields().customLT(
                      CupertinoIcons.graph_circle_fill, "Stock Status", () {
                    /// Navigator.push: Pushes a new route onto the navigator.
                    Navigator.push(context,
                        MaterialPageRoute(builder: (_) => StockStatus()));
                  }),
                  const CustomFields().customLT(
                      CupertinoIcons.archivebox_fill, "Stock Change Counter",
                      () {
                    /// Navigator.push: Pushes a new route onto the navigator.
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const StockChangeCounter()));
                  }),

                  /// ExpansionTile: A Material Design list tile that expands and collapses.
                  ExpansionTile(
                    /// leading: A widget to display at the leading edge of the tile.
                    leading: Icon(
                      CupertinoIcons.arrow_up_arrow_down_circle_fill,
                      color: Colors.yellow.shade800,
                    ),

                    /// title: The primary content of the expansion tile.
                    title: const Text(
                      /// "Inspection": The text content of the title.
                      "Inspection",

                      /// style: The style to use for the text.
                      style: TextStyle(

                          /// fontWeight: The thickness of the font.
                          fontWeight: FontWeight.bold,
                          color: accentColor),
                    ),

                    /// children: The widgets that are displayed when the tile is expanded.
                    children: [
                      /// customLT: A custom list tile widget from CustomFields.
                      const CustomFields().customLT(
                          CupertinoIcons.exclamationmark_circle_fill,
                          "Inspection Issue", () {
                        /// Navigator.push: Pushes a new route onto the navigator.
                        Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const Inspection()));
                      }),

                      /// customLT: A custom list tile widget from CustomFields.
                      const CustomFields().customLT(
                          CupertinoIcons.arrow_down_right_circle_fill,
                          "Inspection Receive", () {
                        /// Navigator.push: Pushes a new route onto the navigator.
                        Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const InspectionReceive()));
                      }),
                    ],
                  ),
                  ExpansionTile(
                    // Leading: Displays an icon at the start of the tile
                    leading: Icon(
                      CupertinoIcons.layers_fill,
                      color: Colors.yellow.shade800,
                      size: 24.0,
                    ),
                    // Title: Primary content of the expansion tile
                    title: const Text(
                      "Master Pages",
                      // Style: Defines text appearance
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color:
                            accentColor, // Assuming accentColor is similar to primary color
                      ),
                    ),
                    // Initially collapsed state
                    initiallyExpanded: false,
                    // Children: Widgets displayed when tile is expanded
                    children: [
                      // Polish Color
                      const CustomFields().customLT(
                        CupertinoIcons.paintbrush_fill,
                        "Polish Color",
                        () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const PolishColorPage()),
                          );
                        },
                      ),
                      // Stone Color
                      const CustomFields().customLT(
                        CupertinoIcons.drop_fill,
                        "Stone Color",
                        () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const StoneColorPage()),
                          );
                        },
                      ),
                      const CustomFields().customLT(
                        CupertinoIcons.layers_alt,
                        "Category",
                            () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const CategoryMasterPage()),
                          );
                        },
                      ),
                      // Stock Counter
                      const CustomFields().customLT(
                        CupertinoIcons.number_circle_fill,
                        "Stock Counter",
                        () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const StockCounterPage()),
                          );
                        },
                      ),
                      // Product Type
                      const CustomFields().customLT(
                        CupertinoIcons.tag_fill,
                        "Product Type",
                        () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const ProductTypePage()),
                          );
                        },
                      ),

                      // City
                      const CustomFields().customLT(
                        CupertinoIcons.location_fill,
                        "City",
                        () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const CityMasterPage(),
                            ),
                          );
                        },
                      ),
                      // Product Name
                      const CustomFields().customLT(
                        CupertinoIcons.cube_box_fill,
                        "Product Name",
                        () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const ProductNameMaster()),
                          );
                        },
                      ),
                      const CustomFields().customLT(
                        CupertinoIcons.cube_box_fill,
                        "Size Master",
                            () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const SizePage()),
                          );
                        },
                      ),
                      // Sub Product Name
                      const CustomFields().customLT(
                        CupertinoIcons.cube_fill,
                        "Sub Product Name",
                        () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const SubProductMaster()),
                          );
                        },
                      ),
                      // Design Master
                      const CustomFields().customLT(
                        CupertinoIcons.pencil_ellipsis_rectangle,
                        "Design Master",
                        () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const DesignMasterPage()),
                          );
                        },
                      ),
                      const CustomFields().customLT(
                        CupertinoIcons.pencil_ellipsis_rectangle,
                        "Design Master List",
                            () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const Designmasterlist()),
                          );
                        },
                      ),

                      const CustomFields().customLT(
                        Icons.keyboard_command_key,
                        "Karat Master",
                            () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const KaratMasterPage()),
                          );
                        },
                      ),
                    ],
                  ),

                  /// customLT: A custom list tile widget from CustomFields.
                  const CustomFields()
                      .customLT(Icons.password, "Change Password", () {
                    /// Navigator.push: Pushes a new route onto the navigator.
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const ChangePassword()));
                  }),

                  /// customLT: A custom list tile widget from CustomFields.
                  const CustomFields().customLT(Icons.logout, "Logout", () {
                    /// Navigator.pushReplacement: Replaces the current route with a new one.
                    sp.setBool("login", false);
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const LoginScreen(),
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),

          /// Divider: A thin horizontal line, with padding on either side.
          const Divider(height: 5, color: Color(0xFFD4AC5E)),

          /// Padding: A widget that insets its child by the given padding.
          Padding(
            /// padding: The amount of space to inset the child.
            padding: const EdgeInsets.all(10.0),

            /// child: The widget below this widget in the tree.
            child: Container(
              /// width: Sets the width of the container to fill available space.
              width: double.infinity,

              /// decoration: Provides visual decoration for the container.
              decoration: BoxDecoration(
                /// color: The background color of the container.
                color: Colors.black,

                /// borderRadius: Rounds the corners of the container.
                borderRadius: BorderRadius.circular(15),
              ),

              /// padding: Adds padding around the content inside the container.
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),

              /// child: The widget below this widget in the tree.
              child: Column(
                /// children: The list of widgets to display in the column.
                children: [
                  /// Image.asset: Displays an image from the asset bundle.
                  Image.asset(
                    'assets/images/app_icon.png',

                    /// height: The height of the image, responsive to screen size.
                    height: isLargeScreen ? 70 : 60,
                  ),

                  /// SizedBox: A box with a specified size.
                  const SizedBox(height: 6),

                  /// Text: A widget that displays a string of text.
                  Text(
                    /// "Version $_version": The text content displaying the app version.
                    "Version $_version",

                    /// style: The style to use for the text.
                    style: TextStyle(
                      /// color: The color of the text.
                      color: Colors.white70,

                      /// fontSize: The size of the font, responsive to screen size.
                      fontSize: isLargeScreen ? 16 : 14,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
