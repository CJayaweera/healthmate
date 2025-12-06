import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../providers/health_provider.dart';
import '../models/health_record.dart';

class RecordsListScreen extends StatefulWidget {
  const RecordsListScreen({super.key});

  @override
  State<RecordsListScreen> createState() => _RecordsListScreenState();
}

class _RecordsListScreenState extends State<RecordsListScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Load records
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<HealthProvider>(context, listen: false).loadAll();
    });
  }

  void _search() {
    final text = _searchController.text.trim();
    final provider = Provider.of<HealthProvider>(context, listen: false);

    if (text.isEmpty) {
      provider.loadAll();
    } else {
      String? formatted;
      try {
        final dt = DateFormat.yMd().parseLoose(text);
        formatted = DateFormat('yyyy-MM-dd').format(dt);
      } catch (_) {
        formatted = text;
      }
      provider.loadAll(date: formatted);
    }
  }

  void _showEditSheet(BuildContext context, HealthRecord record) {
    final stepsController =
        TextEditingController(text: record.steps.toString());
    final caloriesController =
        TextEditingController(text: record.calories.toString());
    final waterController =
        TextEditingController(text: record.water.toString());

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) {
        return Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 50,
                height: 5,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              const SizedBox(height: 20),
              Text("Edit Record",
                  style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 20),
              _buildEditField("Steps", stepsController, Icons.directions_walk),
              const SizedBox(height: 12),
              _buildEditField(
                  "Calories", caloriesController, Icons.local_fire_department),
              const SizedBox(height: 12),
              _buildEditField("Water (ml)", waterController, Icons.water_drop),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10))),
                  onPressed: () {
                    final updated = HealthRecord(
                      id: record.id,
                      date: record.date,
                      steps: int.tryParse(stepsController.text) ?? record.steps,
                      calories: int.tryParse(caloriesController.text) ??
                          record.calories,
                      water: int.tryParse(waterController.text) ?? record.water,
                    );

                    Navigator.pop(context);
                    Provider.of<HealthProvider>(context, listen: false)
                        .updateRecord(updated);
                  },
                  child: const Text("Save Changes"),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildEditField(
      String label, TextEditingController controller, IconData icon) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: Colors.blue),
        filled: true,
        fillColor: Colors.blue.shade50.withOpacity(0.3),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, HealthRecord record) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Delete Record"),
        content: const Text("Are you sure you want to delete this record?"),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text("Cancel")),
          FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text("Delete")),
        ],
      ),
    );

    if (ok == true) {
      Provider.of<HealthProvider>(context, listen: false)
          .deleteRecord(record.id!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<HealthProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Health Records'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // SEARCH BAR
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  const Icon(Icons.search, color: Colors.grey),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      decoration: const InputDecoration(
                          hintText: 'Search date (yyyy-MM-dd)',
                          border: InputBorder.none),
                      onSubmitted: (_) => _search(),
                    ),
                  ),
                  if (_searchController.text.isNotEmpty)
                    GestureDetector(
                        onTap: () {
                          _searchController.clear();
                          _search();
                        },
                        child: const Icon(Icons.clear, color: Colors.grey))
                ],
              ),
            ),
          ),

          // Record List
          Expanded(
            child: provider.loading
                ? const Center(child: CircularProgressIndicator())
                : provider.records.isEmpty
                    ? const Center(
                        child: Text(
                          "No records found",
                          style: TextStyle(fontSize: 16, color: Colors.grey),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        itemCount: provider.records.length,
                        itemBuilder: (context, index) {
                          final r = provider.records[index];
                          return _buildRecordCard(r);
                        },
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecordCard(HealthRecord r) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
      margin: const EdgeInsets.only(bottom: 12),
      child: Card(
        elevation: 1.5,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        child: ListTile(
          contentPadding: const EdgeInsets.all(12),
          title: Text(
            r.date,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 6.0),
            child: Row(
              children: [
                const Icon(Icons.directions_walk, size: 18, color: Colors.blue),
                const SizedBox(width: 6),
                Text("${r.steps}  "),
                const Icon(Icons.local_fire_department,
                    size: 18, color: Colors.red),
                const SizedBox(width: 6),
                Text("${r.calories}  "),
                const Icon(Icons.water_drop, size: 18, color: Colors.teal),
                const SizedBox(width: 6),
                Text("${r.water} ml"),
              ],
            ),
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: const Icon(Icons.edit, color: Colors.blue),
                onPressed: () => _showEditSheet(context, r),
              ),
              IconButton(
                icon: const Icon(Icons.delete, color: Colors.red),
                onPressed: () => _confirmDelete(context, r),
              )
            ],
          ),
        ),
      ),
    );
  }
}
