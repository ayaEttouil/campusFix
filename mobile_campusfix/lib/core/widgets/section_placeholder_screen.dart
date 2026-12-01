import 'package:material_ui/material_ui.dart';

import 'empty_view.dart';

class SectionPlaceholderScreen extends StatelessWidget {
  const SectionPlaceholderScreen({
    super.key,
    required this.titre,
    required this.message,
    required this.icone,
  });

  final String titre;
  final String message;
  final IconData icone;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(titre)),
      body: EmptyView(
        title: titre,
        message: message,
        icon: icone,
      ),
    );
  }
}
