import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../auth/login_screen.dart';
import 'admin_books_screen.dart';
import 'admin_orders_screen.dart';
import 'admin_users_screen.dart';
import 'admin_reports_screen.dart';

const Color primaryOrange = Color(0xFFE76F20);
const Color lightOrange = Color(0xFFFFE9DC);
const Color pageBackground = Color(0xFFF8F7FC);

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() =>
      _AdminDashboardScreenState();
}

class _AdminDashboardScreenState
    extends State<AdminDashboardScreen> {
  final supabase = Supabase.instance.client;

  bool loading = true;

  int totalBooks = 0;
  int totalOrders = 0;
  int pendingOrders = 0;
  int totalUsers = 0;

  double totalSales = 0;

  @override
  void initState() {
    super.initState();
    loadDashboard();
  }

  // =========================================================
  // LOAD DASHBOARD DATA
  // =========================================================

  Future<void> loadDashboard() async {
    setState(() {
      loading = true;
    });

    try {
      final booksResponse =
      await supabase.from('books').select('id');

      final ordersResponse =
      await supabase.from('orders').select('id');

      final pendingResponse = await supabase
          .from('orders')
          .select('id')
          .eq('status', 'pending');

      final usersResponse =
      await supabase.from('profiles').select('id');

      final salesResponse =
      await supabase.from('orders').select('total_amount');

      double sales = 0;

      for (final order in salesResponse) {
        final amount = order['total_amount'];

        if (amount is num) {
          sales += amount.toDouble();
        } else if (amount != null) {
          sales += double.tryParse(
            amount.toString(),
          ) ??
              0;
        }
      }

      if (!mounted) return;

      setState(() {
        totalBooks = booksResponse.length;
        totalOrders = ordersResponse.length;
        pendingOrders = pendingResponse.length;
        totalUsers = usersResponse.length;
        totalSales = sales;
        loading = false;
      });
    } on PostgrestException catch (e) {
      debugPrint('ADMIN DASHBOARD ERROR');
      debugPrint(e.message);

      if (!mounted) return;

      setState(() {
        loading = false;
      });

      showMessage(
        'Unable to load dashboard data',
      );
    } catch (e) {
      debugPrint('ADMIN DASHBOARD ERROR: $e');

      if (!mounted) return;

      setState(() {
        loading = false;
      });

      showMessage(
        'Something went wrong',
      );
    }
  }

  // =========================================================
  // LOGOUT
  // =========================================================

  Future<void> logout() async {
    try {
      await supabase.auth.signOut();

      if (!mounted) return;

      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (_) => const LoginScreen(),
        ),
            (route) => false,
      );
    } catch (e) {
      showMessage('Unable to logout');
    }
  }

  // =========================================================
  // NAVIGATION
  // =========================================================

  void openBooks() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const AdminBooksScreen(),
      ),
    );
  }

  void openOrders() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const AdminOrdersScreen(),
      ),
    );
  }

  void openUsers() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const AdminUsersScreen(),
      ),
    );
  }

  void openReports() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const AdminReportsScreen(),
      ),
    );
  }

  // =========================================================
  // MESSAGE
  // =========================================================

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // =========================================================
  // BUILD
  // =========================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pageBackground,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'Admin Panel',
          style: TextStyle(
            color: Color(0xFF20202A),
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            onPressed: loadDashboard,
            icon: const Icon(
              Icons.refresh_rounded,
              color: primaryOrange,
            ),
          ),
          IconButton(
            onPressed: logout,
            icon: const Icon(
              Icons.logout_rounded,
              color: primaryOrange,
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: RefreshIndicator(
        color: primaryOrange,
        onRefresh: loadDashboard,
        child: loading
            ? const Center(
          child: CircularProgressIndicator(
            color: primaryOrange,
          ),
        )
            : SingleChildScrollView(
          physics:
          const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(
            20,
            10,
            20,
            30,
          ),
          child: Column(
            crossAxisAlignment:
            CrossAxisAlignment.start,
            children: [
              _buildWelcomeCard(),

              const SizedBox(height: 25),

              const Text(
                'Overview',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF20202A),
                ),
              ),

              const SizedBox(height: 14),

              _buildStatsGrid(),

              const SizedBox(height: 28),

              const Text(
                'Management',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF20202A),
                ),
              ),

              const SizedBox(height: 14),

              _buildManagementCards(),

              const SizedBox(height: 28),

              _buildSalesCard(),
            ],
          ),
        ),
      ),
    );
  }

  // =========================================================
  // WELCOME CARD
  // =========================================================

  Widget _buildWelcomeCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: primaryOrange,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          Container(
            height: 58,
            width: 58,
            decoration: BoxDecoration(
              color: Colors.white.withValues(
                alpha: 0.18,
              ),
              borderRadius:
              BorderRadius.circular(17),
            ),
            child: const Icon(
              Icons.admin_panel_settings_rounded,
              color: Colors.white,
              size: 32,
            ),
          ),
          const SizedBox(width: 15),
          const Expanded(
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                Text(
                  'Welcome, Admin',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  'Manage your Book Haven store',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================
  // STATS GRID
  // =========================================================

  Widget _buildStatsGrid() {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics:
      const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 14,
      crossAxisSpacing: 14,
      childAspectRatio: 1.35,
      children: [
        _buildStatCard(
          icon: Icons.menu_book_rounded,
          title: 'Books',
          value: totalBooks.toString(),
        ),
        _buildStatCard(
          icon: Icons.receipt_long_rounded,
          title: 'Orders',
          value: totalOrders.toString(),
        ),
        _buildStatCard(
          icon: Icons.pending_actions_rounded,
          title: 'Pending',
          value: pendingOrders.toString(),
        ),
        _buildStatCard(
          icon: Icons.people_alt_rounded,
          title: 'Users',
          value: totalUsers.toString(),
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
        BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment:
        CrossAxisAlignment.start,
        mainAxisAlignment:
        MainAxisAlignment.center,
        children: [
          Container(
            height: 42,
            width: 42,
            decoration: BoxDecoration(
              color: lightOrange,
              borderRadius:
              BorderRadius.circular(13),
            ),
            child: Icon(
              icon,
              color: primaryOrange,
              size: 22,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Color(0xFF20202A),
            ),
          ),
          Text(
            title,
            style: const TextStyle(
              color: Colors.grey,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================
  // MANAGEMENT CARDS
  // =========================================================

  Widget _buildManagementCards() {
    return Column(
      children: [
        _buildManagementTile(
          icon: Icons.menu_book_outlined,
          title: 'Manage Books',
          subtitle:
          'Add, edit and delete books',
          onTap: openBooks,
        ),
        const SizedBox(height: 12),
        _buildManagementTile(
          icon: Icons.shopping_bag_outlined,
          title: 'Manage Orders',
          subtitle:
          'View orders and update status',
          onTap: openOrders,
        ),
        const SizedBox(height: 12),
        _buildManagementTile(
          icon: Icons.people_outline_rounded,
          title: 'Manage Users',
          subtitle:
          'View registered customers',
          onTap: openUsers,
        ),
        const SizedBox(height: 12),
        _buildManagementTile(
          icon: Icons.bar_chart_rounded,
          title: 'Reports',
          subtitle:
          'View sales and order reports',
          onTap: openReports,
        ),
      ],
    );
  }

  Widget _buildManagementTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
      borderRadius:
      BorderRadius.circular(18),
      child: InkWell(
        borderRadius:
        BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                height: 48,
                width: 48,
                decoration: BoxDecoration(
                  color: lightOrange,
                  borderRadius:
                  BorderRadius.circular(14),
                ),
                child: Icon(
                  icon,
                  color: primaryOrange,
                  size: 24,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontWeight:
                        FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: Colors.grey,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: Colors.grey,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // =========================================================
  // SALES CARD
  // =========================================================

  Widget _buildSalesCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
        BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Container(
            height: 52,
            width: 52,
            decoration: BoxDecoration(
              color: lightOrange,
              borderRadius:
              BorderRadius.circular(15),
            ),
            child: const Icon(
              Icons.payments_outlined,
              color: primaryOrange,
              size: 27,
            ),
          ),
          const SizedBox(width: 15),
          const Expanded(
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                Text(
                  'Total Sales',
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 12,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'All Orders',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '\$${totalSales.toStringAsFixed(2)}',
            style: const TextStyle(
              color: primaryOrange,
              fontWeight: FontWeight.bold,
              fontSize: 20,
            ),
          ),
        ],
      ),
    );
  }
}