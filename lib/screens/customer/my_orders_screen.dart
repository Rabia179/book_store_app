import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const Color primaryOrange = Color(0xFFE76F20);
const Color lightOrange = Color(0xFFFFE9DC);
const Color pageBackground = Color(0xFFF8F7FC);

class MyOrdersScreen extends StatefulWidget {
  const MyOrdersScreen({super.key});

  @override
  State<MyOrdersScreen> createState() => _MyOrdersScreenState();
}

class _MyOrdersScreenState extends State<MyOrdersScreen> {
  final supabase = Supabase.instance.client;

  bool loading = true;
  List<Map<String, dynamic>> orders = [];

  @override
  void initState() {
    super.initState();
    loadOrders();
  }

  Future<void> loadOrders() async {
    setState(() {
      loading = true;
    });

    try {
      final user = supabase.auth.currentUser;

      if (user == null) {
        setState(() {
          loading = false;
          orders = [];
        });
        return;
      }

      final response = await supabase
          .from('orders')
          .select()
          .eq('user_id', user.id)
          .order('created_at', ascending: false);

      if (!mounted) return;

      setState(() {
        orders = List<Map<String, dynamic>>.from(response);
        loading = false;
      });
    } catch (e) {
      debugPrint('MY ORDERS ERROR: $e');

      if (!mounted) return;

      setState(() {
        loading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to load orders: $e'),
        ),
      );
    }
  }

  String formatAmount(dynamic value) {
    if (value == null) return '0.00';

    if (value is num) {
      return value.toDouble().toStringAsFixed(2);
    }

    return (double.tryParse(value.toString()) ?? 0)
        .toStringAsFixed(2);
  }

