import 'package:flutter/material.dart';

import 'book_panel_state.dart';

class BookPanel extends StatefulWidget {
  const BookPanel(this.tab, {super.key});
  final int tab;
  @override
  State<BookPanel> createState() => BookPanelState();
}
