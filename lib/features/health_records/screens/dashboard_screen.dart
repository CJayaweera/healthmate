import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../providers/health_provider.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late final String today;

  @override
  void initState() {
    super.initState();
    today = DateFormat('yyyy-MM-dd').format(DateTime.now());

    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<HealthProvider>(context, listen: false).loadAll();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<HealthProvider>(context);

    final todayWater = provider.records
        .where((r) => r.date == today)
        .fold<int>(0, (sum, r) => sum + r.water);

    final todaySteps = provider.records
        .where((r) => r.date == today)
        .fold<int>(0, (sum, r) => sum + r.steps);

    final todayCalories = provider.records
        .where((r) => r.date == today)
        .fold<int>(0, (sum, r) => sum + r.calories);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'HealthMate Dashboard',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: () => Navigator.pushNamed(context, '/list'),
            icon: const Icon(Icons.history),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.pushNamed(context, '/add'),
        child: const Icon(Icons.add),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await provider.loadAll();
        },
        child: ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            _buildHeader(),
            const SizedBox(height: 20),
            _buildStatsRow(todayWater, todaySteps, todayCalories),
            const SizedBox(height: 28),
            const Text(
              'Recent Records',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            provider.loading
                ? const Center(
                    child: Padding(
                    padding: EdgeInsets.only(top: 40),
                    child: CircularProgressIndicator(),
                  ))
                : _buildRecentList(provider),
          ],
        ),
      ),
    );
  }

  // --- UI Components ---------------------------------------------------------

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: LinearGradient(
          colors: [
            Colors.blue.shade400,
            Colors.blue.shade700,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Today",
            style: TextStyle(
              fontSize: 16,
              color: Colors.white.withOpacity(0.9),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            DateFormat.yMMMMd().format(DateTime.now()),
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsRow(int water, int steps, int calories) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _statCard("Water", "$water ml", Icons.water_drop, Colors.blue),
        _statCard("Steps", "$steps", Icons.directions_walk, Colors.green),
        _statCard("Calories", "$calories kcal", Icons.local_fire_department,
            Colors.orange),
      ],
    );
  }

  Widget _statCard(String title, String value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 18),
        margin: const EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              blurRadius: 6,
              offset: const Offset(0, 3),
              color: Colors.black12,
            )
          ],
        ),
        child: Column(
          children: [
            Icon(icon, size: 34, color: color),
            const SizedBox(height: 8),
            Text(
              title,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text(
              value,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentList(HealthProvider provider) {
    final recs = provider.records.take(5).toList();

    if (recs.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.only(top: 50),
          child: Text("No records yet.", style: TextStyle(fontSize: 16)),
        ),
      );
    }

    return Column(
      children: recs.map((r) {
        return Card(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: ListTile(
            leading: CircleAvatar(
              child: Text(
                r.date.substring(8), // only day
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            title: Text(r.date),
            subtitle: Text(
              "${r.steps} steps • ${r.calories} kcal • ${r.water} ml",
            ),
          ),
        );
      }).toList(),
    );
  }
}
