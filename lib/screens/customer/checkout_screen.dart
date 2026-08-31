import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../models/book_model.dart';
import '../../services/shopping_service.dart';

const Color primaryOrange = Color(0xFFE76F20);
const Color lightOrange = Color(0xFFFFE9DC);
const Color pageBackground = Color(0xFFF8F7FC);

class CheckoutScreen extends StatefulWidget {
  final List<Map<String, dynamic>> cartItems;

  const CheckoutScreen({
    super.key,
    required this.cartItems,
  });

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final ShoppingService shoppingService = ShoppingService();

  final TextEditingController nameController =
  TextEditingController();

  final TextEditingController phoneController =
  TextEditingController();

  final TextEditingController addressController =
  TextEditingController();

  bool placingOrder = false;

  BookModel? getBook(Map<String, dynamic> item) {
    final data = item['books'];

    if (data == null || data is! Map) {
      return null;
    }

    return BookModel.fromMap(
      Map<String, dynamic>.from(data),
    );
  }

  double get total {
    double value = 0;

    for (final item in widget.cartItems) {
      final book = getBook(item);

      if (book == null) continue;

      final quantity =
          (item['quantity'] as num?)?.toInt() ?? 1;

      value += book.price * quantity;
    }

    return value;
  }

  // =========================================================
  // PLACE ORDER
  // =========================================================

  Future<void> placeOrder() async {
    final name = nameController.text.trim();
    final phone = phoneController.text.trim();
    final address = addressController.text.trim();

    if (name.isEmpty ||
        phone.isEmpty ||
        address.isEmpty) {
      showMessage(
        'Please fill all delivery details',
      );
      return;
    }

    if (widget.cartItems.isEmpty) {
      showMessage(
        'Your cart is empty',
      );
      return;
    }

    final supabase = Supabase.instance.client;
    final user = supabase.auth.currentUser;

    if (user == null) {
      showMessage(
        'Please login again',
      );
      return;
    }

    setState(() {
      placingOrder = true;
    });

    try {
      // =====================================================
      // 1. CREATE ORDER
      // =====================================================

      final orderResponse = await supabase
          .from('orders')
          .insert({
        'user_id': user.id,
        'customer_name': name,
        'phone': phone,
        'address': address,
        'total_amount': total,
        'payment_method': 'Cash on Delivery',
        'status': 'pending',
      })
          .select('id')
          .single();

      final dynamic orderId =
      orderResponse['id'];

      debugPrint(
        'ORDER CREATED: $orderId',
      );

      // =====================================================
      // 2. CREATE ORDER ITEMS
      // =====================================================

      final List<Map<String, dynamic>> orderItems = [];

      for (final item in widget.cartItems) {
        final book = getBook(item);

        if (book == null) {
          continue;
        }

        final quantity =
            (item['quantity'] as num?)?.toInt() ?? 1;

        final subtotal =
            book.price * quantity;

        orderItems.add({
          'order_id': orderId,
          'book_id': book.id,
          'book_title': book.title,
          'book_author': book.author,
          'book_image_url': book.imageUrl,
          'price': book.price,
          'quantity': quantity,
          'subtotal': subtotal,
        });
      }

      if (orderItems.isEmpty) {
        throw Exception(
          'No valid books found in cart.',
        );
      }

      await supabase
          .from('order_items')
          .insert(orderItems);

      debugPrint(
        'ORDER ITEMS CREATED: ${orderItems.length}',
      );

      // =====================================================
      // 3. CLEAR CART
      // =====================================================

      for (final item in widget.cartItems) {
        final book = getBook(item);

        if (book == null) continue;

        try {
          await shoppingService
              .removeFromCart(book.id);
        } catch (e) {
          debugPrint(
            'CART CLEAR ERROR: $e',
          );
        }
      }

      if (!mounted) return;

      setState(() {
        placingOrder = false;
      });

      // =====================================================
      // 4. SUCCESS
      // =====================================================

      showOrderSuccess();
    } on PostgrestException catch (e) {
      debugPrint(
        '================================',
      );
      debugPrint(
        'SUPABASE ORDER ERROR',
      );
      debugPrint(
        'Message: ${e.message}',
      );
      debugPrint(
        'Details: ${e.details}',
      );
      debugPrint(
        'Hint: ${e.hint}',
      );
      debugPrint(
        'Code: ${e.code}',
      );
      debugPrint(
        '================================',
      );

      if (!mounted) return;

      setState(() {
        placingOrder = false;
      });

      showMessage(
        'Supabase Error: ${e.message}',
      );
    } catch (e) {
      debugPrint(
        'ORDER ERROR: $e',
      );

      if (!mounted) return;

      setState(() {
        placingOrder = false;
      });

      showMessage(
        'Order Error: $e',
      );
    }
  }

