import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:budgeting_app/providers/user_profile_provider.dart';
import 'package:budgeting_app/providers/auth_provider.dart';
import 'package:budgeting_app/models/user_profile.dart';

class UserProfileScreen extends StatefulWidget {
  const UserProfileScreen({super.key});

  @override
  State<UserProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends State<UserProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _displayNameController = TextEditingController();
  final _bioController = TextEditingController();
  final _monthlyBudgetController = TextEditingController();
  final _hourlyWageController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadProfileData();
  }

  void _loadProfileData() {
    final profile = context.read<UserProfileProvider>().userProfile;
    if (profile != null) {
      _displayNameController.text = profile.displayName ?? '';
      _bioController.text = profile.bio ?? '';
      _monthlyBudgetController.text = profile.monthlyBudget?.toString() ?? '';
      _hourlyWageController.text = profile.hourlyWage != null
          ? profile.hourlyWage!.toStringAsFixed(
              profile.hourlyWage! % 1 == 0 ? 0 : 2,
            )
          : '';
    }
  }

  @override
  void dispose() {
    _displayNameController.dispose();
    _bioController.dispose();
    _monthlyBudgetController.dispose();
    _hourlyWageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => _showSignOutDialog(context),
            tooltip: 'Sign Out',
          ),
        ],
      ),
      body: Consumer<UserProfileProvider>(
        builder: (context, profileProvider, child) {
          final profile = profileProvider.userProfile;
          
          if (profile == null) {
            return const Center(
              child: Text('No profile data available'),
            );
          }

          return SingleChildScrollView(
            child: Column(
              children: [
                // Profile Header
                _buildProfileHeader(context, profile),
                
                const SizedBox(height: 24),
                
                // Edit Profile Form
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Personal Information',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),
                        
                        // Display Name
                        TextFormField(
                          controller: _displayNameController,
                          decoration: const InputDecoration(
                            labelText: 'Display Name',
                            prefixIcon: Icon(Icons.person),
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter a display name';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        
                        // Bio
                        TextFormField(
                          controller: _bioController,
                          decoration: const InputDecoration(
                            labelText: 'Bio',
                            prefixIcon: Icon(Icons.info_outline),
                            border: OutlineInputBorder(),
                          ),
                          maxLines: 3,
                          maxLength: 200,
                        ),
                        const SizedBox(height: 16),
                        
                        // Email (Read-only)
                        TextFormField(
                          initialValue: profile.email ?? '',
                          decoration: const InputDecoration(
                            labelText: 'Email',
                            prefixIcon: Icon(Icons.email),
                            border: OutlineInputBorder(),
                          ),
                          enabled: false,
                        ),
                        const SizedBox(height: 24),
                        
                        Text(
                          'Budget Settings',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),
                        
                        // Monthly Budget
                        TextFormField(
                          controller: _monthlyBudgetController,
                          decoration: const InputDecoration(
                            labelText: 'Monthly Budget',
                            prefixIcon: Icon(Icons.attach_money),
                            border: OutlineInputBorder(),
                            helperText: 'Set your monthly spending limit',
                          ),
                          keyboardType: TextInputType.number,
                          validator: (value) {
                            if (value != null && value.isNotEmpty) {
                              final budget = double.tryParse(value);
                              if (budget == null || budget < 0) {
                                return 'Please enter a valid amount';
                              }
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),

                        // Hourly Wage
                        TextFormField(
                          controller: _hourlyWageController,
                          decoration: const InputDecoration(
                            labelText: 'Hourly Wage',
                            prefixIcon: Icon(Icons.timelapse),
                            border: OutlineInputBorder(),
                            helperText: 'Used to convert amounts into hours worked or spent',
                          ),
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          validator: (value) {
                            if (value != null && value.isNotEmpty) {
                              final wage = double.tryParse(value);
                              if (wage == null || wage <= 0) {
                                return 'Please enter a positive number';
                              }
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        
                        // Currency Selector
                        DropdownButtonFormField<String>(
                          value: profile.currency ?? 'USD',
                          decoration: const InputDecoration(
                            labelText: 'Currency',
                            prefixIcon: Icon(Icons.currency_exchange),
                            border: OutlineInputBorder(),
                          ),
                          items: const [
                            DropdownMenuItem(value: 'USD', child: Text('USD - US Dollar')),
                            DropdownMenuItem(value: 'EUR', child: Text('EUR - Euro')),
                            DropdownMenuItem(value: 'GBP', child: Text('GBP - British Pound')),
                            DropdownMenuItem(value: 'JPY', child: Text('JPY - Japanese Yen')),
                            DropdownMenuItem(value: 'CAD', child: Text('CAD - Canadian Dollar')),
                            DropdownMenuItem(value: 'AUD', child: Text('AUD - Australian Dollar')),
                            DropdownMenuItem(value: 'INR', child: Text('INR - Indian Rupee')),
                          ],
                          onChanged: (value) {
                            if (value != null) {
                              profileProvider.updateCurrency(value);
                            }
                          },
                        ),
                        const SizedBox(height: 32),
                        
                        // Save Button
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton.icon(
                            onPressed: profileProvider.isLoading
                                ? null
                                : () => _saveProfile(profileProvider),
                            icon: profileProvider.isLoading
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Icon(Icons.save),
                            label: Text(
                              profileProvider.isLoading ? 'Saving...' : 'Save Changes',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        
                        const SizedBox(height: 24),
                        
                        // Account Actions
                        Text(
                          'Account Actions',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),
                        
                        // Delete Account Button
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: OutlinedButton.icon(
                            onPressed: () => _showDeleteAccountDialog(context),
                            icon: const Icon(Icons.delete_forever, color: Colors.red),
                            label: const Text(
                              'Delete Account',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.red,
                              ),
                            ),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: Colors.red),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildProfileHeader(BuildContext context, UserProfile profile) {
    final theme = Theme.of(context);
    final dateFormat = DateFormat('MMM dd, yyyy');
    
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            theme.colorScheme.primary,
            theme.colorScheme.primary.withOpacity(0.7),
          ],
        ),
      ),
      child: Column(
        children: [
          // Profile Picture
          CircleAvatar(
            radius: 50,
            backgroundColor: Colors.white,
            backgroundImage: profile.photoURL != null
                ? NetworkImage(profile.photoURL!)
                : null,
            child: profile.photoURL == null
                ? Text(
                    profile.getInitials(),
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.primary,
                    ),
                  )
                : null,
          ),
          const SizedBox(height: 16),
          
          // Display Name
          Text(
            profile.getDisplayNameOrEmail(),
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 4),
          
          // Email
          if (profile.email != null)
            Text(
              profile.email!,
              style: TextStyle(
                fontSize: 14,
                color: Colors.white.withOpacity(0.9),
              ),
            ),
          const SizedBox(height: 12),
          
          // Member Since
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              'Member since ${dateFormat.format(profile.createdAt)}',
              style: const TextStyle(
                fontSize: 12,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _saveProfile(UserProfileProvider provider) async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final displayName = _displayNameController.text.trim();
    final bio = _bioController.text.trim();
    final budgetText = _monthlyBudgetController.text.trim();
    final wageText = _hourlyWageController.text.trim();
    final profile = provider.userProfile;

    // Update display name
    if (displayName.isNotEmpty) {
      await provider.updateDisplayName(displayName);
    }

    // Update bio
    if (bio.isNotEmpty) {
      await provider.updateBio(bio);
    }

    // Update monthly budget
    if (budgetText.isNotEmpty) {
      final budget = double.tryParse(budgetText);
      if (budget != null) {
        await provider.updateMonthlyBudget(budget);
      }
    }

    // Update hourly wage
    if (wageText.isNotEmpty) {
      final wage = double.tryParse(wageText);
      if (wage != null) {
        await provider.updateHourlyWage(wage);
      }
    } else if (profile?.hourlyWage != null) {
      await provider.updateHourlyWage(null);
    }

    if (!mounted) return;

    // Show success message
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Profile updated successfully!'),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _showSignOutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sign Out'),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              context.read<AuthProvider>().signOut();
              Navigator.of(context).popUntil((route) => route.isFirst);
            },
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );
  }

  void _showDeleteAccountDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Account'),
        content: const Text(
          'Are you sure you want to delete your account? This action cannot be undone and all your data will be permanently deleted.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              // Implement delete account logic
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Account deletion feature will be implemented soon'),
                ),
              );
            },
            style: TextButton.styleFrom(
              foregroundColor: Colors.red,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}





