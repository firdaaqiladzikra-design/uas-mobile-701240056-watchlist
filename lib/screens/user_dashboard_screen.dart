
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/movie_model.dart';
import '../providers/watchlist_provider.dart';

class UserDashboardScreen extends StatefulWidget {
  final int userId;

  const UserDashboardScreen({
    super.key,
    required this.userId,
  });

  @override
  State<UserDashboardScreen> createState() =>
      _UserDashboardScreenState();
}

class _UserDashboardScreenState extends State<UserDashboardScreen> {
  static const Color bgColor = Color(0xFF09090B);
  static const Color cardColor = Color(0xFF181316);
  static const Color redColor = Color(0xFFB3263D);

  final TextEditingController _searchController =
      TextEditingController();
  final ImagePicker _imagePicker = ImagePicker();

  // Key SharedPreferences khusus untuk setiap akun.
  String get _profileNameKey => 'profile_name_${widget.userId}';
  String get _profileEmailKey => 'profile_email_${widget.userId}';
  String get _profileImageKey => 'profile_image_${widget.userId}';
  String get _notificationsKey =>
      'notifications_enabled_${widget.userId}';
  String get _showEmailKey => 'show_email_${widget.userId}';

  String _searchQuery = '';
  int _selectedPage = 0;
  String _selectedFilter = 'All';

  String _profileName = 'Movie Lover';
  String _profileEmail = '';
  String? _profileImagePath;
  bool _profileLoading = true;
  bool _notificationsEnabled = true;
  bool _showEmail = true;

  @override
  void initState() {
    super.initState();

    _loadProfile();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;

      final provider = context.read<WatchlistProvider>();

      provider.setUserId(widget.userId);

      await provider.loadCatalogMovies();
      await provider.loadWatchlistMovies();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // Memuat profil sesuai userId yang sedang login.
  Future<void> _loadProfile() async {
    final prefs = await SharedPreferences.getInstance();

    // Memindahkan data profil lama ke key akun pertama.
    if (widget.userId == 1) {
      if (!prefs.containsKey(_profileNameKey) &&
          prefs.containsKey('profile_name')) {
        await prefs.setString(
          _profileNameKey,
          prefs.getString('profile_name')!,
        );
      }

      if (!prefs.containsKey(_profileEmailKey) &&
          prefs.containsKey('profile_email')) {
        await prefs.setString(
          _profileEmailKey,
          prefs.getString('profile_email')!,
        );
      }

      if (!prefs.containsKey(_profileImageKey) &&
          prefs.containsKey('profile_image')) {
        await prefs.setString(
          _profileImageKey,
          prefs.getString('profile_image')!,
        );
      }
    }

    if (!mounted) return;

    setState(() {
      _profileName =
          prefs.getString(_profileNameKey) ?? 'Movie Lover';
      _profileEmail =
          prefs.getString(_profileEmailKey) ?? '';
      _profileImagePath = prefs.getString(_profileImageKey);
      _notificationsEnabled =
          prefs.getBool(_notificationsKey) ?? true;
      _showEmail = prefs.getBool(_showEmailKey) ?? true;
      _profileLoading = false;
    });
  }

  Future<void> _saveProfile({
    required String name,
    required String email,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(_profileNameKey, name);
    await prefs.setString(_profileEmailKey, email);

    if (!mounted) return;

    setState(() {
      _profileName = name;
      _profileEmail = email;
    });

    _showMessage('Profile berhasil diperbarui!');
  }

  Future<void> _pickProfilePhoto() async {
    try {
      final pickedImage = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );

      if (pickedImage == null) return;

      final directory = await getApplicationDocumentsDirectory();
      final extension = pickedImage.name.contains('.')
          ? pickedImage.name.split('.').last
          : 'jpg';

      final savedPath =
          '${directory.path}/profile_${widget.userId}_${DateTime.now().microsecondsSinceEpoch}.$extension';

      final savedImage = await File(pickedImage.path).copy(savedPath);

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_profileImageKey, savedImage.path);

      if (!mounted) return;

      setState(() {
        _profileImagePath = savedImage.path;
      });

      _showMessage('Foto profil berhasil diganti!');
    } catch (e) {
      _showMessage(
        'Gagal mengganti foto profil.',
        success: false,
      );
    }
  }

