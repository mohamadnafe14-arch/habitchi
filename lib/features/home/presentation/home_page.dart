import 'package:habitchi/app/theme/widgets/theme_selector.dart';
import 'package:habitchi/features/home/presentation/widgets/home_empty_card.dart';
import 'package:habitchi/features/home/presentation/widgets/home_header.dart';
import 'package:material_ui/material_ui.dart';

/// M0 placeholder home screen; no habit features are implemented yet.
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: const <Widget>[
              HomeHeader(),
              SizedBox(height: 24),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: ThemeSelector(),
              ),
              SizedBox(height: 24),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: HomeEmptyCard(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
