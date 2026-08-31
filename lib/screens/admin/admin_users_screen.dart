import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const Color primaryOrange = Color(0xFFE76F20);
const Color lightOrange = Color(0xFFFFE9DC);
const Color pageBackground = Color(0xFFF8F7FC);

class AdminUsersScreen extends StatefulWidget {
  const AdminUsersScreen({super.key});

  @override
  State<AdminUsersScreen> createState() =>
      _AdminUsersScreenState();
}

class _AdminUsersScreenState
    extends State<AdminUsersScreen> {
  final supabase = Supabase.instance.client;

  bool loading = true;
  List<Map<String, dynamic>> users = [];

  @override
  void initState() {
    super.initState();
    loadUsers();
  }

  // =========================================================
  // LOAD USERS
  // =========================================================

  Future<void> loadUsers() async {
    setState(() {
      loading = true;
    });

    try {
      final response = await supabase
          .from('profiles')
          .select(
        'id, full_name, email, phone, address, avatar_url, role',
      )
          .order(
        'full_name',
        ascending: true,
      );

      if (!mounted) return;

      setState(() {
        users =
        List<Map<String, dynamic>>.from(
          response,
        );
        loading = false;
      });
    } on PostgrestException catch (e) {
      debugPrint(
        'USERS LOAD ERROR: ${e.message}',
      );

      if (!mounted) return;

      setState(() {
        loading = false;
      });

      showMessage(
        'Unable to load users: ${e.message}',
      );
    } catch (e) {
      debugPrint(
        'USERS LOAD ERROR: $e',
      );

      if (!mounted) return;

      setState(() {
        loading = false;
      });

      showMessage(
        'Unable to load users',
      );
    }
  }

  // =========================================================
  // USER DETAILS
  // =========================================================

  void openUserDetails(
      Map<String, dynamic> user,
      ) {
    final fullName =
    user['full_name']?.toString().trim();

    final name =
    fullName != null &&
        fullName.isNotEmpty
        ? fullName
        : 'Unknown User';

    final email =
        user['email']?.toString() ??
            'No email';

    final phone =
        user['phone']?.toString() ??
            'No phone';

    final address =
        user['address']?.toString() ??
            'No address';

    final role =
        user['role']?.toString() ??
            'customer';

    final avatar =
        user['avatar_url']?.toString() ?? '';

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
        return SafeArea(
          child: Padding(
            padding:
            const EdgeInsets.fromLTRB(
              20,
              24,
              20,
              25,
            ),
            child: SingleChildScrollView(
              child: Column(
                children: [
                  _buildAvatar(
                    name,
                    avatar,
                    size: 80,
                  ),

                  const SizedBox(height: 14),

                  Text(
                    name,
                    textAlign:
                    TextAlign.center,
                    style:
                    const TextStyle(
                      fontSize: 20,
                      fontWeight:
                      FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 6),

                  _buildRoleChip(role),

                  const SizedBox(height: 25),

                  _buildInfoRow(
                    Icons.email_outlined,
                    'Email',
                    email,
                  ),

                  const SizedBox(height: 14),

                  _buildInfoRow(
                    Icons.phone_outlined,
                    'Phone',
                    phone,
                  ),

                  const SizedBox(height: 14),

                  _buildInfoRow(
                    Icons.location_on_outlined,
                    'Address',
                    address,
                  ),

                  const SizedBox(height: 14),

                  _buildInfoRow(
                    Icons.badge_outlined,
                    'Role',
                    role,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // =========================================================
  // USER CARD
  // =========================================================

  Widget _buildUserCard(
      Map<String, dynamic> user,
      ) {
    final fullName =
    user['full_name']?.toString().trim();

    final name =
    fullName != null &&
        fullName.isNotEmpty
        ? fullName
        : 'Unknown User';

    final email =
        user['email']?.toString() ??
            'No email';

    final phone =
        user['phone']?.toString() ??
            'No phone';

    final role =
        user['role']?.toString() ??
            'customer';

    final avatar =
        user['avatar_url']?.toString() ?? '';

    return Container(
      margin:
      const EdgeInsets.only(
        bottom: 13,
      ),
      decoration:
      BoxDecoration(
        color: Colors.white,
        borderRadius:
        BorderRadius.circular(20),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () =>
              openUserDetails(user),
          borderRadius:
          BorderRadius.circular(20),
          child: Padding(
            padding:
            const EdgeInsets.all(15),
            child: Row(
              children: [
                _buildAvatar(
                  name,
                  avatar,
                  size: 52,
                ),

                const SizedBox(width: 13),

                Expanded(
                  child: Column(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        maxLines: 1,
                        overflow:
                        TextOverflow
                            .ellipsis,
                        style:
                        const TextStyle(
                          fontSize: 14,
                          fontWeight:
                          FontWeight.bold,
                        ),
                      ),

                      const SizedBox(
                        height: 4,
                      ),

                      Text(
                        email,
                        maxLines: 1,
                        overflow:
                        TextOverflow
                            .ellipsis,
                        style:
                        const TextStyle(
                          color: Colors.grey,
                          fontSize: 11,
                        ),
                      ),

                      const SizedBox(
                        height: 7,
                      ),

                      Row(
                        children: [
                          const Icon(
                            Icons
                                .phone_outlined,
                            size: 13,
                            color: Colors.grey,
                          ),
                          const SizedBox(
                            width: 4,
                          ),
                          Expanded(
                            child: Text(
                              phone,
                              maxLines: 1,
                              overflow:
                              TextOverflow
                                  .ellipsis,
                              style:
                              const TextStyle(
                                color:
                                Colors.grey,
                                fontSize: 10,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 8),

                Column(
                  children: [
                    _buildRoleChip(role),

                    const SizedBox(
                      height: 5,
                    ),

                    const Icon(
                      Icons
                          .chevron_right_rounded,
                      color: Colors.grey,
                      size: 20,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // =========================================================
  // AVATAR
  // =========================================================

  Widget _buildAvatar(
      String name,
      String avatarUrl, {
        required double size,
      }) {
    if (avatarUrl.isNotEmpty) {
      return ClipOval(
        child: Image.network(
          avatarUrl,
          height: size,
          width: size,
          fit: BoxFit.cover,
          errorBuilder:
              (context, error, stackTrace) {
            return _defaultAvatar(
              name,
              size,
            );
          },
        ),
      );
    }

    return _defaultAvatar(
      name,
      size,
    );
  }

  Widget _defaultAvatar(
      String name,
      double size,
      ) {
    final firstLetter =
    name.isNotEmpty
        ? name[0].toUpperCase()
        : 'U';

    return Container(
      height: size,
      width: size,
      decoration:
      const BoxDecoration(
        color: lightOrange,
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: Text(
        firstLetter,
        style: TextStyle(
          color: primaryOrange,
          fontSize: size * 0.36,
          fontWeight:
          FontWeight.bold,
        ),
      ),
    );
  }

  // =========================================================
  // ROLE CHIP
  // =========================================================

  Widget _buildRoleChip(
      String role,
      ) {
    final isAdmin =
        role.toLowerCase() == 'admin';

    return Container(
      padding:
      const EdgeInsets.symmetric(
        horizontal: 9,
        vertical: 5,
      ),
      decoration:
      BoxDecoration(
        color: isAdmin
            ? primaryOrange.withValues(
          alpha: 0.12,
        )
            : lightOrange,
        borderRadius:
        BorderRadius.circular(20),
      ),
      child: Text(
        _capitalize(role),
        style: TextStyle(
          color: primaryOrange,
          fontSize: 9,
          fontWeight:
          FontWeight.bold,
        ),
      ),
    );
  }

  // =========================================================
  // INFO ROW
  // =========================================================

  Widget _buildInfoRow(
      IconData icon,
      String title,
      String value,
      ) {
    return Row(
      crossAxisAlignment:
      CrossAxisAlignment.start,
      children: [
        Container(
          height: 42,
          width: 42,
          decoration:
          BoxDecoration(
            color: lightOrange,
            borderRadius:
            BorderRadius.circular(
              12,
            ),
          ),
          child: Icon(
            icon,
            color: primaryOrange,
            size: 21,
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
                style:
                const TextStyle(
                  color: Colors.grey,
                  fontSize: 11,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style:
                const TextStyle(
                  fontWeight:
                  FontWeight.w600,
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

  String _capitalize(
      String value,
      ) {
    if (value.isEmpty) return value;

    return value[0].toUpperCase() +
        value.substring(1);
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
          'Manage Users',
          style: TextStyle(
            color: Color(0xFF20202A),
            fontWeight:
            FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            onPressed: loadUsers,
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
          : users.isEmpty
          ? _buildEmptyState()
          : RefreshIndicator(
        color: primaryOrange,
        onRefresh: loadUsers,
        child:
        ListView.builder(
          padding:
          const EdgeInsets.fromLTRB(
            20,
            10,
            20,
            30,
          ),
          itemCount:
          users.length,
          itemBuilder:
              (context, index) {
            return _buildUserCard(
              users[index],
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
      onRefresh: loadUsers,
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
                        .people_outline_rounded,
                    color:
                    primaryOrange,
                    size: 42,
                  ),
                ),
                const SizedBox(
                  height: 18,
                ),
                const Text(
                  'No Users Found',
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
                  'Registered users will appear here.',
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