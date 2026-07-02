import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/app_colors.dart';
import '../../models/app_user.dart';
import '../../services/app_settings_service.dart';
import '../../services/firebase_auth_service.dart';
import '../../services/firestore_user_service.dart';

class EditProfileScreen extends StatefulWidget {
  final AppUser user;

  const EditProfileScreen({
    super.key,
    required this.user,
  });

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;
  late final TextEditingController _ageController;
  late final TextEditingController _diagnosisController;
  late final TextEditingController _stageController;
  late final TextEditingController _bloodController;
  late final TextEditingController _addressController;
  late final TextEditingController _medicineController;
  late final TextEditingController _emergencyNotesController;
  late final TextEditingController _passwordController;

  String _gender = 'Male';
  String _imagePath = '';
  bool _obscurePassword = true;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.user.name);
    _emailController = TextEditingController(text: widget.user.email);
    _phoneController = TextEditingController(text: widget.user.phone);
    _ageController = TextEditingController(text: widget.user.age == 0 ? '' : '${widget.user.age}');
    _diagnosisController = TextEditingController(text: widget.user.diagnosis);
    _stageController = TextEditingController(text: widget.user.diseaseStage);
    _bloodController = TextEditingController(text: widget.user.bloodType);
    _addressController = TextEditingController(text: widget.user.address);
    _medicineController = TextEditingController(text: widget.user.medicationSummary);
    _emergencyNotesController = TextEditingController(text: widget.user.emergencyNotes);
    _passwordController = TextEditingController();
    _gender = widget.user.gender.isEmpty ? 'Male' : widget.user.gender;
    _imagePath = widget.user.imagePath;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _ageController.dispose();
    _diagnosisController.dispose();
    _stageController.dispose();
    _bloodController.dispose();
    _addressController.dispose();
    _medicineController.dispose();
    _emergencyNotesController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 75,
      maxWidth: 900,
    );
    if (picked == null) return;
    setState(() => _imagePath = picked.path);
  }

  bool _isValidEmail(String email) {
    return RegExp(r'^[\w\.-]+@[\w\.-]+\.\w+$').hasMatch(email);
  }

  bool _isValidPassword(String password) {
    return RegExp(r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\d).{8,}$').hasMatch(password);
  }

  Future<void> _saveChanges() async {
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final phone = _phoneController.text.trim();
    final password = _passwordController.text.trim();

    if (name.isEmpty) return _showMessage('Please enter your name.');
    if (email.isEmpty || !_isValidEmail(email)) return _showMessage('Please enter a valid email.');
    if (phone.isEmpty) return _showMessage('Please enter your phone number.');
    if (password.isNotEmpty && !_isValidPassword(password)) {
      return _showMessage('Password must contain uppercase, lowercase, number, and 8+ characters.');
    }

    setState(() => _isLoading = true);

    try {
      if (email != widget.user.email) {
        await FirebaseAuthService.instance.updateEmail(email);
      }
      if (password.isNotEmpty) {
        await FirebaseAuthService.instance.updatePassword(password);
      }

      final updatedUser = widget.user.copyWith(
        name: name,
        email: email,
        phone: phone,
        age: int.tryParse(_ageController.text.trim()) ?? widget.user.age,
        gender: _gender,
        imagePath: _imagePath,
        diagnosis: _diagnosisController.text.trim(),
        diseaseStage: _stageController.text.trim(),
        bloodType: _bloodController.text.trim(),
        address: _addressController.text.trim(),
        medicationSummary: _medicineController.text.trim(),
        emergencyNotes: _emergencyNotesController.text.trim(),
      );

      await FirestoreUserService.instance.updateUserProfile(updatedUser);

      if (!mounted) return;
      Navigator.pop(context, updatedUser);
    } catch (e) {
      _showMessage(e.toString().replaceAll('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: AppColors.pageBackground(context),
      appBar: AppBar(
        title: const Text('Edit Profile'),
        backgroundColor: AppColors.pageBackground(context),
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          Center(
            child: Stack(
              children: [
                CircleAvatar(
                  radius: 54,
                  backgroundColor: AppColors.lightBlue.withOpacity(0.45),
                  backgroundImage: _imagePath.isEmpty
                      ? null
                      : (_imagePath.startsWith('assets/')
                          ? AssetImage(_imagePath) as ImageProvider
                          : FileImage(File(_imagePath))),
                  child: _imagePath.isEmpty
                      ? const Icon(Icons.person, size: 58, color: Colors.white)
                      : null,
                ),
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: InkWell(
                    onTap: _pickImage,
                    child: const CircleAvatar(
                      radius: 18,
                      backgroundColor: AppColors.primaryBlue,
                      child: Icon(Icons.camera_alt, size: 18, color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          _SectionTitle('Basic information'),
          _Field(controller: _nameController, label: 'Name', icon: Icons.person_outline),
          _Field(controller: _emailController, label: 'Email', icon: Icons.email_outlined),
          _Field(controller: _phoneController, label: 'Phone', icon: Icons.phone_outlined),
          _Field(controller: _ageController, label: 'Age', icon: Icons.cake_outlined, keyboardType: TextInputType.number),
          const SizedBox(height: 10),
          DropdownButtonFormField<String>(
            value: _gender,
            decoration: _decoration('Gender', Icons.wc_outlined),
            items: const [
              DropdownMenuItem(value: 'Male', child: Text('Male')),
              DropdownMenuItem(value: 'Female', child: Text('Female')),
            ],
            onChanged: (value) => setState(() => _gender = value ?? 'Male'),
          ),
          const SizedBox(height: 18),
          _SectionTitle('Medical information'),
          _Field(controller: _diagnosisController, label: 'Diagnosis', icon: Icons.medical_information_outlined),
          _Field(controller: _stageController, label: 'Disease stage', icon: Icons.timeline_outlined),
          _Field(controller: _bloodController, label: 'Blood type', icon: Icons.bloodtype_outlined),
          _Field(controller: _addressController, label: 'Address', icon: Icons.home_outlined),
          _Field(controller: _medicineController, label: 'Medication summary', icon: Icons.medication_outlined, maxLines: 2),
          _Field(controller: _emergencyNotesController, label: 'Emergency notes', icon: Icons.warning_amber_outlined, maxLines: 3),
          const SizedBox(height: 18),
          _SectionTitle('Emergency contacts'),
          _EmergencyContactsEditor(),
          const SizedBox(height: 18),
          _SectionTitle('Security'),
          TextField(
            controller: _passwordController,
            obscureText: _obscurePassword,
            decoration: _decoration('New password (optional)', Icons.lock_outline).copyWith(
              suffixIcon: IconButton(
                onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                icon: Icon(_obscurePassword ? Icons.visibility : Icons.visibility_off),
              ),
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 52,
            child: ElevatedButton(
              onPressed: _isLoading ? null : _saveChanges,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryBlue,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              child: _isLoading
                  ? const SizedBox(height: 22, width: 22, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Text('Save Changes', style: TextStyle(fontWeight: FontWeight.w800)),
            ),
          ),
          if (isDark) const SizedBox(height: 1),
        ],
      ),
    );
  }

  InputDecoration _decoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
    );
  }
}

class _Field extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final IconData icon;
  final int maxLines;
  final TextInputType? keyboardType;

  const _Field({
    required this.controller,
    required this.label,
    required this.icon,
    this.maxLines = 1,
    this.keyboardType,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle(this.title);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
    );
  }
}

class _EmergencyContactsEditor extends StatefulWidget {
  @override
  State<_EmergencyContactsEditor> createState() => _EmergencyContactsEditorState();
}

class _EmergencyContactsEditorState extends State<_EmergencyContactsEditor> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    await AppSettingsService.instance.addEmergencyContact(
      EmergencyContact(name: _nameController.text, phone: _phoneController.text),
    );
    _nameController.clear();
    _phoneController.clear();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<List<EmergencyContact>>(
      valueListenable: AppSettingsService.instance.emergencyContacts,
      builder: (context, contacts, _) {
        return Column(
          children: [
            for (int i = 0; i < contacts.length; i++)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.sos, color: Colors.red),
                title: Text(contacts[i].name),
                subtitle: Text(contacts[i].phone),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () async {
                    await AppSettingsService.instance.removeEmergencyContact(i);
                    setState(() {});
                  },
                ),
              ),
            Row(
              children: [
                Expanded(child: TextField(controller: _nameController, decoration: const InputDecoration(labelText: 'Name'))),
                const SizedBox(width: 8),
                Expanded(child: TextField(controller: _phoneController, decoration: const InputDecoration(labelText: 'Phone'), keyboardType: TextInputType.phone)),
              ],
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _add,
                icon: const Icon(Icons.add),
                label: const Text('Add emergency number'),
              ),
            ),
          ],
        );
      },
    );
  }
}
