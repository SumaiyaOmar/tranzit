import 'package:flutter/material.dart';
import 'package:tranzit/utils/colors.dart';
import 'package:tranzit/services/auth_service.dart';
import 'package:tranzit/services/appointment_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _symptomsController = TextEditingController();
  bool _isLoading = false;
  bool _isLoadingLocations = true;
  String? _userName;

  // Locations
  List<Map<String, dynamic>> _locations = [];
  Map<String, dynamic>? _selectedLocation;

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    _loadUserName();
    _loadLocations();
  }

  @override
  void dispose() {
    _symptomsController.dispose();
    super.dispose();
  }

  // Load user name from profile
  Future<void> _loadUserName() async {
    try {
      final response = await AppointmentService.getUserProfile();
      if (response['success'] == true) {
        setState(() {
          _userName = response['data']['name'];
        });
      }
    } catch (e) {
      print('Error loading user name: $e');
    }
  }

  // Load locations from backend
  Future<void> _loadLocations() async {
    try {
      final response = await AppointmentService.getLocations();

      if (response['success'] == true && response['data'] != null) {
        setState(() {
          _locations = List<Map<String, dynamic>>.from(response['data']);
          _isLoadingLocations = false;
          // Auto-select first location
          if (_locations.isNotEmpty) {
            _selectedLocation = _locations[0];
          }
        });
      } else {
        setState(() {
          _isLoadingLocations = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(response['message'] ?? 'Failed to load locations'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      print('Error loading locations: $e');
      setState(() {
        _isLoadingLocations = false;
      });
    }
  }

  // Handle submit symptoms
  Future<void> _handleSubmitSymptoms() async {
    // Validation
    if (_selectedLocation == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a location'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    String symptoms = _symptomsController.text.trim();
    if (symptoms.isEmpty || symptoms.length < 5) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please describe your condition (at least 5 characters)',
          ),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    // Get coordinates from selected location
    double userLatitude = double.parse(
      _selectedLocation!['latitude'].toString(),
    );
    double userLongitude = double.parse(
      _selectedLocation!['longitude'].toString(),
    );

    // Call API
    final response = await AppointmentService.submitSymptoms(
      symptoms: symptoms,
      userLatitude: userLatitude,
      userLongitude: userLongitude,
    );

    setState(() {
      _isLoading = false;
    });

    if (response['success'] == true) {
      // Navigate to hospital results screen
      Navigator.of(context).pushNamed(
        '/hospital-results',
        arguments: {
          'top_3_hospitals': response['top_3_hospitals'],
          'symptoms': symptoms,
        },
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(response['message'] ?? 'Failed to submit symptoms'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // Show logout confirmation modal
  void _showLogoutConfirmModal() {
    showDialog(
      context: context,
      barrierColor: Colors.black54,
      builder: (context) {
        return Dialog(
          backgroundColor: const Color(0xFF4A4A4A),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Close button
                Align(
                  alignment: Alignment.topRight,
                  child: GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(
                      Icons.close,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // Warning icon
                Icon(Icons.warning_outlined, color: Colors.red, size: 60),

                const SizedBox(height: 24),

                // Title
                const Text(
                  'Are you sure you\nwant to Logout ?',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                    height: 1.4,
                  ),
                ),

                const SizedBox(height: 32),

                // Buttons
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => Navigator.pop(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        child: const Text(
                          'No',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () async {
                          Navigator.pop(context);
                          await AuthService.logout();
                          if (mounted) {
                            Navigator.of(
                              context,
                            ).pushNamedAndRemoveUntil(
                              '/login',
                              (route) => false,
                            );
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        child: const Text(
                          'Yes',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.menu, color: AppColors.primary, size: 28),
          onPressed: () {
            _scaffoldKey.currentState?.openDrawer();
          },
        ),
        centerTitle: true,
        title: Image.asset('assets/images/logo.png', height: 40),
      ),
      drawer: _buildDrawer(),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            children: [
              const SizedBox(height: 20),

              // Welcome title
              Text(
                'Welcome',
                style: TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),

              const SizedBox(height: 8),

              // User greeting
              Text(
                'Hello, ${_userName ?? 'User'}',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                  color: Colors.black54,
                ),
              ),

              const SizedBox(height: 40),

              // Medical icon
              Container(
                width: 150,
                height: 150,
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Icon(
                  Icons.medical_services,
                  size: 80,
                  color: AppColors.primary,
                ),
              ),

              const SizedBox(height: 40),

              // Health condition question
              Text(
                "What's your health condition?",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),

              const SizedBox(height: 24),

              // Location dropdown
              _isLoadingLocations
                  ? const CircularProgressIndicator()
                  : Container(
                      decoration: BoxDecoration(
                        color: AppColors.inputField,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.primary, width: 2),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<Map<String, dynamic>>(
                          value: _selectedLocation,
                          isExpanded: true,
                          icon: Padding(
                            padding: const EdgeInsets.only(right: 16),
                            child: Icon(
                              Icons.location_on,
                              color: AppColors.primary,
                              size: 20,
                            ),
                          ),
                          iconSize: 24,
                          elevation: 16,
                          style: TextStyle(
                            color: AppColors.inputText,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                          onChanged: (Map<String, dynamic>? value) {
                            setState(() {
                              _selectedLocation = value;
                            });
                          },
                          items: _locations
                              .map<DropdownMenuItem<Map<String, dynamic>>>((
                                Map<String, dynamic> location,
                              ) {
                                return DropdownMenuItem<Map<String, dynamic>>(
                                  value: location,
                                  child: Padding(
                                    padding: const EdgeInsets.only(left: 16),
                                    child: Text(
                                      location['name'] ?? 'Unknown Location',
                                    ),
                                  ),
                                );
                              })
                              .toList(),
                        ),
                      ),
                    ),

              const SizedBox(height: 20),

              // Symptoms input
              TextFormField(
                controller: _symptomsController,
                maxLines: 6,
                decoration: InputDecoration(
                  hintText: 'Describe your condition here ...',
                  hintStyle: TextStyle(
                    color: AppColors.inputText.withOpacity(0.6),
                  ),
                  filled: true,
                  fillColor: AppColors.inputField,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: AppColors.primary, width: 2),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: AppColors.primary, width: 2),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: AppColors.primary, width: 2),
                  ),
                  contentPadding: const EdgeInsets.all(16),
                ),
                style: const TextStyle(fontSize: 14),
              ),

              const SizedBox(height: 32),

              // Submit button
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _handleSubmitSymptoms,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    elevation: 4,
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          height: 24,
                          width: 24,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Text(
                          'Submit',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                ),
              ),

              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  // Build drawer
  Widget _buildDrawer() {
    return Drawer(
      backgroundColor: AppColors.primary,
      child: SafeArea(
        child: Column(
          children: [
            // User section
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: Colors.white,
                    child: Icon(
                      Icons.person,
                      size: 40,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    _userName ?? 'User',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    'User',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.white.withOpacity(0.8),
                    ),
                  ),
                ],
              ),
            ),

            const Divider(color: Colors.white30),

            // Menu items
            _buildDrawerItem(
              icon: Icons.home,
              label: 'Home',
              onTap: () => Navigator.of(context).pop(),
            ),
            _buildDrawerItem(
              icon: Icons.settings,
              label: 'Setting',
              onTap: () {
                Navigator.of(context).pop();
                Navigator.of(context).pushNamed('/settings');
              },
            ),
            _buildDrawerItem(
              icon: Icons.person,
              label: 'Account',
              onTap: () {
                Navigator.of(context).pop();
                Navigator.of(context).pushNamed('/user-profile');
              },
            ),
            _buildDrawerItem(
              icon: Icons.calendar_today,
              label: 'Appointment',
              onTap: () {
                Navigator.of(context).pop();
                Navigator.of(context).pushNamed('/appointment-history');
              },
            ),
            _buildDrawerItem(
              icon: Icons.phone,
              label: 'Contact us',
              onTap: () {
                Navigator.of(context).pop();
                Navigator.of(context).pushNamed('/contact-us');
              },
            ),

            const Spacer(),

            _buildDrawerItem(
              icon: Icons.exit_to_app,
              label: 'Exit',
              onTap: _showLogoutConfirmModal,
            ),

            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  // Build drawer menu item
  Widget _buildDrawerItem({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: Colors.white, size: 24),
      title: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
      ),
      trailing: Icon(Icons.arrow_forward_ios, color: Colors.white, size: 16),
      onTap: onTap,
    );
  }
}