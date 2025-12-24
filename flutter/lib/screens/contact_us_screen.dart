import 'package:flutter/material.dart';
import 'package:tranzit/utils/colors.dart';
import 'package:url_launcher/url_launcher.dart';

class ContactUsScreen extends StatelessWidget {
  const ContactUsScreen({super.key});

  // Contact details
  static const String _phone = '+966505779974';
  static const String _email = 'help.tr@gmail.com';
  static const String _whatsapp = '+966505779974';
  static const String _twitter = '@Trans.help';

  // Launch phone
  Future<void> _launchPhone() async {
    final Uri launchUri = Uri(
      scheme: 'tel',
      path: _phone,
    );
    await launchUrl(launchUri);
  }

  // Launch email
  Future<void> _launchEmail() async {
    final Uri launchUri = Uri(
      scheme: 'mailto',
      path: _email,
    );
    await launchUrl(launchUri);
  }

  // Launch WhatsApp
  Future<void> _launchWhatsApp() async {
    final String message = 'Hello, I need help with Tranzit';
    final Uri launchUri = Uri(
      scheme: 'https',
      path: 'wa.me/$_whatsapp',
      queryParameters: {
        'text': message,
      },
    );
    await launchUrl(launchUri, mode: LaunchMode.externalApplication);
  }

  // Launch Twitter
  Future<void> _launchTwitter() async {
    final Uri launchUri = Uri(
      scheme: 'https',
      path: 'twitter.com/$_twitter',
    );
    await launchUrl(launchUri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: AppColors.primary, size: 28),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Contact Us',
          style: TextStyle(
            color: AppColors.primary,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header text
              Text(
                'Get in touch with us',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),

              const SizedBox(height: 8),

              Text(
                'We\'re here to help. Reach out to us through any of these channels.',
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.inputText,
                ),
              ),

              const SizedBox(height: 32),

              // Contact container
              Container(
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withOpacity(0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    // Phone
                    _buildContactOption(
                      icon: Icons.phone,
                      label: 'Phone',
                      value: _phone,
                      onTap: _launchPhone,
                    ),

                    const SizedBox(height: 20),
                    const Divider(color: Colors.white30),
                    const SizedBox(height: 20),

                    // Email
                    _buildContactOption(
                      icon: Icons.email,
                      label: 'Email',
                      value: _email,
                      onTap: _launchEmail,
                    ),

                    const SizedBox(height: 20),
                    const Divider(color: Colors.white30),
                    const SizedBox(height: 20),

                    // WhatsApp
                    _buildContactOption(
                      icon: Icons.chat,
                      label: 'WhatsApp',
                      value: _whatsapp,
                      onTap: _launchWhatsApp,
                    ),

                    const SizedBox(height: 20),
                    const Divider(color: Colors.white30),
                    const SizedBox(height: 20),

                    // Twitter
                    _buildContactOption(
                      icon: Icons.share,
                      label: 'Twitter',
                      value: _twitter,
                      onTap: _launchTwitter,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 32),

              // Info box
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.08),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      color: AppColors.primary,
                      size: 24,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Response time: Usually within 24 hours',
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.inputText,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  // Helper widget for contact option
  Widget _buildContactOption({
    required IconData icon,
    required String label,
    required String value,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Row(
        children: [
          Icon(icon, color: Colors.white, size: 24),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Colors.white70,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            Icons.arrow_forward_ios,
            color: Colors.white,
            size: 16,
          ),
        ],
      ),
    );
  }
}