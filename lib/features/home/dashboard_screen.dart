import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/services/auth_service.dart';
import '../../core/services/cycle_calculator.dart';
import '../recommendations/diet_screen.dart';
import '../recommendations/exercise_screen.dart';
import '../auth/login_screen.dart';
import 'chat_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context);
    final user = authService.currentUser;

    if (user == null) {
      return const Center(child: Text("Error: No User Data"));
    }

    // Calculate Cycle Data
    final currentDay = CycleCalculator.getCurrentCycleDay(user.lastMenstrualPeriod);
    final phase = CycleCalculator.getPhase(currentDay, user.cycleLength);
    final nextPeriodDays = CycleCalculator.getDaysUntilNextPeriod(user.lastMenstrualPeriod, user.cycleLength);
    final phaseDesc = CycleCalculator.getPhaseDescription(phase);

    return Scaffold(
      appBar: AppBar(
        title: Text("Hi, ${user.name}"),
        actions: [
          IconButton(
            icon: const Icon(Icons.exit_to_app),
            onPressed: () {
               authService.logout();
               Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const LoginScreen()), (r) => false);
            },
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Cycle Summary Card
            _buildSummaryCard(phase, currentDay, nextPeriodDays, phaseDesc),
            const SizedBox(height: 20),
            
            // Health Stats Row
            Row(
              children: [
                Expanded(child: _buildInfoCard("BMI", user.bmi.toStringAsFixed(1), Icons.monitor_weight)),
                const SizedBox(width: 10),
                Expanded(child: _buildInfoCard("Cycle Day", "$currentDay", Icons.calendar_today)),
              ],
            ),
            const SizedBox(height: 20),

            // BMI Image and Status
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: Colors.grey[100],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.asset(
                  'assets/BMI.jpg',
                  width: double.infinity,
                  fit: BoxFit.contain,
                ),
              ),
            ),
            const SizedBox(height: 10),
            _buildBMIStatus(user.bmi),
            const SizedBox(height: 20),

            // Mensurational Exercise Section
            const Text("Mensurational Exercise", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: Colors.grey[100],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.asset(
                  'assets/pcos_exercise.jpg',
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Mensurational Diet Section
            const Text("Mensurational Diet", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: Colors.grey[100],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.asset(
                  'assets/Diet/HeartyChickenLentilSoup.jpg',
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: Colors.grey[100],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.asset(
                  'assets/Diet/Oatmeal.jpg',
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(height: 20),

            // AI Recommendations Section
            const Text("AI Companion", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            _buildActionCard(
              context, 
              "Get Diet Plan", 
              "Personalized nutrition for the $phase", 
              Icons.restaurant_menu, 
              Colors.green,
              () => Navigator.push(context, MaterialPageRoute(builder: (_) => DietScreen(phase: phase, user: user)))
            ),
            const SizedBox(height: 10),
            _buildActionCard(
              context, 
              "Get Exercise Tips", 
              "Safe workouts for your condition", 
              Icons.fitness_center, 
              Colors.orange,
              () => Navigator.push(context, MaterialPageRoute(builder: (_) => ExerciseScreen(phase: phase, user: user)))
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(context, MaterialPageRoute(builder: (_) => ChatScreen(user: user, phase: phase)));
        },
        label: const Text("Chat with AI"),
        icon: const Icon(Icons.chat),
        backgroundColor: Colors.pinkAccent,
        foregroundColor: Colors.white,
      ),
    );
  }

  Widget _buildSummaryCard(String phase, int day, int nextDays, String desc) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      color: Colors.pinkAccent,
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(phase, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(20)),
                  child: Text("Day $day", style: const TextStyle(color: Colors.white)),
                )
              ],
            ),
            const SizedBox(height: 10),
            Text(desc, style: const TextStyle(color: Colors.white, fontSize: 16)),
            const SizedBox(height: 20),
            Text(
              "Next Period in $nextDays days", 
              style: const TextStyle(color: Colors.white70, fontSize: 14, fontStyle: FontStyle.italic)
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard(String title, String value, IconData icon) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
             Icon(icon, size: 30, color: Colors.pinkAccent),
             const SizedBox(height: 10),
             Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
             Text(title, style: const TextStyle(color: Colors.grey)),
          ],
        ),
      ),
    );
  }

  Widget _buildActionCard(BuildContext context, String title, String subtitle, IconData icon, Color color, VoidCallback onTap) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: CircleAvatar(backgroundColor: color.withValues(alpha: 0.2), child: Icon(icon, color: color)),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
      ),
    );
  }

  Widget _buildBMIStatus(double bmi) {
    String status;
    Color statusColor;

    if (bmi < 18.5) {
      status = "Underweight";
      statusColor = Colors.blue;
    } else if (bmi < 25) {
      status = "Normal";
      statusColor = Colors.green;
    } else if (bmi < 30) {
      status = "Overweight";
      statusColor = Colors.orange;
    } else {
      status = "Obese";
      statusColor = Colors.red;
    }

    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.monitor_weight, color: statusColor, size: 28),
            const SizedBox(width: 10),
            Text(
              "BMI Status: $status",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: statusColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
