import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'features/health_records/providers/health_provider.dart';
import 'features/health_records/screens/dashboard_screen.dart';
import 'features/health_records/screens/add_record_screen.dart';
import 'features/health_records/screens/records_list_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const HealthMateApp());
}

class HealthMateApp extends StatelessWidget {
  const HealthMateApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => HealthProvider()),
      ],
      child: MaterialApp(
        title: 'HealthMate',
        theme: ThemeData(
          primarySwatch: Colors.blue,
        ),
        initialRoute: '/',
        routes: {
          '/': (_) => const DashboardScreen(),
          '/add': (_) => const AddRecordScreen(),
          '/list': (_) => const RecordsListScreen(),
        },
      ),
    );
  }
}
