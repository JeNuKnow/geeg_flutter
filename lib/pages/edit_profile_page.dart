import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:supabase_flutter/supabase_flutter.dart' as supabase;

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final TextEditingController _descriptionController = TextEditingController();
  final supabase.SupabaseClient supabaseClient = supabase.Supabase.instance.client;
  firebase_auth.User? user = firebase_auth.FirebaseAuth.instance.currentUser;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadUserProfile();
  }

  Future<void> _loadUserProfile() async {
    if (user == null || user!.displayName == null) {
      debugPrint("User or displayName is null.");
      return;
    }

    final firebaseDisplayName = user!.displayName!;
    debugPrint("Fetching profile for: $firebaseDisplayName");

    try {
      final response = await supabaseClient
          .from('profiles')
          .select('description')
          .eq('displayName2', firebaseDisplayName)
          .maybeSingle();

      if (response != null && response['description'] != null) {
        setState(() {
          _descriptionController.text = response['description'];
        });
      } else {
        debugPrint("No profile found or description is null.");
      }
    } catch (error) {
      debugPrint("Error fetching profile: $error");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Error loading profile.')),
        );
      }
    }
  }

  Future<void> _updateDescription() async {
    if (user == null || user!.displayName == null) {
      debugPrint("User or displayName is null. Cannot update.");
      return;
    }

    final firebaseDisplayName = user!.displayName!;
    final newDescription = _descriptionController.text.trim();

    if (newDescription.isEmpty) {
      debugPrint("Description is empty. No update performed.");
      return;
    }

    setState(() => _isLoading = true);

    try {
      final response = await supabaseClient
          .from('profiles')
          .update({'description': newDescription})
          .eq('displayName2', firebaseDisplayName)
          .select();

      if (response.isEmpty) {
        throw Exception("No matching profile found for displayName2: $firebaseDisplayName");
      }

      debugPrint("Update successful: ${response.first}");

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Description updated successfully!')),
        );
        Navigator.pop(context);
      }
    } catch (error) {
      debugPrint("Error updating profile: $error");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to update: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Edit Profile")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _descriptionController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: "Enter your description",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            _isLoading
                ? const CircularProgressIndicator()
                : ElevatedButton(
                    onPressed: _updateDescription,
                    child: const Text("Save Description"),
                  ),
          ],
        ),
      ),
    );
  }
}
