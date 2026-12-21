
import 'package:flutter/material.dart';
import 'admin_login_screen.dart';
import 'user_dashboard_screen.dart';

class RoleSelectionScreen extends StatelessWidget {
  const RoleSelectionScreen({super.key});

  static const Color red = Color(0xFFE51D35);
  static const Color darkRed = Color(0xFF650B19);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF050505),
      body: Stack(
        children: [
          // Background cinematic merah
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(-0.7, -0.6),
                  radius: 1.2,
                  colors: [
                    Color(0xFF60101C),
                    Color(0xFF190609),
                    Color(0xFF050505),
                  ],
                ),
              ),
            ),
          ),

          // Efek cahaya merah bagian bawah
          Positioned(
            bottom: -100,
            left: -100,
            right: -100,
            child: Container(
              height: 260,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(200),
                boxShadow: [
                  BoxShadow(
                    color: red.withValues(alpha: 0.30),
                    blurRadius: 90,
                    spreadRadius: 25,
                  ),
                ],
              ),
            ),
          ),

          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 28,
                        vertical: 20,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          // Dekorasi film
                          SizedBox(
                            height: constraints.maxHeight * 0.30,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                Positioned(
                                  left: -25,
                                  top: 15,
                                  child: Icon(
                                    Icons.album_rounded,
                                    size: 175,
                                    color: Colors.white.withValues(
                                      alpha: 0.22,
                                    ),
                                  ),
                                ),
                                Positioned(
                                  right: -5,
                                  top: 20,
                                  child: Icon(
                                    Icons.local_movies_rounded,
                                    size: 105,
                                    color: Colors.white.withValues(
                                      alpha: 0.75,
                                    ),
                                  ),
                                ),
                                Positioned(
                                  top: 65,
                                  child: Icon(
                                    Icons.movie_creation_rounded,
                                    size: 105,
                                    color: red,
                                  ),
                                ),
                                const Positioned(
                                  right: 35,
                                  bottom: 10,
                                  child: Icon(
                                    Icons.star,
                                    color: Color(0xFFE51D35),
                                    size: 25,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // Branding
                          Column(
                            children: [
                              RichText(
                                text: const TextSpan(
                                  children: [
                                    TextSpan(
                                      text: 'WATCH',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 39,
                                        fontWeight: FontWeight.w900,
                                        fontStyle: FontStyle.italic,
                                        letterSpacing: -2,
                                      ),
                                    ),
                                    TextSpan(
                                      text: 'LIST',
                                      style: TextStyle(
                                        color: red,
                                        fontSize: 39,
                                        fontWeight: FontWeight.w900,
                                        fontStyle: FontStyle.italic,
                                        letterSpacing: -2,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 12),
                              const Text(
                                'Movie Recommendation\n& Personal Watchlist',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 15,
                                  height: 1.5,
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 55),

                          const Text(
                            'Choose Your Role',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),

                          const SizedBox(height: 22),

                          // Admin - masuk ke halaman login
                          _roleButton(
                            context,
                            title: 'Admin',
                            subtitle: 'Manage movie recommendations',
                            icon: Icons.verified_user_rounded,
                            isAdmin: true,
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      const AdminLoginScreen(),
                                ),
                              );
                            },
                          ),

                          const SizedBox(height: 15),

                          // User - tetap langsung masuk dashboard
                          _roleButton(
                            context,
                            title: 'User',
                            subtitle: 'Explore and manage your watchlist',
                            icon: Icons.person_rounded,
                            isAdmin: false,
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      const UserDashboardScreen(),
                                ),
                              );
                            },
                          ),

                          const SizedBox(height: 65),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _roleButton(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required bool isAdmin,
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 76,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          elevation: isAdmin ? 8 : 0,
          shadowColor: red.withValues(alpha: 0.4),
          backgroundColor: isAdmin
              ? red
              : const Color(0xFF111114),
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(17),
            side: BorderSide(
              color: isAdmin
                  ? const Color(0xFFFF5265)
                  : const Color(0xFFB33B49),
              width: 1.5,
            ),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 18),
        ),
        child: Row(
          children: [
            Icon(icon, size: 30),
            const SizedBox(width: 17),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 11,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              size: 29,
            ),
          ],
        ),
      ),
    );
  }
}
