import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../core/models/user_health_data.dart';
import '../../core/services/auth_service.dart';
import '../home/dashboard_screen.dart';


class ProfileSetupScreen extends StatefulWidget {
  const ProfileSetupScreen({super.key});

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _heightController = TextEditingController();
  final _weightController = TextEditingController();
  final _cycleLengthController = TextEditingController(text: '28');
  final _pinController = TextEditingController();


  DateTime _selectedDate = DateTime.now();
  final List<String> _conditions = [];

  bool _isLoading = false;

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  void _submit() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      final user = UserHealthData(
        name: _nameController.text,
        height: double.parse(_heightController.text),
        weight: double.parse(_weightController.text),
        lastMenstrualPeriod: _selectedDate,
        cycleLength: int.parse(_cycleLengthController.text),
        conditions: _conditions,
      );

      final authService = Provider.of<AuthService>(context, listen: false);

      if (!mounted) return;

      bool success = await authService.register(user, _pinController.text);

      setState(() {
        _isLoading = false;
      });

      if (success && mounted) {
        // Navigate directly to dashboard
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const DashboardScreen()),
          (route) => false,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Setup Your Profile")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text("Personal Info", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Name', border: OutlineInputBorder()),
                validator: (v) => v!.isEmpty ? 'Please enter name' : null,
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _heightController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Height (cm)', border: OutlineInputBorder()),
                      validator: (v) => v!.isEmpty ? 'Req.' : null,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextFormField(
                      controller: _weightController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Weight (kg)', border: OutlineInputBorder()),
                      validator: (v) => v!.isEmpty ? 'Req.' : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              const Text("Cycle History", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              ListTile(
                 title: Text("Last Period Start: ${DateFormat.yMMMd().format(_selectedDate)}"),
                 trailing: const Icon(Icons.calendar_today),
                 shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8), side: const BorderSide(color: Colors.grey)),
                 onTap: () => _selectDate(context),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _cycleLengthController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Average Cycle Length (Days)', border: OutlineInputBorder()),
                 validator: (v) => v!.isEmpty ? 'Req.' : null,
              ),
              
              const SizedBox(height: 20),
              const Text("Health Conditions", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
               Wrap(
                spacing: 8.0,
                children: ['PCOS', 'PCOD', 'Thyroid', 'Diabetes', 'None'].map((condition) {
                  final isSelected = _conditions.contains(condition);
                  return FilterChip(
                    label: Text(condition),
                    selected: isSelected,
                    onSelected: (bool selected) {
                      setState(() {
                        if (selected) {
                          if (condition == 'None') {
                            _conditions.clear();
                          } else {
                            _conditions.remove('None');
                          }
                          _conditions.add(condition);
                        } else {
                          _conditions.remove(condition);
                        }
                      });
                    },
                  );
                }).toList(),
              ),

              const SizedBox(height: 20),
              const Text("Security & AI", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              TextFormField(
                controller: _pinController,
                keyboardType: TextInputType.number,
                 maxLength: 4,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Create a 4-digit PIN', border: OutlineInputBorder()),
                validator: (v) => v!.length != 4 ? 'Must be 4 digits' : null,
              ),


              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: Colors.pinkAccent
                  ),
                  child: _isLoading ? const CircularProgressIndicator() : const Text("Complete Setup", style: TextStyle(color: Colors.white)),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}
