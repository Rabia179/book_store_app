import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const Color primaryOrange = Color(0xFFE76F20);
const Color lightOrange = Color(0xFFFFE9DC);
const Color pageBackground = Color(0xFFF8F7FC);

class AdminReportsScreen extends StatefulWidget {
  const AdminReportsScreen({super.key});

  @override
  State<AdminReportsScreen> createState() =>
      _AdminReportsScreenState();
}

class _AdminReportsScreenState
    extends State<AdminReportsScreen> {
  final supabase = Supabase.instance.client;

  bool loading = true;

  int totalOrders = 0;
  int pendingOrders = 0;
  int confirmedOrders = 0;
  int shippedOrders = 0;
  int deliveredOrders = 0;
  int cancelledOrders = 0;

  double totalSales = 0;

  @override
  void initState() {
    super.initState();
    loadReports();
  }

  // =========================================================
  // LOAD REPORTS
  // =========================================================

  Future<void> loadReports() async {
    setState(() {
      loading = true;
    });

    try {
      final response = await supabase
          .from('orders')
          .select(
        'id, total_amount, status, created_at',
      );

      final orderList =
      List<Map<String, dynamic>>.from(
        response,
      );

      int pending = 0;
      int confirmed = 0;
      int shipped = 0;
      int delivered = 0;
      int cancelled = 0;

      double sales = 0;

      for (final order in orderList) {
        final status =
            order['status']
                ?.toString()
                .toLowerCase() ??
                'pending';

        final amount =
        _parseAmount(
          order['total_amount'],
        );

        if (status == 'pending') {
          pending++;
        } else if (status == 'confirmed') {
          confirmed++;
        } else if (status == 'shipped') {
          shipped++;
        } else if (status == 'delivered') {
          delivered++;
        } else if (status == 'cancelled') {
          cancelled++;
        }

        // Sales count only for completed orders.
        if (status == 'delivered') {
          sales += amount;
        }
      }

      if (!mounted) return;

      setState(() {
        totalOrders = orderList.length;
        pendingOrders = pending;
        confirmedOrders = confirmed;
        shippedOrders = shipped;
        deliveredOrders = delivered;
        cancelledOrders = cancelled;
        totalSales = sales;
        loading = false;
      });
    } on PostgrestException catch (e) {
      debugPrint(
        'REPORT ERROR: ${e.message}',
      );

      if (!mounted) return;

      setState(() {
        loading = false;
      });

      showMessage(
        'Unable to load reports: ${e.message}',
      );
    } catch (e) {
      debugPrint(
        'REPORT ERROR: $e',
      );

      if (!mounted) return;

      setState(() {
        loading = false;
      });

      showMessage(
        'Unable to load reports',
      );
    }
  }

  // =========================================================
  // PARSE AMOUNT
  // =========================================================

  double _parseAmount(dynamic value) {
    if (value == null) return 0;

    if (value is num) {
      return value.toDouble();
    }

    return double.tryParse(
      value.toString(),
    ) ??
        0;
  }

  // =========================================================
  // STAT CARD
  // =========================================================

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    Color? iconColor,
  }) {
    final color =
        iconColor ?? primaryOrange;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
        BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Container(
            height: 46,
            width: 46,
            decoration: BoxDecoration(
              color: color.withValues(
                alpha: 0.12,
              ),
              borderRadius:
              BorderRadius.circular(13),
            ),
            child: Icon(
              icon,
              color: color,
              size: 23,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow:
                  TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight:
                    FontWeight.bold,
                    color: Color(0xFF20202A),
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
  // ORDER STATUS ROW
  // =========================================================

  Widget _buildStatusRow({
    required String title,
    required int count,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      margin:
      const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: pageBackground,
        borderRadius:
        BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Container(
            height: 40,
            width: 40,
            decoration: BoxDecoration(
              color: color.withValues(
                alpha: 0.12,
              ),
              borderRadius:
              BorderRadius.circular(11),
            ),
            child: Icon(
              icon,
              color: color,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontWeight:
                FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
          Text(
            count.toString(),
            style: TextStyle(
              color: color,
              fontWeight:
              FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================
  // BUILD
  // =========================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
      pageBackground,
      appBar: AppBar(
        backgroundColor:
        Colors.transparent,
        elevation: 0,
        title: const Text(
          'Reports & Analytics',
          style: TextStyle(
            color: Color(0xFF20202A),
            fontWeight:
            FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            onPressed: loadReports,
            icon: const Icon(
              Icons.refresh_rounded,
              color: primaryOrange,
            ),
          ),
          const SizedBox(width: 5),
        ],
      ),
      body: loading
          ? const Center(
        child:
        CircularProgressIndicator(
          color: primaryOrange,
        ),
      )
          : RefreshIndicator(
        color: primaryOrange,
        onRefresh: loadReports,
        child: SingleChildScrollView(
          physics:
          const AlwaysScrollableScrollPhysics(),
          padding:
          const EdgeInsets.fromLTRB(
            20,
            10,
            20,
            30,
          ),
          child: Column(
            crossAxisAlignment:
            CrossAxisAlignment.start,
            children: [
              // ======================================
              // SALES CARD
              // ======================================

              Container(
                width: double.infinity,
                padding:
                const EdgeInsets.all(20),
                decoration:
                BoxDecoration(
                  color: primaryOrange,
                  borderRadius:
                  BorderRadius.circular(
                    22,
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      height: 55,
                      width: 55,
                      decoration:
                      BoxDecoration(
                        color:
                        Colors.white.withValues(
                          alpha: 0.18,
                        ),
                        borderRadius:
                        BorderRadius
                            .circular(
                          15,
                        ),
                      ),
                      child:
                      const Icon(
                        Icons
                            .trending_up_rounded,
                        color:
                        Colors.white,
                        size: 29,
                      ),
                    ),
                    const SizedBox(
                      width: 15,
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment:
                        CrossAxisAlignment
                            .start,
                        children: [
                          const Text(
                            'Completed Sales',
                            style:
                            TextStyle(
                              color: Colors
                                  .white70,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(
                            height: 5,
                          ),
                          Text(
                            '\$${totalSales.toStringAsFixed(2)}',
                            style:
                            const TextStyle(
                              color: Colors
                                  .white,
                              fontSize: 27,
                              fontWeight:
                              FontWeight
                                  .bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 22),

              const Text(
                'Overview',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight:
                  FontWeight.bold,
                ),
              ),

              const SizedBox(height: 12),

              // ======================================
              // OVERVIEW CARDS
              // ======================================

              _buildStatCard(
                title: 'Total Orders',
                value:
                totalOrders.toString(),
                icon:
                Icons.receipt_long_rounded,
              ),

              const SizedBox(height: 10),

              _buildStatCard(
                title: 'Delivered Orders',
                value:
                deliveredOrders
                    .toString(),
                icon:
                Icons.check_circle_outline_rounded,
                iconColor:
                Colors.green,
              ),

              const SizedBox(height: 10),

              _buildStatCard(
                title: 'Pending Orders',
                value:
                pendingOrders
                    .toString(),
                icon:
                Icons.pending_actions_rounded,
                iconColor:
                Colors.orange,
              ),

              const SizedBox(height: 22),

              const Text(
                'Order Status',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight:
                  FontWeight.bold,
                ),
              ),

              const SizedBox(height: 12),

              // ======================================
              // STATUS
              // ======================================

              Container(
                width: double.infinity,
                padding:
                const EdgeInsets.all(
                  16,
                ),
                decoration:
                BoxDecoration(
                  color: Colors.white,
                  borderRadius:
                  BorderRadius.circular(
                    20,
                  ),
                ),
                child: Column(
                  children: [
                    _buildStatusRow(
                      title: 'Pending',
                      count:
                      pendingOrders,
                      icon: Icons
                          .pending_actions_rounded,
                      color:
                      Colors.orange,
                    ),
                    _buildStatusRow(
                      title: 'Confirmed',
                      count:
                      confirmedOrders,
                      icon: Icons
                          .verified_outlined,
                      color:
                      Colors.blue,
                    ),
                    _buildStatusRow(
                      title: 'Shipped',
                      count:
                      shippedOrders,
                      icon: Icons
                          .local_shipping_outlined,
                      color: Colors
                          .deepPurple,
                    ),
                    _buildStatusRow(
                      title: 'Delivered',
                      count:
                      deliveredOrders,
                      icon: Icons
                          .check_circle_outline_rounded,
                      color:
                      Colors.green,
                    ),
                    _buildStatusRow(
                      title: 'Cancelled',
                      count:
                      cancelledOrders,
                      icon: Icons
                          .cancel_outlined,
                      color:
                      Colors.red,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 22),

              // ======================================
              // SUMMARY
              // ======================================

              const Text(
                'Summary',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight:
                  FontWeight.bold,
                ),
              ),

              const SizedBox(height: 12),

              Container(
                width: double.infinity,
                padding:
                const EdgeInsets.all(
                  18,
                ),
                decoration:
                BoxDecoration(
                  color: Colors.white,
                  borderRadius:
                  BorderRadius.circular(
                    20,
                  ),
                ),
                child: Column(
                  children: [
                    _summaryRow(
                      'Total Orders',
                      totalOrders
                          .toString(),
                    ),
                    _summaryRow(
                      'Delivered',
                      deliveredOrders
                          .toString(),
                    ),
                    _summaryRow(
                      'Pending',
                      pendingOrders
                          .toString(),
                    ),
                    _summaryRow(
                      'Cancelled',
                      cancelledOrders
                          .toString(),
                    ),
                    const Divider(
                      height: 25,
                    ),
                    Row(
                      mainAxisAlignment:
                      MainAxisAlignment
                          .spaceBetween,
                      children: [
                        const Text(
                          'Completed Sales',
                          style:
                          TextStyle(
                            fontWeight:
                            FontWeight
                                .bold,
                            fontSize: 15,
                          ),
                        ),
                        Text(
                          '\$${totalSales.toStringAsFixed(2)}',
                          style:
                          const TextStyle(
                            color:
                            primaryOrange,
                            fontWeight:
                            FontWeight
                                .bold,
                            fontSize: 17,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // =========================================================
  // SUMMARY ROW
  // =========================================================

  Widget _summaryRow(
      String title,
      String value,
      ) {
    return Padding(
      padding:
      const EdgeInsets.only(
        bottom: 12,
      ),
      child: Row(
        mainAxisAlignment:
        MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Colors.grey,
              fontSize: 13,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontWeight:
              FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  void showMessage(
      String message,
      ) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
        .showSnackBar(
      SnackBar(
        content: Text(message),
        behavior:
        SnackBarBehavior.floating,
      ),
    );
  }
}