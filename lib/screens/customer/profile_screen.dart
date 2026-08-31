import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../services/auth_service.dart';
import '../auth/login_screen.dart';
import 'orders_screen.dart';

const Color primaryOrange = Color(0xFFE76F20);
const Color lightOrange = Color(0xFFFFE9DC);
const Color pageBackground = Color(0xFFF8F7FC);

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final AuthService authService = AuthService();

  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final addressController = TextEditingController();
  final newPasswordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  bool loadingProfile = true;
  bool savingProfile = false;
  bool changingPassword = false;
  bool loggingOut = false;

  bool notificationsEnabled = true;
  bool orderUpdatesEnabled = true;

  Map<String, dynamic>? profileData;

  User? get user => Supabase.instance.client.auth.currentUser;

  String get userName {
    final name = profileData?['full_name']?.toString();

    if (name != null && name.trim().isNotEmpty) {
      return name.trim();
    }

    final metadataName =
    user?.userMetadata?['full_name']?.toString();

    if (metadataName != null && metadataName.trim().isNotEmpty) {
      return metadataName.trim();
    }

    return 'Book Lover';
  }

  String get userEmail {
    final email = profileData?['email']?.toString();

    if (email != null && email.trim().isNotEmpty) {
      return email.trim();
    }

    return user?.email ?? 'No email available';
  }

  String get userPhone {
    return profileData?['phone']?.toString() ?? '';
  }

  String get userAddress {
    return profileData?['address']?.toString() ?? '';
  }

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  // =========================================================
  // LOAD PROFILE
  // =========================================================

  Future<void> loadProfile() async {
    final currentUser = user;

    if (currentUser == null) {
      if (mounted) {
        setState(() {
          loadingProfile = false;
        });
      }
      return;
    }

    try {
      final data = await Supabase.instance.client
          .from('profiles')
          .select(
        'id, full_name, email, phone, address, avatar_url, role',
      )
          .eq('id', currentUser.id)
          .maybeSingle();

      if (data != null) {
        profileData = Map<String, dynamic>.from(data);

        nameController.text =
            data['full_name']?.toString() ?? '';

        phoneController.text =
            data['phone']?.toString() ?? '';

        addressController.text =
            data['address']?.toString() ?? '';
      } else {
        nameController.text =
            currentUser.userMetadata?['full_name']?.toString() ?? '';

        phoneController.text = '';
        addressController.text = '';
      }
    } on PostgrestException catch (e) {
      debugPrint('PROFILE LOAD ERROR');
      debugPrint(e.message);
    } catch (e) {
      debugPrint('PROFILE LOAD ERROR: $e');
    }

    if (!mounted) return;

    setState(() {
      loadingProfile = false;
    });
  }

  // =========================================================
  // SAVE PROFILE
  // =========================================================

  Future<void> saveProfile() async {
    final currentUser = user;

    if (currentUser == null) {
      _showMessage('Please login again');
      return;
    }

    final name = nameController.text.trim();
    final phone = phoneController.text.trim();
    final address = addressController.text.trim();

    if (name.isEmpty) {
      _showMessage('Please enter your name');
      return;
    }

    if (phone.isEmpty) {
      _showMessage('Please enter your phone number');
      return;
    }

    if (address.isEmpty) {
      _showMessage('Please enter your address');
      return;
    }

    setState(() {
      savingProfile = true;
    });

    try {
      await Supabase.instance.client
          .from('profiles')
          .update({
        'full_name': name,
        'phone': phone,
        'address': address,
      }).eq('id', currentUser.id);

      profileData ??= {};

      profileData!['full_name'] = name;
      profileData!['phone'] = phone;
      profileData!['address'] = address;

      // Also keep name in Supabase Auth metadata.
      await Supabase.instance.client.auth.updateUser(
        UserAttributes(
          data: {
            'full_name': name,
          },
        ),
      );

      if (!mounted) return;

      setState(() {
        savingProfile = false;
      });

      Navigator.of(context).pop();

      _showMessage('Profile updated successfully');
    } on PostgrestException catch (e) {
      if (!mounted) return;

      setState(() {
        savingProfile = false;
      });

      debugPrint('PROFILE SAVE ERROR');
      debugPrint('Message: ${e.message}');
      debugPrint('Details: ${e.details}');
      debugPrint('Hint: ${e.hint}');
      debugPrint('Code: ${e.code}');

      _showMessage('Unable to update profile: ${e.message}');
    } catch (e) {
      if (!mounted) return;

      setState(() {
        savingProfile = false;
      });

      _showMessage('Profile update error: $e');
    }
  }

  // =========================================================
  // EDIT PROFILE
  // =========================================================

  void openEditProfile() {
    nameController.text = userName;
    phoneController.text = userPhone;
    addressController.text = userAddress;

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
        return StatefulBuilder(
          builder: (context, setModalState) {
            return SafeArea(
              child: Padding(
                padding: EdgeInsets.only(
                  left: 20,
                  right: 20,
                  top: 24,
                  bottom:
                  MediaQuery.of(context).viewInsets.bottom + 20,
                ),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Edit Profile',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 20),

                      _buildEditField(
                        controller: nameController,
                        label: 'Full Name',
                        icon: Icons.person_outline_rounded,
                      ),

                      const SizedBox(height: 14),

                      _buildEditField(
                        controller: phoneController,
                        label: 'Phone Number',
                        icon: Icons.phone_outlined,
                        keyboardType: TextInputType.phone,
                      ),

                      const SizedBox(height: 14),

                      _buildEditField(
                        controller: addressController,
                        label: 'Delivery Address',
                        icon: Icons.location_on_outlined,
                        maxLines: 3,
                      ),

                      const SizedBox(height: 22),

                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          onPressed: savingProfile
                              ? null
                              : () async {
                            setModalState(() {
                              savingProfile = true;
                            });

                            await saveProfile();

                            if (mounted) {
                              setModalState(() {
                                savingProfile = false;
                              });
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryOrange,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius:
                              BorderRadius.circular(15),
                            ),
                          ),
                          child: savingProfile
                              ? const SizedBox(
                            height: 22,
                            width: 22,
                            child:
                            CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2.5,
                            ),
                          )
                              : const Text(
                            'Save Changes',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  // =========================================================
  // NOTIFICATIONS
  // =========================================================

  void openNotifications() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(25),
        ),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  20,
                  24,
                  20,
                  20,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Notifications',
                        style: TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),

                    const SizedBox(height: 15),

                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      activeColor: primaryOrange,
                      title: const Text(
                        'Notifications',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: const Text(
                        'Enable app notifications',
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 12,
                        ),
                      ),
                      value: notificationsEnabled,
                      onChanged: (value) {
                        setModalState(() {
                          notificationsEnabled = value;
                        });

                        setState(() {
                          notificationsEnabled = value;
                        });
                      },
                    ),

                    const Divider(),

                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      activeColor: primaryOrange,
                      title: const Text(
                        'Order Updates',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: const Text(
                        'Receive updates about your orders',
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 12,
                        ),
                      ),
                      value: orderUpdatesEnabled,
                      onChanged: notificationsEnabled
                          ? (value) {
                        setModalState(() {
                          orderUpdatesEnabled = value;
                        });

                        setState(() {
                          orderUpdatesEnabled = value;
                        });
                      }
                          : null,
                    ),

                    const SizedBox(height: 10),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  // =========================================================
  // SECURITY
  // =========================================================

  void openSecurity() {
    newPasswordController.clear();
    confirmPasswordController.clear();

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
        return StatefulBuilder(
          builder: (context, setModalState) {
            return SafeArea(
              child: Padding(
                padding: EdgeInsets.only(
                  left: 20,
                  right: 20,
                  top: 24,
                  bottom:
                  MediaQuery.of(context).viewInsets.bottom + 20,
                ),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Privacy & Security',
                        style: TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 8),

                      const Text(
                        'Change your account password',
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 13,
                        ),
                      ),

                      const SizedBox(height: 20),

                      _buildPasswordField(
                        controller: newPasswordController,
                        label: 'New Password',
                      ),

                      const SizedBox(height: 14),

                      _buildPasswordField(
                        controller:
                        confirmPasswordController,
                        label: 'Confirm Password',
                      ),

                      const SizedBox(height: 22),

                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          onPressed: changingPassword
                              ? null
                              : () async {
                            await changePassword(
                              setModalState,
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryOrange,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius:
                              BorderRadius.circular(15),
                            ),
                          ),
                          child: changingPassword
                              ? const SizedBox(
                            height: 22,
                            width: 22,
                            child:
                            CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2.5,
                            ),
                          )
                              : const Text(
                            'Update Password',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> changePassword(
      StateSetter setModalState,
      ) async {
    final password = newPasswordController.text.trim();
    final confirm =
    confirmPasswordController.text.trim();

    if (password.isEmpty || confirm.isEmpty) {
      _showMessage('Please fill both password fields');
      return;
    }

    if (password.length < 6) {
      _showMessage(
        'Password must be at least 6 characters',
      );
      return;
    }

    if (password != confirm) {
      _showMessage('Passwords do not match');
      return;
    }

    setModalState(() {
      changingPassword = true;
    });

    try {
      await Supabase.instance.client.auth.updateUser(
        UserAttributes(
          password: password,
        ),
      );

      if (!mounted) return;

      setModalState(() {
        changingPassword = false;
      });

      Navigator.of(context).pop();

      _showMessage(
        'Password updated successfully',
      );
    } on AuthException catch (e) {
      if (!mounted) return;

      setModalState(() {
        changingPassword = false;
      });

      _showMessage(e.message);
    } catch (e) {
      if (!mounted) return;

      setModalState(() {
        changingPassword = false;
      });

      _showMessage('Unable to change password');
    }
  }

  // =========================================================
  // HELP & SUPPORT
  // =========================================================

  void openHelpSupport() {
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
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              20,
              24,
              20,
              25,
            ),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment:
                CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Help & Support',
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 18),

                  _buildFaq(
                    'How can I place an order?',
                    'Add books to your cart, open the cart, '
                        'continue to checkout, enter your delivery '
                        'details and press Place Order.',
                  ),

                  _buildFaq(
                    'How can I check my orders?',
                    'Open My Orders from your profile to see '
                        'your placed orders and their status.',
                  ),

                  _buildFaq(
                    'How can I update my profile?',
                    'Open Personal Information and select '
                        'Edit Profile to update your name, '
                        'phone number and address.',
                  ),

                  _buildFaq(
                    'How can I change my password?',
                    'Open Privacy & Security and enter your '
                        'new password.',
                  ),

                  const SizedBox(height: 10),

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: lightOrange,
                      borderRadius:
                      BorderRadius.circular(16),
                    ),
                    child: const Row(
                      children: [
                        Icon(
                          Icons.support_agent_rounded,
                          color: primaryOrange,
                          size: 28,
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                            CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Need more help?',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                'Contact Book Haven support.',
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
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildFaq(
      String question,
      String answer,
      ) {
    return ExpansionTile(
      tilePadding: EdgeInsets.zero,
      childrenPadding:
      const EdgeInsets.only(bottom: 10),
      title: Text(
        question,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: Text(
            answer,
            style: const TextStyle(
              color: Colors.grey,
              fontSize: 12,
              height: 1.5,
            ),
          ),
        ),
      ],
    );
  }

  // =========================================================
  // LOGOUT
  // =========================================================

  Future<void> logout() async {
    setState(() {
      loggingOut = true;
    });

    try {
      await authService.logout();

      if (!mounted) return;

      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (_) => const LoginScreen(),
        ),
            (route) => false,
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        loggingOut = false;
      });

      _showMessage('Unable to logout');
    }
  }

  // =========================================================
  // ORDERS
  // =========================================================

  void openOrders() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const OrdersScreen(),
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
        centerTitle: false,
        title: const Text(
          'My Profile',
          style: TextStyle(
            color: Color(0xFF20202A),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: loadingProfile
          ? const Center(
        child: CircularProgressIndicator(
          color: primaryOrange,
        ),
      )
          : RefreshIndicator(
        color: primaryOrange,
        onRefresh: loadProfile,
        child: SingleChildScrollView(
          physics:
          const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(
            20,
            10,
            20,
            30,
          ),
          child: Column(
            children: [
              _buildProfileHeader(),

              const SizedBox(height: 25),

              _buildAccountSection(),

              const SizedBox(height: 18),

              _buildOrdersSection(),

              const SizedBox(height: 18),

              _buildSettingsSection(),

              const SizedBox(height: 25),

              _buildLogoutButton(),
            ],
          ),
        ),
      ),
    );
  }

  // =========================================================
  // PROFILE HEADER
  // =========================================================

  Widget _buildProfileHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          Container(
            height: 82,
            width: 82,
            decoration: const BoxDecoration(
              color: lightOrange,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.person_rounded,
              size: 46,
              color: primaryOrange,
            ),
          ),

          const SizedBox(height: 15),

          Text(
            userName,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.bold,
              color: Color(0xFF20202A),
            ),
          ),

          const SizedBox(height: 6),

          Text(
            userEmail,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.grey,
              fontSize: 13,
            ),
          ),

          const SizedBox(height: 18),

          SizedBox(
            height: 42,
            child: OutlinedButton.icon(
              onPressed: openEditProfile,
              icon: const Icon(
                Icons.edit_outlined,
                size: 18,
              ),
              label: const Text(
                'Edit Profile',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                ),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: primaryOrange,
                side: const BorderSide(
                  color: primaryOrange,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius:
                  BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================
  // ACCOUNT
  // =========================================================

  Widget _buildAccountSection() {
    return _buildSection(
      title: 'Account',
      children: [
        _buildProfileTile(
          icon: Icons.person_outline_rounded,
          title: 'Personal Information',
          subtitle: 'Edit your name, phone and address',
          onTap: openEditProfile,
        ),

        _buildDivider(),

        _buildProfileTile(
          icon: Icons.email_outlined,
          title: 'Email Address',
          subtitle: userEmail,
          onTap: _showEmailInfo,
        ),
      ],
    );
  }

  // =========================================================
  // ORDERS
  // =========================================================

  Widget _buildOrdersSection() {
    return _buildSection(
      title: 'Orders',
      children: [
        _buildProfileTile(
          icon: Icons.receipt_long_outlined,
          title: 'My Orders',
          subtitle: 'View your placed orders',
          onTap: openOrders,
        ),
      ],
    );
  }

  // =========================================================
  // SETTINGS
  // =========================================================

  Widget _buildSettingsSection() {
    return _buildSection(
      title: 'Settings',
      children: [
        _buildProfileTile(
          icon: Icons.notifications_none_rounded,
          title: 'Notifications',
          subtitle: notificationsEnabled
              ? 'Notifications are enabled'
              : 'Notifications are disabled',
          onTap: openNotifications,
        ),

        _buildDivider(),

        _buildProfileTile(
          icon: Icons.lock_outline_rounded,
          title: 'Privacy & Security',
          subtitle: 'Manage your account security',
          onTap: openSecurity,
        ),

        _buildDivider(),

        _buildProfileTile(
          icon: Icons.help_outline_rounded,
          title: 'Help & Support',
          subtitle: 'Get help with Book Haven',
          onTap: openHelpSupport,
        ),
      ],
    );
  }

  // =========================================================
  // SECTION
  // =========================================================

  Widget _buildSection({
    required String title,
    required List<Widget> children,
  }) {
    return Column(
      crossAxisAlignment:
      CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(
            left: 4,
            bottom: 10,
          ),
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: Color(0xFF20202A),
            ),
          ),
        ),

        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius:
            BorderRadius.circular(20),
          ),
          child: Column(
            children: children,
          ),
        ),
      ],
    );
  }

  // =========================================================
  // PROFILE TILE
  // =========================================================

  Widget _buildProfileTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      contentPadding:
      const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 5,
      ),
      leading: Container(
        height: 43,
        width: 43,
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
      title: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 14,
        ),
      ),
      subtitle: Text(
        subtitle,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          color: Colors.grey,
          fontSize: 11,
        ),
      ),
      trailing: const Icon(
        Icons.chevron_right_rounded,
        color: Colors.grey,
      ),
      onTap: onTap,
    );
  }

  // =========================================================
  // DIVIDER
  // =========================================================

  Widget _buildDivider() {
    return const Divider(
      height: 1,
      indent: 75,
      endIndent: 16,
      color: Color(0xFFF0F0F0),
    );
  }

  // =========================================================
  // LOGOUT BUTTON
  // =========================================================

  Widget _buildLogoutButton() {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: OutlinedButton.icon(
        onPressed:
        loggingOut ? null : logout,
        icon: loggingOut
            ? const SizedBox(
          height: 18,
          width: 18,
          child:
          CircularProgressIndicator(
            strokeWidth: 2,
            color: primaryOrange,
          ),
        )
            : const Icon(
          Icons.logout_rounded,
          color: primaryOrange,
        ),
        label: Text(
          loggingOut
              ? 'Logging out...'
              : 'Logout',
          style: const TextStyle(
            color: primaryOrange,
            fontWeight: FontWeight.bold,
            fontSize: 15,
          ),
        ),
        style: OutlinedButton.styleFrom(
          side: const BorderSide(
            color: primaryOrange,
          ),
          shape: RoundedRectangleBorder(
            borderRadius:
            BorderRadius.circular(15),
          ),
        ),
      ),
    );
  }

  // =========================================================
  // EDIT FIELD
  // =========================================================

  Widget _buildEditField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(
          icon,
          color: primaryOrange,
        ),
        filled: true,
        fillColor: pageBackground,
        border: OutlineInputBorder(
          borderRadius:
          BorderRadius.circular(15),
          borderSide: BorderSide.none,
        ),
        focusedBorder:
        OutlineInputBorder(
          borderRadius:
          BorderRadius.circular(15),
          borderSide: const BorderSide(
            color: primaryOrange,
            width: 1.2,
          ),
        ),
      ),
    );
  }

  // =========================================================
  // PASSWORD FIELD
  // =========================================================

  Widget _buildPasswordField({
    required TextEditingController controller,
    required String label,
  }) {
    return TextField(
      controller: controller,
      obscureText: true,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: const Icon(
          Icons.lock_outline_rounded,
          color: primaryOrange,
        ),
        filled: true,
        fillColor: pageBackground,
        border: OutlineInputBorder(
          borderRadius:
          BorderRadius.circular(15),
          borderSide: BorderSide.none,
        ),
        focusedBorder:
        OutlineInputBorder(
          borderRadius:
          BorderRadius.circular(15),
          borderSide: const BorderSide(
            color: primaryOrange,
            width: 1.2,
          ),
        ),
      ),
    );
  }

  // =========================================================
  // EMAIL INFO
  // =========================================================

  void _showEmailInfo() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius:
            BorderRadius.circular(20),
          ),
          title: const Text(
            'Email Address',
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.email_outlined,
                color: primaryOrange,
                size: 45,
              ),
              const SizedBox(height: 15),
              Text(
                userEmail,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Your email is connected to your account.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () =>
                  Navigator.pop(context),
              child: const Text(
                'Close',
                style: TextStyle(
                  color: primaryOrange,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  // =========================================================
  // MESSAGE
  // =========================================================

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
        .showSnackBar(
      SnackBar(
        content: Text(message),
        behavior:
        SnackBarBehavior.floating,
        duration:
        const Duration(seconds: 3),
      ),
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    addressController.dispose();
    newPasswordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }
}