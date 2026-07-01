import 'package:flutter/material.dart';
import 'package:athletiq/services/api_service.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  Map<String, dynamic>? stats;
  List<dynamic>? users;
  bool isLoading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    setState(() {
      isLoading = true;
      error = null;
    });

    try {
      final results = await Future.wait([
        AdminApiService.fetchStats(),
        AdminApiService.fetchUsers(),
      ]);

      if (mounted) {
        setState(() {
          stats = results[0] as Map<String, dynamic>?;
          users = results[1] as List<dynamic>?;
          isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          error = "Failed to load admin data: $e";
          isLoading = false;
        });
      }
    }
  }

  Future<void> _confirmDeleteUser(int userId, String email) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF111111),
        title: const Text("DELETE ACCOUNT?", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        content: Text("Are you sure you want to permanently delete $email? This action cannot be undone.", 
          style: const TextStyle(color: Colors.white70)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("CANCEL", style: TextStyle(color: Colors.white60)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("DELETE", style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final success = await AdminApiService.removeUser(userId);
      if (!mounted) return;
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("User deleted successfully"), backgroundColor: Colors.green),
        );
        _fetchData();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Failed to delete user"), backgroundColor: Colors.red),
        );
      }
    }
  }

  Future<void> _showUserLogs(int userId, String email) async {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF111111),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => _UserLogsViewer(userId: userId, email: email),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text("ADMIN DASHBOARD", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.limeAccent),
            onPressed: _fetchData,
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.limeAccent))
          : error != null
              ? Center(child: Text(error!, style: const TextStyle(color: Colors.red)))
              : RefreshIndicator(
                  onRefresh: _fetchData,
                  color: Colors.limeAccent,
                  backgroundColor: const Color(0xFF111111),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildStatsGrid(),
                        const SizedBox(height: 30),
                        const Text(
                          "REGISTERED ATHLETES",
                          style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 10),
                        _buildUserList(),
                      ],
                    ),
                  ),
                ),
    );
  }

  Widget _buildStatsGrid() {
    if (stats == null) return const SizedBox();

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 15,
      crossAxisSpacing: 15,
      childAspectRatio: 1.5,
      children: [
        _buildStatCard("Total Users", stats!["total_users"].toString(), Icons.people),
        _buildStatCard("Premium Users", stats!["premium_users"].toString(), Icons.star, Colors.amber),
        _buildStatCard("Readiness Logs", stats!["total_readiness_logs"].toString(), Icons.analytics_outlined),
        _buildStatCard("Training Logs", stats!["total_training_sessions"].toString(), Icons.fitness_center),
      ],
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, [Color? color]) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF111111),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color ?? Colors.limeAccent, size: 24),
          const SizedBox(height: 8),
          Text(value, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
          Text(label, style: const TextStyle(color: Colors.white60, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildUserList() {
    if (users == null || users!.isEmpty) {
      return const Center(child: Text("No users found", style: TextStyle(color: Colors.white70)));
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: users!.length,
      separatorBuilder: (_, __) => const Divider(color: Colors.white10),
      itemBuilder: (context, index) {
        final user = users![index];
        final bool isPrem = user["is_premium"] ?? false;
        final bool isAdmin = user["is_admin"] ?? false;
        final int userId = user["id"];
        final String email = user["email"];

        return ListTile(
          contentPadding: EdgeInsets.zero,
          leading: CircleAvatar(
            backgroundColor: Colors.white10,
            child: Text(
              email[0].toUpperCase(),
              style: const TextStyle(color: Colors.limeAccent),
            ),
          ),
          title: Row(
            children: [
              Expanded(child: Text(email, style: const TextStyle(color: Colors.white))),
              if (isAdmin) const Icon(Icons.security, color: Colors.blueAccent, size: 16),
              if (isPrem) const Icon(Icons.star, color: Colors.amber, size: 16),
            ],
          ),
          subtitle: Text(
            "Joined: ${user["created_at"].toString().split('T')[0]}",
            style: const TextStyle(color: Colors.white54, fontSize: 12),
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: const Icon(Icons.list_alt, color: Colors.white60, size: 20),
                onPressed: () => _showUserLogs(userId, email),
                tooltip: "View Logs",
              ),
              if (!isAdmin)
              IconButton(
                icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 20),
                onPressed: () => _confirmDeleteUser(userId, email),
                tooltip: "Delete User",
              ),
            ],
          ),
        );
      },
    );
  }
}

class _UserLogsViewer extends StatelessWidget {
  final int userId;
  final String email;

  const _UserLogsViewer({required this.userId, required this.email});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.8,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "LOGS: ${email.toUpperCase()}",
                style: const TextStyle(color: Colors.limeAccent, fontWeight: FontWeight.bold, fontSize: 16),
              ),
              IconButton(
                icon: const Icon(Icons.close, color: Colors.white),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const Divider(color: Colors.white24),
          Expanded(
            child: FutureBuilder<Map<String, dynamic>?>(
              future: AdminApiService.fetchUserLogs(userId),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator(color: Colors.limeAccent));
                }
                
                if (snapshot.hasError || snapshot.data == null) {
                  return const Center(child: Text("Error loading logs", style: TextStyle(color: Colors.redAccent)));
                }

                final data = snapshot.data!;
                final readinessLogs = data["readiness_logs"] as List;
                final trainingSessions = data["training_sessions"] as List;

                if (readinessLogs.isEmpty && trainingSessions.isEmpty) {
                  return const Center(child: Text("No logs found for this athlete", style: TextStyle(color: Colors.white54)));
                }

                return ListView(
                  children: [
                    if (readinessLogs.isNotEmpty) ...[
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 10),
                        child: Text("READINESS HISTORY", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      ),
                      ...readinessLogs.map((log) => _buildLogTile(
                            "${log["created_at"].split('T')[0]}",
                            "Score: ${log["readiness_score"]}",
                            "CNS: ${log["cns_score"]}",
                            Icons.analytics,
                          )),
                    ],
                    if (trainingSessions.isNotEmpty) ...[
                      const SizedBox(height: 20),
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 10),
                        child: Text("TRAINING SESSIONS", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      ),
                      ...trainingSessions.map((sess) => _buildLogTile(
                            "${sess["created_at"].split('T')[0]}",
                            "${sess["workout_type"]} | ${sess["duration"]} min",
                            "RPE: ${sess["rpe"]}",
                            Icons.fitness_center,
                          )),
                    ],
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLogTile(String date, String title, String subtitle, IconData icon) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: Icon(icon, color: Colors.limeAccent, size: 24),
        title: Text(title, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle, style: const TextStyle(color: Colors.white54, fontSize: 12)),
        trailing: Text(date, style: const TextStyle(color: Colors.white30, fontSize: 11)),
      ),
    );
  }
}
