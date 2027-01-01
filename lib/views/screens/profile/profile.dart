import 'dart:async';

import 'package:classified_marketplace_demo/services/app_error_handler.dart';
import 'package:classified_marketplace_demo/services/auth_service.dart';
import 'package:classified_marketplace_demo/services/supabase_service.dart';
import 'package:classified_marketplace_demo/views/screens/authentication/auth_screen.dart';
import 'package:classified_marketplace_demo/views/screens/profile/components/settings.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, this.authService});

  final AuthService? authService;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();

  StreamSubscription<AuthState>? _authSubscription;
  Map<String, dynamic>? _profile;
  String? _userId;
  bool _loading = true;
  bool _saving = false;
  bool _editing = false;
  String? _error;
  String? _message;

  AuthService? get _auth {
    if (widget.authService != null) return widget.authService;
    return Get.isRegistered<AuthService>() ? Get.find<AuthService>() : null;
  }

  bool get _configured =>
      widget.authService != null || SupabaseService.isInitialized;

  @override
  void initState() {
    super.initState();
    final auth = _auth;
    _authSubscription = auth?.listenToAuthStateChanges((_) {
      if (mounted) _loadProfile();
    });
    _loadProfile();
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  String _errorMessage(Object error) => AppErrorHandler.from(
        error,
        fallback: 'The profile could not be loaded. Please try again.',
      ).message;

  void _clearIdentity() {
    _userId = null;
    _profile = null;
    _nameController.clear();
    _emailController.clear();
    _phoneController.clear();
    _editing = false;
  }

  Future<void> _loadProfile() async {
    final auth = _auth;
    if (!mounted) return;
    if (!_configured || auth == null) {
      setState(() {
        _clearIdentity();
        _loading = false;
      });
      return;
    }

    setState(() => _loading = true);
    try {
      final user = auth.currentUser;
      if (user == null) {
        if (mounted) {
          setState(() {
            _clearIdentity();
            _loading = false;
          });
        }
        return;
      }
      await auth.ensureProfile();
      final profile = await auth.getOwnProfile();
      if (!mounted) return;
      setState(() {
        _userId = user.id;
        _profile = profile;
        _emailController.text = user.email ?? '';
        _nameController.text = profile?['full_name']?.toString() ?? '';
        _phoneController.text = profile?['phone']?.toString() ?? '';
        _loading = false;
        _error = null;
      });
    } on Object catch (error) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = _errorMessage(error);
        });
      }
    }
  }

  Future<void> _openSignIn() async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute<bool>(
        builder: (_) => AuthScreen(authService: _auth),
      ),
    );
    if (result == true) await _loadProfile();
  }

  Future<void> _saveProfile() async {
    final auth = _auth;
    if (auth == null || _userId == null || _saving) return;
    if (_nameController.text.trim().length > 120) {
      setState(() => _error = 'Name must contain at most 120 characters.');
      return;
    }
    if (_phoneController.text.trim().length > 40) {
      setState(() => _error = 'Phone must contain at most 40 characters.');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
      _message = null;
    });
    try {
      await auth.updateOwnProfile(
        fullName: _nameController.text,
        phone: _phoneController.text,
      );
      if (mounted) {
        setState(() {
          _editing = false;
          _message = 'Profile updated.';
        });
      }
      await _loadProfile();
    } on Object catch (error) {
      if (mounted) setState(() => _error = _errorMessage(error));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _cancelEditing() {
    setState(() {
      _nameController.text = _profile?['full_name']?.toString() ?? '';
      _phoneController.text = _profile?['phone']?.toString() ?? '';
      _editing = false;
      _error = null;
    });
  }

  Future<void> _signOut() async {
    final auth = _auth;
    if (auth == null) return;
    setState(() => _saving = true);
    try {
      await auth.signOut();
      if (mounted) {
        setState(() {
          _clearIdentity();
          _message = 'Signed out.';
        });
      }
    } on Object catch (error) {
      if (mounted) setState(() => _error = _errorMessage(error));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Widget _buildProfileTab() {
    final scheme = Theme.of(context).colorScheme;
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (!_configured) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'Supabase is not configured. Set SUPABASE_URL and '
            'SUPABASE_ANON_KEY to use your profile.',
            textAlign: TextAlign.center,
            style: TextStyle(color: scheme.onSurfaceVariant),
          ),
        ),
      );
    }
    if (_userId == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.person_outline, size: 48, color: scheme.primary),
              const SizedBox(height: 16),
              Text(
                'Sign in to view and edit your profile.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              FilledButton(onPressed: _openSignIn, child: const Text('Sign in')),
            ],
          ),
        ),
      );
    }

    final displayName = _nameController.text.trim().isEmpty
        ? 'Afghan Bazar user'
        : _nameController.text.trim();
    final initials = displayName
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .take(2)
        .map((part) => part[0].toUpperCase())
        .join();
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 32,
                backgroundColor: scheme.primaryContainer,
                child: Text(
                  initials.isEmpty ? 'AB' : initials,
                  style: TextStyle(color: scheme.onPrimaryContainer),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(displayName, style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 4),
                    Text(
                      _emailController.text,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(_error!, style: TextStyle(color: scheme.error)),
            ),
          if (_message != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(_message!, style: TextStyle(color: scheme.primary)),
            ),
          if (_editing) ...[
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Full name',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _phoneController,
              decoration: const InputDecoration(
                labelText: 'Phone',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: FilledButton(
                    onPressed: _saving ? null : _saveProfile,
                    child: Text(_saving ? 'Saving…' : 'Save changes'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton(
                    onPressed: _saving ? null : _cancelEditing,
                    child: const Text('Cancel'),
                  ),
                ),
              ],
            ),
          ] else ...[
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.badge_outlined),
              title: const Text('Full name'),
              subtitle: Text(_nameController.text.isEmpty ? 'Not set' : _nameController.text),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.phone_outlined),
              title: const Text('Phone'),
              subtitle: Text(_phoneController.text.isEmpty ? 'Not set' : _phoneController.text),
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: _saving ? null : () => setState(() => _editing = true),
              child: const Text('Edit profile'),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: _saving ? null : _signOut,
              child: Text(_saving ? 'Signing out…' : 'Sign out'),
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Profile'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Profile'),
              Tab(text: 'Settings'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildProfileTab(),
            ProfileSettings(),
          ],
        ),
      ),
    );
  }
}