  Future<void> _removeProfilePhoto() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_profileImageKey);

    if (!mounted) return;

    setState(() {
      _profileImagePath = null;
    });

    _showMessage('Foto profil berhasil dihapus.');
  }

  Future<void> _editProfile() async {
    final nameController =
        TextEditingController(text: _profileName);
    final emailController =
        TextEditingController(text: _profileEmail);
    final formKey = GlobalKey<FormState>();

    try {
      final result = await showDialog<bool>(
        context: context,
        builder: (dialogContext) {
          return AlertDialog(
            backgroundColor: cardColor,
            title: const Text(
              'Edit Profile',
              style: TextStyle(color: Colors.white),
            ),
            content: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      controller: nameController,
                      style: const TextStyle(color: Colors.white),
                      decoration: _inputDecoration('Full Name'),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Nama tidak boleh kosong';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 15),
                    TextFormField(
                      controller: emailController,
                      keyboardType: TextInputType.emailAddress,
                      style: const TextStyle(color: Colors.white),
                      decoration: _inputDecoration('Email Address'),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Email tidak boleh kosong';
                        }

                        if (!RegExp(
                          r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                        ).hasMatch(value.trim())) {
                          return 'Format email tidak valid';
                        }

                        return null;
                      },
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () =>
                    Navigator.pop(dialogContext, false),
                child: const Text(
                  'Cancel',
                  style: TextStyle(color: Colors.white60),
                ),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: redColor,
                  foregroundColor: Colors.white,
                ),
                onPressed: () {
                  if (formKey.currentState!.validate()) {
                    Navigator.pop(dialogContext, true);
                  }
                },
                child: const Text('Save'),
              ),
            ],
          );
        },
      );

      if (result == true && mounted) {
        await _saveProfile(
          name: nameController.text.trim(),
          email: emailController.text.trim(),
        );
      }
    } finally {
      nameController.dispose();
      emailController.dispose();
    }
  }

  Future<void> _showPhotoOptions() async {
    showModalBottomSheet(
      context: context,
      backgroundColor: cardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(20),
        ),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Profile Photo',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 15),
                ListTile(
                  leading: const Icon(
                    Icons.photo_library_outlined,
                    color: redColor,
                  ),
                  title: const Text(
                    'Choose from Gallery',
                    style: TextStyle(color: Colors.white),
                  ),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _pickProfilePhoto();
                  },
                ),
                if (_profileImagePath != null)
                  ListTile(
                    leading: const Icon(
                      Icons.delete_outline,
                      color: Colors.redAccent,
                    ),
                    title: const Text(
                      'Remove Photo',
                      style: TextStyle(color: Colors.white),
                    ),
                    onTap: () {
                      Navigator.pop(sheetContext);
                      _removeProfilePhoto();
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _showAccountSettings() async {
    showModalBottomSheet(
      context: context,
      backgroundColor: cardColor,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(22),
        ),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 20, 18, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Account Settings',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 5),
                const Text(
                  'Manage your account preferences.',
                  style: TextStyle(
                    color: Colors.white54,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 18),
                _profileMenuItem(
                  icon: Icons.person_outline,
                  title: 'Edit Profile',
                  subtitle: 'Change name, email, and photo',
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _editProfile();
                  },
                ),
                const Divider(color: Colors.white10),
                _profileMenuItem(
                  icon: Icons.notifications_none,
                  title: 'Notifications',
                  subtitle: 'Manage notification preferences',
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _showNotificationSettings();
                  },
                ),
                const Divider(color: Colors.white10),
                _profileMenuItem(
                  icon: Icons.security_outlined,
                  title: 'Privacy & Security',
                  subtitle: 'Manage your profile privacy',
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _showPrivacySettings();
                  },
                ),
                const Divider(color: Colors.white10),
                _profileMenuItem(
                  icon: Icons.info_outline,
                  title: 'About App',
                  subtitle: 'Information about WATCHLIST',
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _showAboutApp();
                  },
                ),
                const Divider(color: Colors.white10),
                _profileMenuItem(
                  icon: Icons.logout,
                  title: 'Log Out',
                  subtitle: 'Leave your user account',
                  iconColor: Colors.redAccent,
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _logout();
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _showNotificationSettings() async {
    final prefs = await SharedPreferences.getInstance();

    if (!mounted) return;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: cardColor,
              title: const Text(
                'Notifications',
                style: TextStyle(color: Colors.white),
              ),
              content: SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text(
                  'Enable Notifications',
                  style: TextStyle(color: Colors.white),
                ),
                subtitle: const Text(
                  'Notification preference for WATCHLIST.',
                  style: TextStyle(color: Colors.white54),
                ),
                value: _notificationsEnabled,
                activeThumbColor: redColor,
                onChanged: (value) async {
                  setDialogState(() {
                    _notificationsEnabled = value;
                  });

                  setState(() {
                    _notificationsEnabled = value;
                  });

                  await prefs.setBool(_notificationsKey, value);
                },
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text(
                    'Close',
                    style: TextStyle(color: redColor),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _showPrivacySettings() async {
    final prefs = await SharedPreferences.getInstance();

    if (!mounted) return;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: cardColor,
              title: const Text(
                'Privacy & Security',
                style: TextStyle(color: Colors.white),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text(
                      'Show Email on Profile',
                      style: TextStyle(color: Colors.white),
                    ),
                    subtitle: const Text(
                      'Display your email on your profile page.',
                      style: TextStyle(color: Colors.white54),
                    ),
                    value: _showEmail,
                    activeThumbColor: redColor,
                    onChanged: (value) async {
                      setDialogState(() {
                        _showEmail = value;
                      });

                      setState(() {
                        _showEmail = value;
                      });

                      await prefs.setBool(_showEmailKey, value);
                    },
                  ),
                  const Divider(color: Colors.white10),
                  const ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      Icons.lock_outline,
                      color: redColor,
                    ),
                    title: Text(
                      'Local Data Storage',
                      style: TextStyle(color: Colors.white),
                    ),
                    subtitle: Text(
                      'Your profile information is stored locally '
                      'on this device.',
                      style: TextStyle(
                        color: Colors.white54,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text(
                    'Close',
                    style: TextStyle(color: redColor),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showAboutApp() {
    showAboutDialog(
      context: context,
      applicationName: 'WATCHLIST',
      applicationVersion: '1.0.0',
      applicationIcon: const Icon(
        Icons.movie_filter,
        color: redColor,
        size: 35,
      ),
      children: const [
        Text(
          'WATCHLIST adalah aplikasi rekomendasi film '
          'dan pengelola watchlist pribadi.',
        ),
      ],
    );
  }

  Future<void> _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: cardColor,
          title: const Text(
            'Log Out?',
            style: TextStyle(color: Colors.white),
          ),
          content: const Text(
            'Are you sure you want to leave your account?',
            style: TextStyle(color: Colors.white70),
          ),
          actions: [
            TextButton(
              onPressed: () =>
                  Navigator.pop(dialogContext, false),
              child: const Text(
                'Cancel',
                style: TextStyle(color: Colors.white60),
              ),
            ),
            TextButton(
              onPressed: () =>
                  Navigator.pop(dialogContext, true),
              child: const Text(
                'Log Out',
                style: TextStyle(color: redColor),
              ),
            ),
          ],
        );
      },
    );

    if (confirm == true && mounted) {
      Navigator.of(context).pop();
    }
  }

  void _showMessage(String message, {bool success = true}) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor:
              success ? const Color(0xFF2E7D32) : redColor,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 3),
        ),
      );
  }

  Future<void> _addToWatchlist(Movie movie) async {
    final provider = context.read<WatchlistProvider>();

    final alreadyAdded = provider.watchlistMovies.any(
      (item) =>
          item.title.toLowerCase() == movie.title.toLowerCase(),
    );

    if (alreadyAdded) {
      _showMessage(
        'Film ini sudah ada di watchlist kamu.',
        success: false,
      );
      return;
    }

    final userMovie = Movie(
      title: movie.title,
      type: movie.type,
      genre: movie.genre,
      year: movie.year,
      rating: 0,
      status: 'Planned',
      note: '',
      posterPath: movie.posterPath,
    );

    try {
      await provider.addWatchlistMovie(userMovie);
      _showMessage('Film berhasil ditambahkan ke watchlist!');
    } catch (e) {
      _showMessage(
        'Gagal menambahkan film ke watchlist.',
        success: false,
      );
    }
  }

  Future<void> _editWatchlistMovie(Movie movie) async {
    String selectedStatus = movie.status;

    final ratingController = TextEditingController(
      text: movie.rating.toString(),
    );
    final noteController = TextEditingController(text: movie.note);
    final formKey = GlobalKey<FormState>();

    try {
      final result = await showDialog<bool>(
        context: context,
        builder: (dialogContext) {
          return StatefulBuilder(
            builder: (context, setDialogState) {
              return AlertDialog(
                backgroundColor: cardColor,
                title: Text(
                  'Edit ${movie.title}',
                  style: const TextStyle(color: Colors.white),
                ),
                content: SingleChildScrollView(
                  child: Form(
                    key: formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Watching Status',
                          style: TextStyle(color: Colors.white70),
                        ),
                        const SizedBox(height: 8),
                        DropdownButtonFormField<String>(
                          initialValue: selectedStatus,
                          dropdownColor: cardColor,
                          style: const TextStyle(color: Colors.white),
                          decoration: _inputDecoration('Status'),
                          items: [
                            'Planned',
                            'Watching',
                            'Completed',
                          ].map((status) {
                            return DropdownMenuItem(
                              value: status,
                              child: Text(status),
                            );
                          }).toList(),
                          onChanged: (value) {
                            if (value != null) {
                              setDialogState(() {
                                selectedStatus = value;
                              });
                            }
                          },
                        ),
                        const SizedBox(height: 18),
                        const Text(
                          'Your Rating (0-10)',
                          style: TextStyle(color: Colors.white70),
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: ratingController,
                          keyboardType:
                              const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          style: const TextStyle(color: Colors.white),
                          decoration: _inputDecoration('Example: 8.5'),
                          validator: (value) {
                            final rating =
                                double.tryParse(value ?? '');

                            if (rating == null ||
                                rating < 0 ||
                                rating > 10) {
                              return 'Rating harus 0 sampai 10';
                            }

                            return null;
                          },
                        ),
                        const SizedBox(height: 18),
                        const Text(
                          'Personal Note',
                          style: TextStyle(color: Colors.white70),
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: noteController,
                          maxLines: 3,
                          style: const TextStyle(color: Colors.white),
                          decoration:
                              _inputDecoration('Write your thoughts...'),
                        ),
                      ],
                    ),
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: () =>
                        Navigator.pop(dialogContext, false),
                    child: const Text(
                      'Cancel',
                      style: TextStyle(color: Colors.white60),
                    ),
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: redColor,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () {
                      if (formKey.currentState!.validate()) {
                        Navigator.pop(dialogContext, true);
                      }
                    },
                    child: const Text('Save Changes'),
                  ),
                ],
              );
            },
          );
        },
      );

      if (result != true || !mounted || movie.id == null) return;

      final updatedMovie = Movie(
        id: movie.id,
        title: movie.title,
        type: movie.type,
        genre: movie.genre,
        year: movie.year,
        rating: double.parse(ratingController.text),
        status: selectedStatus,
        note: noteController.text.trim(),
        posterPath: movie.posterPath,
      );

      await context
          .read<WatchlistProvider>()
          .updateWatchlistMovie(updatedMovie);

      _showMessage('Watchlist berhasil diperbarui!');
    } catch (e) {
      _showMessage(
        'Gagal memperbarui watchlist.',
        success: false,
      );
    } finally {
      ratingController.dispose();
      noteController.dispose();
    }
  }

  Future<void> _removeFromWatchlist(Movie movie) async {
    if (movie.id == null) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: cardColor,
        title: const Text(
          'Remove Movie?',
          style: TextStyle(color: Colors.white),
        ),
        content: Text(
          'Remove ${movie.title} from your watchlist?',
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () =>
                Navigator.pop(dialogContext, false),
            child: const Text(
              'Cancel',
              style: TextStyle(color: Colors.white60),
            ),
          ),
          TextButton(
            onPressed: () =>
                Navigator.pop(dialogContext, true),
            child: const Text(
              'Remove',
              style: TextStyle(color: redColor),
            ),
          ),
        ],
      ),
    );

    if (confirm != true || !mounted) return;

    try {
      await context
          .read<WatchlistProvider>()
          .deleteWatchlistMovie(movie.id!);

      _showMessage('Film berhasil dihapus dari watchlist!');
    } catch (e) {
      _showMessage(
        'Gagal menghapus film dari watchlist.',
        success: false,
      );
    }
  }

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      hintText: label,
      labelStyle: const TextStyle(color: Colors.white54),
      hintStyle: const TextStyle(color: Colors.white38),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Colors.white24),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: redColor),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Colors.red),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Colors.red),
      ),
    );
  }

  Widget _sectionTitle(String title, {String? subtitle}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
          ),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 5),
          Text(
            subtitle,
            style: const TextStyle(
              color: Colors.white54,
              fontSize: 12,
            ),
          ),
        ],
      ],
    );
  }

  Widget _featuredBanner(Movie? movie) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF8B1E2D),
            Color(0xFF42121E),
            Color(0xFF181316),
          ],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.local_fire_department,
                color: Colors.white,
                size: 20,
              ),
              SizedBox(width: 7),
              Text(
                'FEATURED COLLECTION',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 11,
                  letterSpacing: 2,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          Text(
            movie?.title ?? 'Discover Your Next Movie',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 25,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            movie == null
                ? 'Explore movies and create your own collection.'
                : '${movie.type} • ${movie.genre} • ${movie.year}',
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 13,
              vertical: 9,
            ),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.25),
              borderRadius: BorderRadius.circular(9),
            ),
            child: const Text(
              'YOUR PERSONAL MOVIE SPACE',
              style: TextStyle(
                color: Colors.white,
                fontSize: 10,
                letterSpacing: 1.5,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _posterPlaceholder() {
    return Container(
      width: 58,
      height: 65,
      decoration: BoxDecoration(
        color: redColor.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Icon(
        Icons.movie_outlined,
        color: redColor,
        size: 29,
      ),
    );
  }

  Widget _moviePoster(Movie movie) {
    return SizedBox(
      width: 58,
      height: 88,
      child: Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: movie.posterPath != null &&
                    movie.posterPath!.isNotEmpty
                ? Image.file(
                    File(movie.posterPath!),
                    width: 58,
                    height: 65,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return _posterPlaceholder();
                    },
                  )
                : _posterPlaceholder(),
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.star,
                color: Colors.amber,
                size: 12,
              ),
              const SizedBox(width: 2),
              Text(
                movie.rating.toString(),
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _recommendationCard(Movie movie, bool added) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white10),
      ),
      child: Row(
        children: [
          _moviePoster(movie),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  movie.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  '${movie.type} • ${movie.genre}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white54,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${movie.year}',
                  style: const TextStyle(
                    color: Colors.white54,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: added ? 'Already added' : 'Add to watchlist',
            onPressed: added ? null : () => _addToWatchlist(movie),
            icon: Icon(
              added ? Icons.check_circle : Icons.add_circle_outline,
              color: added ? Colors.greenAccent : redColor,
              size: 27,
            ),
          ),
        ],
      ),
    );
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'Planned':
        return const Color(0xFFFFB74D);
      case 'Watching':
        return const Color(0xFF42A5F5);
      case 'Completed':
        return const Color(0xFF66BB6A);
      default:
        return redColor;
    }
  }

  Widget _infoChip(String label, IconData icon) {
    final chipColor = _statusColor(label);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: chipColor.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(7),
        border: Border.all(
          color: chipColor.withValues(alpha: 0.4),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: chipColor, size: 13),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: chipColor,
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _watchlistCard(Movie movie) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white10),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _moviePoster(movie),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  movie.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  '${movie.type} • ${movie.genre} • ${movie.year}',
                  style: const TextStyle(
                    color: Colors.white54,
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 9),
                Wrap(
                  spacing: 7,
                  runSpacing: 6,
                  children: [
                    _infoChip(movie.status, Icons.visibility),
                    _infoChip('${movie.rating}/10', Icons.star),
                  ],
                ),
                if (movie.note.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    movie.note,
                    style: const TextStyle(
                      color: Colors.white54,
                      fontSize: 12,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
          PopupMenuButton<String>(
            color: cardColor,
            icon: const Icon(
              Icons.more_vert,
              color: Colors.white70,
            ),
            onSelected: (value) {
              if (value == 'edit') {
                _editWatchlistMovie(movie);
              } else if (value == 'remove') {
                _removeFromWatchlist(movie);
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(
                value: 'edit',
                child: Text(
                  'Edit Status & Rating',
                  style: TextStyle(color: Colors.white),
                ),
              ),
              PopupMenuItem(
                value: 'remove',
                child: Text(
                  'Remove from Watchlist',
                  style: TextStyle(color: redColor),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHomePage(
    List<Movie> recommendations,
    List<Movie> watchlist,
  ) {
    final filteredRecommendations = recommendations.where((movie) {
      return movie.title
              .toLowerCase()
              .contains(_searchQuery.toLowerCase()) ||
          movie.genre
              .toLowerCase()
              .contains(_searchQuery.toLowerCase());
    }).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Hello, $_profileName!',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 25,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Discover movies and build your own watchlist.',
            style: TextStyle(
              color: Colors.white54,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 22),
          _featuredBanner(
            recommendations.isEmpty ? null : recommendations.first,
          ),
          const SizedBox(height: 27),
          _sectionTitle(
            'FIND YOUR NEXT MOVIE',
            subtitle: 'Search by movie title or genre.',
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _searchController,
            style: const TextStyle(color: Colors.white),
            onChanged: (value) {
              setState(() => _searchQuery = value);
            },
            decoration: InputDecoration(
              hintText: 'Search movies...',
              hintStyle: const TextStyle(color: Colors.white38),
              prefixIcon: const Icon(
                Icons.search,
                color: redColor,
              ),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(
                        Icons.close,
                        color: Colors.white54,
                      ),
                      onPressed: () {
                        _searchController.clear();
                        setState(() {
                          _searchQuery = '';
                        });
                      },
                    )
                  : null,
              filled: true,
              fillColor: cardColor,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 25),
          _sectionTitle(
            'RECOMMENDED FOR YOU',
            subtitle:
                '${filteredRecommendations.length} movies available',
          ),
          const SizedBox(height: 14),
          if (filteredRecommendations.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(22),
                child: Text(
                  recommendations.isEmpty
                      ? 'No recommendations available yet.'
                      : 'No movies match your search.',
                  style: const TextStyle(color: Colors.white54),
                  textAlign: TextAlign.center,
                ),
              ),
            )
          else
            ...filteredRecommendations.map((movie) {
              final added = watchlist.any(
                (item) =>
                    item.title.toLowerCase() ==
                    movie.title.toLowerCase(),
              );

              return _recommendationCard(movie, added);
            }),
          const SizedBox(height: 25),
          const Center(
            child: Text(
              'WATCHLIST • MOVIE RECOMMENDATION',
              style: TextStyle(
                color: Colors.white24,
                fontSize: 10,
                letterSpacing: 1.5,
              ),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildWatchlistPage(List<Movie> watchlist) {
    final filteredWatchlist = _selectedFilter == 'All'
        ? watchlist
        : watchlist
            .where((movie) => movie.status == _selectedFilter)
            .toList();

    const filters = [
      'All',
      'Planned',
      'Watching',
      'Completed',
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle(
            'MY WATCHLIST',
            subtitle: '${watchlist.length} movies saved',
          ),
          const SizedBox(height: 20),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: filters.map((filter) {
                final selected = _selectedFilter == filter;

                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(filter),
                    selected: selected,
                    onSelected: (_) {
                      setState(() {
                        _selectedFilter = filter;
                      });
                    },
                    selectedColor: redColor,
                    backgroundColor: cardColor,
                    labelStyle: TextStyle(
                      color: selected
                          ? Colors.white
                          : Colors.white70,
                      fontWeight: FontWeight.w600,
                    ),
                    side: BorderSide(
                      color: selected ? redColor : Colors.white12,
                    ),
                    showCheckmark: false,
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 20),
          if (filteredWatchlist.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                children: [
                  const Icon(
                    Icons.bookmark_border,
                    color: Colors.white38,
                    size: 42,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    watchlist.isEmpty
                        ? 'Your watchlist is still empty.'
                        : 'No movies in $_selectedFilter.',
                    style: const TextStyle(
                      color: Colors.white70,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Movies you save will appear here.',
                    style: TextStyle(
                      color: Colors.white38,
                      fontSize: 12,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            )
          else
            ...filteredWatchlist.map(_watchlistCard),
          const SizedBox(height: 25),
        ],
      ),
    );
  }

  Widget _profileAvatar() {
    final hasPhoto = _profileImagePath != null &&
        File(_profileImagePath!).existsSync();

    return Stack(
      children: [
        Container(
          width: 105,
          height: 105,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: redColor.withValues(alpha: 0.2),
            border: Border.all(
              color: redColor,
              width: 2,
            ),
          ),
          child: ClipOval(
            child: hasPhoto
                ? Image.file(
                    File(_profileImagePath!),
                    fit: BoxFit.cover,
                    width: 105,
                    height: 105,
                    errorBuilder: (context, error, stackTrace) {
                      return const Icon(
                        Icons.person,
                        color: Colors.white,
                        size: 55,
                      );
                    },
                  )
                : const Icon(
                    Icons.person,
                    color: Colors.white,
                    size: 55,
                  ),
          ),
        ),
        Positioned(
          bottom: 0,
          right: 0,
          child: InkWell(
            onTap: _showPhotoOptions,
            borderRadius: BorderRadius.circular(20),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: const BoxDecoration(
                color: redColor,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.camera_alt,
                color: Colors.white,
                size: 16,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _profileMenuItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    Color iconColor = redColor,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 4,
      ),
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: iconColor.withValues(alpha: 0.13),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(
          icon,
          color: iconColor,
          size: 21,
        ),
      ),
      title: Text(
        title,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w600,
          fontSize: 13,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(
          color: Colors.white54,
          fontSize: 11,
        ),
      ),
      trailing: const Icon(
        Icons.chevron_right,
        color: Colors.white38,
      ),
      onTap: onTap,
    );
  }

  Widget _profileStat(
    String label,
    String value,
    IconData icon,
  ) {
    return Row(
      children: [
        Icon(icon, color: redColor, size: 21),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 13,
            ),
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
      ],
    );
  }

  Widget _buildProfilePage(List<Movie> watchlist) {
    final planned = watchlist
        .where((movie) => movie.status == 'Planned')
        .length;
    final watching = watchlist
        .where((movie) => movie.status == 'Watching')
        .length;
    final completed = watchlist
        .where((movie) => movie.status == 'Completed')
        .length;

    if (_profileLoading) {
      return const Center(
        child: CircularProgressIndicator(color: redColor),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle(
            'MY PROFILE',
            subtitle: 'Manage your personal account.',
          ),
          const SizedBox(height: 22),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Colors.white10),
            ),
            child: Column(
              children: [
                _profileAvatar(),
                const SizedBox(height: 14),
                Text(
                  _profileName,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  !_showEmail || _profileEmail.isEmpty
                      ? 'WATCHLIST User'
                      : _profileEmail,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white54,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _editProfile,
                    icon: const Icon(Icons.edit, size: 17),
                    label: const Text('Edit Profile'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: redColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 25),
          _sectionTitle('YOUR MOVIE COLLECTION'),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              children: [
                _profileStat(
                  'Total Movies',
                  watchlist.length.toString(),
                  Icons.movie_outlined,
                ),
                const Divider(color: Colors.white10, height: 25),
                _profileStat(
                  'Planned',
                  planned.toString(),
                  Icons.bookmark_border,
                ),
                const Divider(color: Colors.white10, height: 25),
                _profileStat(
                  'Watching',
                  watching.toString(),
                  Icons.visibility_outlined,
                ),
                const Divider(color: Colors.white10, height: 25),
                _profileStat(
                  'Completed',
                  completed.toString(),
                  Icons.check_circle_outline,
                ),
              ],
            ),
          ),
          const SizedBox(height: 25),
          _sectionTitle('ACCOUNT'),
          const SizedBox(height: 10),
          Container(
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              children: [
                _profileMenuItem(
                  icon: Icons.person_outline,
                  title: 'Edit Profile',
                  subtitle: 'Change your name and email',
                  onTap: _editProfile,
                ),
                const Divider(
                  color: Colors.white10,
                  height: 1,
                  indent: 15,
                  endIndent: 15,
                ),
                _profileMenuItem(
                  icon: Icons.settings_outlined,
                  title: 'Account Settings',
                  subtitle: 'Manage your account preferences',
                  onTap: _showAccountSettings,
                ),
                const Divider(
                  color: Colors.white10,
                  height: 1,
                  indent: 15,
                  endIndent: 15,
                ),
                _profileMenuItem(
                  icon: Icons.info_outline,
                  title: 'About WATCHLIST',
                  subtitle: 'Information about this application',
                  onTap: _showAboutApp,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _logout,
              icon: const Icon(Icons.logout),
              label: const Text('Log Out'),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.redAccent,
                side: const BorderSide(
                  color: Colors.redAccent,
                ),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          const SizedBox(height: 25),
          const Center(
            child: Text(
              'WATCHLIST • YOUR PERSONAL MOVIE SPACE',
              style: TextStyle(
                color: Colors.white24,
                fontSize: 10,
                letterSpacing: 1.2,
              ),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<WatchlistProvider>();
    final recommendations = provider.catalogMovies;
    final watchlist = provider.watchlistMovies;

    const pageTitles = [
      'WATCHLIST',
      'MY WATCHLIST',
      'PROFILE',
    ];

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text(
          pageTitles[_selectedPage],
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            letterSpacing: 3,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: provider.isLoading
            ? const Center(
                child: CircularProgressIndicator(color: redColor),
              )
            : provider.error != null
                ? Center(
                    child: Text(
                      'Error: ${provider.error}',
                      style: const TextStyle(color: Colors.white),
                    ),
                  )
                : IndexedStack(
                    index: _selectedPage,
                    children: [
                      _buildHomePage(recommendations, watchlist),
                      _buildWatchlistPage(watchlist),
                      _buildProfilePage(watchlist),
                    ],
                  ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedPage,
        onTap: (index) {
          setState(() {
            _selectedPage = index;
          });
        },
        backgroundColor: const Color(0xFF1A1013),
        selectedItemColor: Colors.white,
        unselectedItemColor: Colors.white54,
        selectedFontSize: 12,
        unselectedFontSize: 11,
        type: BottomNavigationBarType.fixed,
        elevation: 12,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bookmark_border),
            activeIcon: Icon(Icons.bookmark),
            label: 'Watchlist',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
