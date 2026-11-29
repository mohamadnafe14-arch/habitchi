import 'package:material_ui/material_ui.dart';

/// Simple scaffold used by M0 stub destinations and the 404 route.
class PlaceholderPage extends StatelessWidget {
  const PlaceholderPage({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Text(
          '$title is coming in a later milestone.',
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
