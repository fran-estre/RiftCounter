import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

import 'core/colors.dart';
import 'screens/home_page.dart';

class RiftApp extends StatelessWidget {
  const RiftApp({super.key});
  @override
  Widget build(BuildContext context) {
    final base = ThemeData.dark(useMaterial3: true);
    return MaterialApp(
      title: 'Contador Riftbound',
      debugShowCheckedModeBanner: false,
      theme: base.copyWith(
        scaffoldBackgroundColor: kBg,
        colorScheme: base.colorScheme.copyWith(primary: kGold, surface: kBg2),
        textTheme: GoogleFonts.interTextTheme(base.textTheme)
            .apply(bodyColor: kInk, displayColor: kInk),
      ),
      home: const HomePage(),
    );
  }
}