  // =========================================================
  // MESSAGE
  // =========================================================

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
        .showSnackBar(
      SnackBar(
        content: Text(message),
        behavior:
        SnackBarBehavior.floating,
        duration:
        const Duration(seconds: 5),
      ),
    );
  }

  // =========================================================
  // SUCCESS DIALOG
  // =========================================================

  void showOrderSuccess() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius:
            BorderRadius.circular(22),
          ),
          content: Column(
            mainAxisSize:
            MainAxisSize.min,
            children: [
              Container(
                height: 70,
                width: 70,
                decoration:
                const BoxDecoration(
                  color: lightOrange,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_rounded,
                  color: primaryOrange,
                  size: 42,
                ),
              ),

              const SizedBox(height: 18),

              const Text(
                'Order Placed!',
                style: TextStyle(
                  fontSize: 21,
                  fontWeight:
                  FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              const Text(
                'Your order has been placed successfully.',
                textAlign:
                TextAlign.center,
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 13,
                ),
              ),

              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(
                      dialogContext,
                    ).pop();

                    Navigator.of(
                      context,
                    ).popUntil(
                          (route) =>
                      route.isFirst,
                    );
                  },
                  style:
                  ElevatedButton.styleFrom(
                    backgroundColor:
                    primaryOrange,
                    foregroundColor:
                    Colors.white,
                    elevation: 0,
                    shape:
                    RoundedRectangleBorder(
                      borderRadius:
                      BorderRadius.circular(
                        13,
                      ),
                    ),
                  ),
                  child: const Text(
                    'Back to Home',
                    style: TextStyle(
                      fontWeight:
                      FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // =========================================================
  // DISPOSE
  // =========================================================

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    addressController.dispose();
    super.dispose();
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
          'Checkout',
          style: TextStyle(
            color: Color(0xFF20202A),
            fontWeight:
            FontWeight.bold,
          ),
        ),
      ),

      body: SingleChildScrollView(
        padding:
        const EdgeInsets.fromLTRB(
          20,
          5,
          20,
          30,
        ),
        child: Column(
          crossAxisAlignment:
          CrossAxisAlignment.start,
          children: [
            // =================================================
            // DELIVERY DETAILS
            // =================================================

            const Text(
              'Delivery Details',
              style: TextStyle(
                fontSize: 20,
                fontWeight:
                FontWeight.bold,
              ),
            ),

            const SizedBox(height: 14),

            _buildTextField(
              controller:
              nameController,
              label: 'Full Name',
              hint: 'Enter your name',
              icon:
              Icons.person_outline_rounded,
            ),

            const SizedBox(height: 14),

            _buildTextField(
              controller:
              phoneController,
              label: 'Phone Number',
              hint:
              'Enter phone number',
              icon:
              Icons.phone_outlined,
              keyboardType:
              TextInputType.phone,
            ),

            const SizedBox(height: 14),

            _buildTextField(
              controller:
              addressController,
              label:
              'Delivery Address',
              hint:
              'Enter complete address',
              icon: Icons
                  .location_on_outlined,
              maxLines: 3,
            ),

            const SizedBox(height: 28),

            // =================================================
            // PAYMENT
            // =================================================

            const Text(
              'Payment Method',
              style: TextStyle(
                fontSize: 20,
                fontWeight:
                FontWeight.bold,
              ),
            ),

            const SizedBox(height: 14),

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
                  17,
                ),
              ),
              child: const Row(
                children: [
                  Icon(
                    Icons
                        .payments_outlined,
                    color:
                    primaryOrange,
                    size: 28,
                  ),

                  SizedBox(width: 13),

                  Expanded(
                    child: Column(
                      crossAxisAlignment:
                      CrossAxisAlignment
                          .start,
                      children: [
                        Text(
                          'Cash on Delivery',
                          style:
                          TextStyle(
                            fontWeight:
                            FontWeight
                                .bold,
                          ),
                        ),
                        SizedBox(
                          height: 4,
                        ),
                        Text(
                          'Pay when your order arrives',
                          style:
                          TextStyle(
                            color:
                            Colors.grey,
                            fontSize:
                            12,
                          ),
                        ),
                      ],
                    ),
                  ),

                  Icon(
                    Icons
                        .check_circle_rounded,
                    color:
                    primaryOrange,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 28),

            // =================================================
            // ORDER SUMMARY
            // =================================================

            const Text(
              'Order Summary',
              style: TextStyle(
                fontSize: 20,
                fontWeight:
                FontWeight.bold,
              ),
            ),

            const SizedBox(height: 14),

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
                  18,
                ),
              ),
              child: Column(
                children: [
                  ...widget.cartItems
                      .map((item) {
                    final book =
                    getBook(item);

                    if (book == null) {
                      return const SizedBox();
                    }

                    final quantity =
                        (item['quantity']
                        as num?)
                            ?.toInt() ??
                            1;

                    return Padding(
                      padding:
                      const EdgeInsets
                          .only(
                        bottom: 13,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              book.title,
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
                          ),

                          const SizedBox(
                            width: 10,
                          ),

                          Text(
                            'x$quantity',
                            style:
                            const TextStyle(
                              color:
                              Colors.grey,
                            ),
                          ),

                          const SizedBox(
                            width: 12,
                          ),

                          Text(
                            '\$${(book.price * quantity).toStringAsFixed(2)}',
                            style:
                            const TextStyle(
                              fontWeight:
                              FontWeight
                                  .bold,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),

                  const Divider(),

                  const SizedBox(height: 5),

                  Row(
                    mainAxisAlignment:
                    MainAxisAlignment
                        .spaceBetween,
                    children: [
                      const Text(
                        'Total',
                        style:
                        TextStyle(
                          fontSize: 18,
                          fontWeight:
                          FontWeight
                              .bold,
                        ),
                      ),

                      Text(
                        '\$${total.toStringAsFixed(2)}',
                        style:
                        const TextStyle(
                          fontSize: 20,
                          fontWeight:
                          FontWeight
                              .bold,
                          color:
                          primaryOrange,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),

            // =================================================
            // PLACE ORDER BUTTON
            // =================================================

            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton(
                onPressed:
                placingOrder
                    ? null
                    : placeOrder,
                style:
                ElevatedButton.styleFrom(
                  backgroundColor:
                  primaryOrange,
                  foregroundColor:
                  Colors.white,
                  elevation: 0,
                  shape:
                  RoundedRectangleBorder(
                    borderRadius:
                    BorderRadius.circular(
                      15,
                    ),
                  ),
                ),
                child: placingOrder
                    ? const SizedBox(
                  height: 23,
                  width: 23,
                  child:
                  CircularProgressIndicator(
                    color:
                    Colors.white,
                    strokeWidth: 2.5,
                  ),
                )
                    : const Text(
                  'Place Order',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight:
                    FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // =========================================================
  // TEXT FIELD
  // =========================================================

  Widget _buildTextField({
    required TextEditingController
    controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType? keyboardType,
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      decoration:
      InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(
          icon,
          color: primaryOrange,
        ),
        filled: true,
        fillColor: Colors.white,
        border:
        OutlineInputBorder(
          borderRadius:
          BorderRadius.circular(15),
          borderSide:
          BorderSide.none,
        ),
        enabledBorder:
        OutlineInputBorder(
          borderRadius:
          BorderRadius.circular(15),
          borderSide:
          BorderSide.none,
        ),
        focusedBorder:
        OutlineInputBorder(
          borderRadius:
          BorderRadius.circular(15),
          borderSide:
          const BorderSide(
            color: primaryOrange,
            width: 1.3,
          ),
        ),
      ),
    );
  }
}