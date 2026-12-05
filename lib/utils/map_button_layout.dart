import 'package:material_ui/material_ui.dart';

/// Horizontal distance between two columns of map buttons.
const double mapButtonColumnOffset = 64;

/// Whether the screen is too short (phones in landscape) to stack all map
/// buttons in one column without running into the search bar. The upper buttons
/// then go in a second column, left of the first.
bool useTwoMapButtonColumns(BuildContext context) =>
    MediaQuery.sizeOf(context).height < 600;
