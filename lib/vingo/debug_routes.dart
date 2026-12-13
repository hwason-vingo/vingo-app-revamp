import 'package:flutter/widgets.dart';

/// Inner pages reachable with the web deep link `?page=<id>` (QA screenshots). Each area adds its
/// own pages here: the key is a short id, the value builds the page with demo data.
final Map<String, Widget Function(BuildContext)> debugPages = {
  ...homeDebugPages,
  ...eventsDebugPages,
  ...bidDebugPages,
  ...checkoutDebugPages,
};

// Filled in by each area (keep these as the only edits to this file).
final Map<String, Widget Function(BuildContext)> homeDebugPages = {};
final Map<String, Widget Function(BuildContext)> eventsDebugPages = {};
final Map<String, Widget Function(BuildContext)> bidDebugPages = {};
final Map<String, Widget Function(BuildContext)> checkoutDebugPages = {};
