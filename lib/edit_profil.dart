import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:myapp/user_profile.dart';
import 'package:myapp/user_profile_provider.dart';

class EditProfilPage extends StatefulWidget {
  const EditProfilPage({super.key});

  @override
  EditProfilPageState createState() => EditProfilPageState();
}

class EditProfilPageState extends State<EditProfilPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _ageController;
  late TextEditingController _heightController;
  late TextEditingController _weightController;

  @override
  void initState() {
    super.initState();
    final userProfile = context.read<UserProfileProvider>().userProfile;
    _nameController = TextEditingController(text: userProfile.name);
    _emailController = TextEditingController(text: userProfile.email);
    _ageController = TextEditingController(text: userProfile.age);
    _heightController = TextEditingController(text: userProfile.height);
    _weightController = TextEditingController(text: userProfile.weight);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _ageController.dispose();
    _heightController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF2196F3),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Edit Profil',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Masukkan data diri anda!',
                style: TextStyle(color: Colors.white, fontSize: 16),
              ),
              const SizedBox(height: 20),
              _buildTextField(label: 'NAME', controller: _nameController),
              const SizedBox(height: 20),
              _buildTextField(label: 'EMAIL', controller: _emailController),
              const SizedBox(height: 20),
              _buildTextField(label: 'UMUR', controller: _ageController),
              const SizedBox(height: 20),
              _buildTextField(
                  label: 'TINGGI (cm)', controller: _heightController),
              const SizedBox(height: 20),
              _buildTextField(
                  label: 'BERAT (kg)', controller: _weightController),
              const SizedBox(height: 40),
              Center(
                child: ElevatedButton(
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      final newProfile = UserProfile(
                        name: _nameController.text,
                        email: _emailController.text,
                        age: _ageController.text,
                        height: _heightController.text,
                        weight: _weightController.text,
                      );
                      context
                          .read<UserProfileProvider>()
                          .updateProfile(newProfile);
                      Navigator.of(context).pop();
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: const Color(0xFF2196F3),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 50, vertical: 15),
                  ),
                  child: const Text('Simpan', style: TextStyle(fontSize: 18)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style:
              const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.lightBlue[100],
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: BorderSide.none,
            ),
          ),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Harap isi bidang ini';
            }
            return null;
          },
        ),
      ],
    );
  }
}
