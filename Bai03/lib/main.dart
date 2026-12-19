import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'container_dimension_controller.dart';
import 'pages.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => ContainerDimensionController(),
      child: MaterialApp(
        initialRoute: '/',
        routes: {
          '/': (context) => const Page1(),
          '/second': (context) => const Page2(),
          '/third': (context) => const Page3(),
        },
      ),
    );
  }
}
