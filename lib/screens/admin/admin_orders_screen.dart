import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const Color primaryOrange = Color(0xFFE76F20);
const Color lightOrange = Color(0xFFFFE9DC);
const Color pageBackground = Color(0xFFF8F7FC);

class AdminOrdersScreen extends StatefulWidget {
  const AdminOrdersScreen({super.key});

  @override
  State<AdminOrdersScreen> createState() =>
      _AdminOrdersScreenState();
}

class _AdminOrdersScreenState
    extends State<AdminOrdersScreen> {
  final supabase = Supabase.instance.client;

  bool loading = true;

  List<Map<String, dynamic>> orders = [];

  @override
  void initState() {
    super.initState();
    loadOrders();
  }

  // =========================================================
  // LOAD ORDERS
  // =========================================================

  Future<void> loadOrders() async {
    setState(() {
      loading = true;
    });

    try {
      final response = await supabase
          .from('orders')
          .select()
          .order(
        'created_at',
        ascending: false,
      );

      if (!mounted) return;

      setState(() {
        orders =
        List<Map<String, dynamic>>.from(
          response,
        );
        loading = false;
      });
    } on PostgrestException catch (e) {
      debugPrint(
        'ORDERS LOAD ERROR: ${e.message}',
      );

      if (!mounted) return;

      setState(() {
        loading = false;
      });

      showMessage(
        'Unable to load orders: ${e.message}',
      );
    } catch (e) {
      debugPrint(
        'ORDERS LOAD ERROR: $e',
      );

      if (!mounted) return;

      setState(() {
        loading = false;
      });

      showMessage(
        'Unable to load orders',
      );
    }
  }

  // =========================================================
  // UPDATE STATUS
  // =========================================================

  Future<void> updateOrderStatus(
      dynamic orderId,
      String status,
      ) async {
    try {
      await supabase
          .from('orders')
          .update({
        'status': status,
      }).eq(
        'id',
        orderId,
      );

      if (!mounted) return;

      showMessage(
        'Order status updated',
      );

      await loadOrders();
    } on PostgrestException catch (e) {
      debugPrint(
        'STATUS UPDATE ERROR: ${e.message}',
      );

      if (!mounted) return;

      showMessage(
        'Unable to update status: ${e.message}',
      );
    } catch (e) {
      if (!mounted) return;

      showMessage(
        'Unable to update order status',
      );
    }
  }

  // =========================================================
  // ORDER DETAILS
  // =========================================================

  Future<void> openOrderDetails(
      Map<String, dynamic> order,
      ) async {
    try {
      final orderId = order['id'];

      final response = await supabase
          .from('order_items')
          .select()
          .eq(
        'order_id',
        orderId,
      );

      if (!mounted) return;

      final items =
      List<Map<String, dynamic>>.from(
        response,
      );

      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.white,
        shape:
        const RoundedRectangleBorder(
          borderRadius:
          BorderRadius.vertical(
            top: Radius.circular(25),
          ),
        ),
        builder: (context) {
          return _buildOrderDetails(
            order,
            items,
          );
        },
      );
    } on PostgrestException catch (e) {
      debugPrint(
        'ORDER DETAILS ERROR: ${e.message}',
      );

      if (!mounted) return;

      showMessage(
        'Unable to load order details',
      );
    } catch (e) {
      if (!mounted) return;

      showMessage(
        'Unable to load order details',
      );
    }
  }

  // =========================================================
  // ORDER DETAILS SHEET
  // =========================================================

  Widget _buildOrderDetails(
      Map<String, dynamic> order,
      List<Map<String, dynamic>> items,
      ) {
    final name =
        order['customer_name']?.toString() ??
            'Customer';

    final phone =
        order['phone']?.toString() ??
            'No phone';

    final address =
        order['address']?.toString() ??
            'No address';

    final payment =
        order['payment_method']?.toString() ??
            'Cash on Delivery';

    final status =
        order['status']?.toString() ??
            'pending';

    final total =
    _formatAmount(
      order['total_amount'],
    );

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          20,
          22,
          20,
          20,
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
                        fontWeight:
                        FontWeight.bold,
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
                name,
              ),

              const SizedBox(height: 13),

              _detailRow(
                Icons.phone_outlined,
                'Phone',
                phone,
              ),

              const SizedBox(height: 13),

              _detailRow(
                Icons.location_on_outlined,
                'Address',
                address,
              ),

              const SizedBox(height: 13),

              _detailRow(
                Icons.payments_outlined,
                'Payment',
                payment,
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
                    _formatAmount(
                      item['subtotal'],
                    );

                    return Container(
                      margin:
                      const EdgeInsets.only(
                        bottom: 10,
                      ),
                      padding:
                      const EdgeInsets.all(
                        13,
                      ),
                      decoration:
                      BoxDecoration(
                        color:
                        pageBackground,
                        borderRadius:
                        BorderRadius.circular(
                          14,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            height: 40,
                            width: 40,
                            decoration:
                            BoxDecoration(
                              color:
                              lightOrange,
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
                              size: 21,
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
                                    fontSize: 13,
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
                MainAxisAlignment
                    .spaceBetween,
                children: [
                  const Text(
                    'Total',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight:
                      FontWeight.bold,
                    ),
                  ),
                  Text(
                    '\$$total',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight:
                      FontWeight.bold,
                      color:
                      primaryOrange,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 22),

              const Text(
                'Update Status',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight:
                  FontWeight.bold,
                ),
              ),

              const SizedBox(height: 10),

              _buildStatusButtons(
                order,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // =========================================================
  // STATUS BUTTONS
  // =========================================================

  Widget _buildStatusButtons(
      Map<String, dynamic> order,
      ) {
    final current =
        order['status']?.toString() ??
            'pending';

    final statuses = [
      'pending',
      'confirmed',
      'shipped',
      'delivered',
      'cancelled',
    ];

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: statuses.map(
            (status) {
          final selected =
              current.toLowerCase() ==
                  status;

          return OutlinedButton(
            onPressed: selected
                ? null
                : () async {
              await updateOrderStatus(
                order['id'],
                status,
              );

              if (!mounted) return;

              Navigator.pop(
                context,
              );
            },
            style:
            OutlinedButton.styleFrom(
              foregroundColor:
              primaryOrange,
              side: BorderSide(
                color: selected
                    ? Colors.grey
                    : primaryOrange,
              ),
              backgroundColor: selected
                  ? lightOrange
                  : Colors.white,
              shape:
              RoundedRectangleBorder(
                borderRadius:
                BorderRadius.circular(
                  12,
                ),
              ),
            ),
            child: Text(
              _capitalize(status),
            ),
          );
        },
      ).toList(),
    );
  }

  // =========================================================
  // ORDER CARD
  // =========================================================

  Widget _buildOrderCard(
      Map<String, dynamic> order,
      ) {
    final name =
        order['customer_name']?.toString() ??
            'Customer';

    final status =
        order['status']?.toString() ??
            'pending';

    final total =
    _formatAmount(
      order['total_amount'],
    );

    final date =
    _formatDate(
      order['created_at'],
    );

    return Container(
      margin: const EdgeInsets.only(
        bottom: 14,
      ),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
        BorderRadius.circular(20),
      ),
      child: InkWell(
        onTap: () =>
            openOrderDetails(order),
        borderRadius:
        BorderRadius.circular(20),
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
                    BorderRadius.circular(
                      14,
                    ),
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
                    CrossAxisAlignment
                        .start,
                    children: [
                      Text(
                        name,
                        maxLines: 1,
                        overflow:
                        TextOverflow
                            .ellipsis,
                        style:
                        const TextStyle(
                          fontWeight:
                          FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(
                        height: 4,
                      ),
                      Text(
                        date,
                        style:
                        const TextStyle(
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

            const Divider(
              height: 1,
            ),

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
                  '\$$total',
                  style:
                  const TextStyle(
                    color: primaryOrange,
                    fontSize: 17,
                    fontWeight:
                    FontWeight.bold,
                  ),
                ),

                const SizedBox(width: 8),

                const Icon(
                  Icons.chevron_right_rounded,
                  color: Colors.grey,
                  size: 20,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // =========================================================
  // STATUS CHIP
  // =========================================================

  Widget _statusChip(
      String status,
      ) {
    return Container(
      padding:
      const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: _statusColor(
          status,
        ).withValues(
          alpha: 0.12,
        ),
        borderRadius:
        BorderRadius.circular(20),
      ),
      child: Text(
        _capitalize(status),
        style: TextStyle(
          color: _statusColor(status),
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Color _statusColor(
      String status,
      ) {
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

  // =========================================================
  // DETAIL ROW
  // =========================================================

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
            borderRadius:
            BorderRadius.circular(11),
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

  // =========================================================
  // HELPERS
  // =========================================================

  String _formatAmount(
      dynamic value,
      ) {
    if (value == null) return '0.00';

    if (value is num) {
      return value.toDouble().toStringAsFixed(2);
    }

    return (double.tryParse(
      value.toString(),
    ) ??
        0)
        .toStringAsFixed(2);
  }

  String _capitalize(
      String value,
      ) {
    if (value.isEmpty) return value;

    return value[0].toUpperCase() +
        value.substring(1);
  }

  String _formatDate(
      dynamic value,
      ) {
    if (value == null) return '';

    final date =
    DateTime.tryParse(
      value.toString(),
    );

    if (date == null) {
      return value.toString();
    }

    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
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
          'Manage Orders',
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
          itemCount:
          orders.length,
          itemBuilder:
              (context, index) {
            return _buildOrderCard(
              orders[index],
            );
          },
        ),
      ),
    );
  }

  // =========================================================
  // EMPTY STATE
  // =========================================================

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
            MediaQuery.of(context)
                .size
                .height *
                0.30,
          ),
          Center(
            child: Column(
              children: [
                Container(
                  height: 85,
                  width: 85,
                  decoration:
                  const BoxDecoration(
                    color: lightOrange,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons
                        .receipt_long_rounded,
                    color:
                    primaryOrange,
                    size: 42,
                  ),
                ),
                const SizedBox(
                  height: 18,
                ),
                const Text(
                  'No Orders Found',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight:
                    FontWeight.bold,
                  ),
                ),
                const SizedBox(
                  height: 7,
                ),
                const Text(
                  'Orders will appear here.',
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
}