  String formatDate(dynamic value) {
    if (value == null) return '';

    final date = DateTime.tryParse(value.toString());

    if (date == null) {
      return value.toString();
    }

    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  Color statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'confirmed':
        return Colors.blue;

      case 'shipped':
        return Colors.deepPurple;

      case 'delivered':
        return Colors.green;

      case 'cancelled':
        return Colors.red;

      case 'pending':
      default:
        return primaryOrange;
    }
  }

  String capitalize(String value) {
    if (value.isEmpty) return value;

    return value[0].toUpperCase() + value.substring(1);
  }

  Future<void> openOrderDetails(
      Map<String, dynamic> order,
      ) async {
    try {
      final response = await supabase
          .from('order_items')
          .select()
          .eq('order_id', order['id']);

      if (!mounted) return;

      final items = List<Map<String, dynamic>>.from(response);

      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.white,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(25),
          ),
        ),
        builder: (context) {
          final status =
              order['status']?.toString() ?? 'pending';

          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                20,
                22,
                20,
                25,
              ),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Order Details',
                            style: TextStyle(
                              fontSize: 21,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        _statusChip(status),
                      ],
                    ),

                    const SizedBox(height: 22),

                    _detailRow(
                      Icons.person_outline,
                      'Customer',
                      order['customer_name']?.toString() ??
                          'Customer',
                    ),

                    const SizedBox(height: 13),

                    _detailRow(
                      Icons.phone_outlined,
                      'Phone',
                      order['phone']?.toString() ??
                          'No phone',
                    ),

                    const SizedBox(height: 13),

                    _detailRow(
                      Icons.location_on_outlined,
                      'Address',
                      order['address']?.toString() ??
                          'No address',
                    ),

                    const SizedBox(height: 13),

                    _detailRow(
                      Icons.payments_outlined,
                      'Payment',
                      order['payment_method']
                          ?.toString() ??
                          'Cash on Delivery',
                    ),

                    const SizedBox(height: 25),

                    const Text(
                      'Ordered Items',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 12),

                    if (items.isEmpty)
                      const Text(
                        'No order items found.',
                        style: TextStyle(
                          color: Colors.grey,
                        ),
                      )
                    else
                      ...items.map(
                            (item) {
                          final title =
                              item['book_title']
                                  ?.toString() ??
                                  'Book';

                          final quantity =
                              item['quantity']
                                  ?.toString() ??
                                  '1';

                          final subtotal =
                          formatAmount(
                            item['subtotal'],
                          );

                          return Container(
                            margin:
                            const EdgeInsets.only(
                              bottom: 10,
                            ),
                            padding:
                            const EdgeInsets.all(13),
                            decoration: BoxDecoration(
                              color: pageBackground,
                              borderRadius:
                              BorderRadius.circular(
                                14,
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  height: 42,
                                  width: 42,
                                  decoration:
                                  BoxDecoration(
                                    color: lightOrange,
                                    borderRadius:
                                    BorderRadius
                                        .circular(
                                      11,
                                    ),
                                  ),
                                  child: const Icon(
                                    Icons
                                        .menu_book_outlined,
                                    color:
                                    primaryOrange,
                                  ),
                                ),

                                const SizedBox(
                                  width: 12,
                                ),

                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                    CrossAxisAlignment
                                        .start,
                                    children: [
                                      Text(
                                        title,
                                        maxLines: 1,
                                        overflow:
                                        TextOverflow
                                            .ellipsis,
                                        style:
                                        const TextStyle(
                                          fontWeight:
                                          FontWeight
                                              .w600,
                                        ),
                                      ),
                                      const SizedBox(
                                        height: 4,
                                      ),
                                      Text(
                                        'Quantity: $quantity',
                                        style:
                                        const TextStyle(
                                          color:
                                          Colors.grey,
                                          fontSize: 11,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                Text(
                                  '\$$subtotal',
                                  style:
                                  const TextStyle(
                                    fontWeight:
                                    FontWeight.bold,
                                    color:
                                    primaryOrange,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),

                    const Divider(
                      height: 28,
                    ),

                    Row(
                      mainAxisAlignment:
                      MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Total',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          '\$${formatAmount(order['total_amount'])}',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: primaryOrange,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      );
    } catch (e) {
      debugPrint('ORDER DETAILS ERROR: $e');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Unable to load order details',
          ),
        ),
      );
    }
  }

  Widget _statusChip(String status) {
    final color = statusColor(status);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 11,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        capitalize(status),
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _detailRow(
      IconData icon,
      String title,
      String value,
      ) {
    return Row(
      crossAxisAlignment:
      CrossAxisAlignment.start,
      children: [
        Container(
          height: 40,
          width: 40,
          decoration: BoxDecoration(
            color: lightOrange,
            borderRadius: BorderRadius.circular(11),
          ),
          child: Icon(
            icon,
            color: primaryOrange,
            size: 20,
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
                style: const TextStyle(
                  color: Colors.grey,
                  fontSize: 11,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                value,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildOrderCard(
      Map<String, dynamic> order,
      ) {
    final status =
        order['status']?.toString() ?? 'pending';

    return InkWell(
      onTap: () => openOrderDetails(order),
      borderRadius: BorderRadius.circular(18),
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  height: 48,
                  width: 48,
                  decoration: BoxDecoration(
                    color: lightOrange,
                    borderRadius:
                    BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.receipt_long_rounded,
                    color: primaryOrange,
                  ),
                ),

                const SizedBox(width: 13),

                Expanded(
                  child: Column(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Order #${order['id']}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        formatDate(order['created_at']),
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),

                _statusChip(status),
              ],
            ),

            const SizedBox(height: 15),

            const Divider(height: 1),

            const SizedBox(height: 13),

            Row(
              children: [
                const Text(
                  'Order Total',
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 12,
                  ),
                ),
                const Spacer(),
                Text(
                  '\$${formatAmount(order['total_amount'])}',
                  style: const TextStyle(
                    color: primaryOrange,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: Colors.grey,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return RefreshIndicator(
      color: primaryOrange,
      onRefresh: loadOrders,
      child: ListView(
        physics:
        const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(
            height:
            MediaQuery.of(context).size.height *
                0.28,
          ),
          const Center(
            child: Column(
              children: [
                Icon(
                  Icons.receipt_long_outlined,
                  size: 65,
                  color: primaryOrange,
                ),
                SizedBox(height: 15),
                Text(
                  'No Orders Yet',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 7),
                Text(
                  'Your placed orders will appear here.',
                  style: TextStyle(
                    color: Colors.grey,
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pageBackground,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'My Orders',
          style: TextStyle(
            color: Color(0xFF20202A),
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            onPressed: loadOrders,
            icon: const Icon(
              Icons.refresh_rounded,
              color: primaryOrange,
            ),
          ),
        ],
      ),
      body: loading
          ? const Center(
        child: CircularProgressIndicator(
          color: primaryOrange,
        ),
      )
          : orders.isEmpty
          ? _buildEmptyState()
          : RefreshIndicator(
        color: primaryOrange,
        onRefresh: loadOrders,
        child: ListView.builder(
          padding:
          const EdgeInsets.fromLTRB(
            20,
            10,
            20,
            30,
          ),
          itemCount: orders.length,
          itemBuilder: (context, index) {
            return _buildOrderCard(
              orders[index],
            );
          },
        ),
      ),
    );
  }
}