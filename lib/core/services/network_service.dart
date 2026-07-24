// ignore_for_file: unintended_html_in_doc_comment, unused_element
import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:bhagwatiadmin/core/widgets/forms/custom_fields.dart';



/// Global boolean indicating if the device is currently connected to the internet.
bool connectedToInternet = false;
/// A flag to prevent showing multiple network dialogs simultaneously.
bool _dialogShown = false; // Flag to prevent multiple dialogs

/// A constant color representing a deep brown, typically from a logo.
const Color primaryColor = Color(0xFF5D3B1F); // Deep brown from logo
/// A constant color representing a gold accent, typically from a logo.
const Color accentColor = Color(0xFFD4AC5E); // Gold from logo

/// Displays a customizable AlertDialog to the user.
///
/// @param title: The title of the dialog. Can be empty if no title is needed.
/// @param content: The main message content of the dialog.
/// @param context: The BuildContext to show the dialog in.
/// @return Future<void>: A future that completes when the dialog is dismissed.
Future<void> raiseDialog(String title, String content, BuildContext context) => showDialog(
  /// context: The BuildContext to show the dialog in.
  context: context,
  /// builder: The builder function to create the dialog's content.
  builder: (_) => AlertDialog(
    /// backgroundColor: The background color of the dialog.
    backgroundColor: Colors.white,
    /// shape: The shape of the dialog's border.
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    /// title: The title of the dialog, displayed only if not empty.
    title: title.isEmpty
        ? null
        : Text(title, style: GoogleFonts.poppins(color: primaryColor, fontSize: 20, fontWeight: FontWeight.bold)),
    /// content: The content of the dialog.
    content: Text(content, style: GoogleFonts.poppins(color: Colors.black87, fontSize: 16)),
    /// actions: Widgets to display at the bottom of the dialog.
    actions: [
      /// TextButton: A material design button with no fill color.
      TextButton(
        /// onPressed: Callback when the button is pressed.
        onPressed: () {
          /// Navigator.pop: Pops the current route off the navigator.
          Navigator.pop(context);
          /// _dialogShown: Resets the dialog shown flag.
          _dialogShown = false;
        },
        /// style: Defines the visual properties of the button.
        style: TextButton.styleFrom(
          /// backgroundColor: The background color of the button.
            backgroundColor: brownColor,
            /// padding: The padding around the button's child.
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
            /// shape: The shape of the button's material.
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
        /// child: The widget below this widget in the tree.
        child:
        Text("OK", style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white)),
      ),
    ],
  ),
);

// <- Update this import to your actual file path

/// A singleton class to check and monitor network connectivity.
class NetworkCheck {
  /// Private constructor for the singleton pattern.
  NetworkCheck._internal();

  /// The single instance of the [NetworkCheck] class.
  static final NetworkCheck _instance = NetworkCheck._internal();

  /// Factory constructor to return the singleton instance.
  factory NetworkCheck() => _instance;

  /// An instance of [Connectivity] to check network status.
  final Connectivity _connectivity = Connectivity();
  /// A subscription to listen for changes in connectivity status.
  StreamSubscription<ConnectivityResult>? _subscription;
  /// The current network connectivity status.
  ConnectivityResult _currentStatus = ConnectivityResult.none;
  /// A flag to prevent multiple dialogs from being shown.
  bool _dialogShown = false;

  /// Initializes the network check, performs an initial check, and sets up a listener for connectivity changes.
  ///
  /// If not connected, it automatically raises a dialog.
  ///
  /// @param context: The BuildContext to show dialogs in.
  /// @return void
  void initialize(BuildContext context) async {
    // Initial check
    /// checkConnection: Checks the current network connection status.
    final connected = await checkConnection();
    /// Checks if not connected, no dialog is shown, and the context is mounted.
    if (!connected && !_dialogShown && context.mounted) {
      /// _dialogShown: Sets the flag to true as a dialog is about to be shown.
      _dialogShown = true;
      /// raiseDialog: Displays an alert dialog to the user.
      raiseDialog("Network", "You are not connected to Internet!", context);
    }

    // Start listening
    /// _connectivity.onConnectivityChanged: A stream that provides updates on the connectivity status.
    _subscription = _connectivity.onConnectivityChanged.listen((ConnectivityResult result) {
      /// _currentStatus: Updates the current connectivity status.
      _currentStatus = result;
      /// Checks if the result is none (no connection), no dialog is shown, and the context is mounted.
      if (result == ConnectivityResult.none && !_dialogShown && context.mounted) {
        /// _dialogShown: Sets the flag to true as a dialog is about to be shown.
        _dialogShown = true;
        /// raiseDialog: Displays an alert dialog to the user.
        raiseDialog("Network", "You are not connected to Internet!", context);
      } else if (result != ConnectivityResult.none) {
        /// _dialogShown: Resets the flag if connection is restored.
        _dialogShown = false;
      }
    });
  }

  /// Cancels the network connectivity subscription.
  ///
  /// This should be called when the [NetworkCheck] instance is no longer needed
  /// to prevent memory leaks.
  ///
  /// @param None
  /// @return void
  void dispose() {
    /// _subscription?.cancel(): Cancels the stream subscription if it exists.
    _subscription?.cancel();
    /// _subscription: Sets the subscription to null.
    _subscription = null;
  }

  /// Performs a one-time check of the current network connection status.
  ///
  /// @param None
  /// @return Future<bool>: A future that resolves to true if connected to the internet, false otherwise.
  Future<bool> checkConnection() async {
    /// _connectivity.checkConnectivity(): Checks the current connectivity status.
    final result = await _connectivity.checkConnectivity();
    /// _currentStatus: Updates the current connectivity status.
    _currentStatus = result;
    /// Returns true if the result is not 'none', indicating a connection.
    return result != ConnectivityResult.none;
  }

  /// Synchronously retrieves the latest known network connectivity status.
  ///
  /// Note: This provides a best-effort, potentially stale status. For an
  /// up-to-date check, use [checkConnection].
  ///
  /// @param None
  /// @return bool: True if the latest known status indicates a connection, false otherwise.
  bool isConnected() {
    /// _currentStatus: Returns true if the current status is not 'none'.
    return _currentStatus != ConnectivityResult.none;
  }
}

