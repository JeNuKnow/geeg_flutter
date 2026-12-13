import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:geeg_flutter/theme/theme.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'dart:convert';
import 'package:geeg_flutter/pages/history_page.dart';
import 'package:geeg_flutter/pages/login_register_page.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:geeg_flutter/listings_database.dart';
import 'package:provider/provider.dart';
import 'package:geeg_flutter/theme/theme_provider.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  ProfilePageState createState() => ProfilePageState();
}

class ProfilePageState extends State<ProfilePage> {
  firebase_auth.User? currentUser = firebase_auth.FirebaseAuth.instance.currentUser;
  File? _localProfileImage;
  String? _profileImageUrl;
  String? _story;
  final AccountsDatabase accountsDatabase = AccountsDatabase();
  bool _isPickingImage = false;

  @override
  void initState() {
    super.initState();
    _loadProfileData();
  }

  Future<void> _loadProfileData() async {
    if (currentUser?.displayName != null) {
      final response = await Supabase.instance.client
          .from('accounts')
          .select('description, story')
          .eq('displayName2', currentUser!.displayName!)
          .maybeSingle();
      
      if (response != null && mounted) {
        setState(() {
          _profileImageUrl = response['description'];
          _story = response['story'];
        });
      }
    }
  }

  Future<void> _pickImage() async {
    if (_isPickingImage) return;
    _isPickingImage = true;

    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null && mounted) {
      File file = File(pickedFile.path);
      setState(() {
        _localProfileImage = file;
      });

      String base64Image = await _convertImageToBase64(file);
      await updateUserDescription(currentUser?.displayName ?? '', base64Image);
      if (mounted) {
        setState(() {
          _profileImageUrl = base64Image;
        });
      }
    }

    _isPickingImage = false;
  }

  Future<String> _convertImageToBase64(File file) async {
    final bytes = await file.readAsBytes();
    return base64Encode(bytes);
  }

  Future<void> updateUserDescription(String displayName, String imageUrl) async {
    if (displayName.isNotEmpty) {
      try {
        await Supabase.instance.client
            .from('accounts')
            .update({'description': imageUrl})
            .eq('displayName2', displayName);
        debugPrint("✅ Successfully updated description with image URL.");
      } catch (e) {
        print("❌ Error updating description: $e");
      }
    } else {
      print("❌ Display name is empty, cannot update description.");
    }
  }

  Future<void> _updateStory() async {
    final TextEditingController storyController = TextEditingController();
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Update Story', style: TextStyle(fontFamily: 'Helvetica Neue')),
        content: SingleChildScrollView(
          child: _styledTextField('Enter your story', storyController, FocusNode(), maxLines: 3),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel', style: TextStyle(fontFamily: 'Helvetica Neue')),
          ),
          ElevatedButton(
            onPressed: () async {
              await accountsDatabase.updateUserStory(currentUser?.displayName ?? '', storyController.text.trim());
              if (context.mounted) {
                setState(() {
                  _story = storyController.text.trim();
                });
                Navigator.pop(context);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: accentColor,
            ),
            child: Text('Save', style: TextStyle(fontFamily: 'Helvetica Neue', color: Theme.of(context).colorScheme.onPrimary)),
          ),
        ],
      ),
    );
  }

  Widget _styledTextField(String title, TextEditingController controller, FocusNode focusNode, {int maxLines = 1}) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 10),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        border: Border.all(
          color: focusNode.hasFocus ? Theme.of(context).colorScheme.secondary : Theme.of(context).colorScheme.tertiary,
          width: 2,
        ),
        borderRadius: BorderRadius.circular(10),
      ),
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: title,
          labelStyle: TextStyle(
            fontFamily: 'Helvetica Neue',
            color: focusNode.hasFocus ? Theme.of(context).colorScheme.secondary : Theme.of(context).colorScheme.tertiary,
          ),
          border: InputBorder.none,
        ),
        style: TextStyle(
          fontFamily: 'Helvetica Neue',
          color: focusNode.hasFocus ? Theme.of(context).colorScheme.secondary : Theme.of(context).colorScheme.tertiary,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(10),
        child: Column(
          children: [
            Material(
              elevation: 1,
              borderRadius: BorderRadius.circular(25),
              child: Container(
                padding: const EdgeInsets.all(20),
                height: 125,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary,
                  borderRadius: BorderRadius.circular(25),
                ),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: _pickImage,
                      child: CircleAvatar(
                        radius: 40,
                        backgroundImage: _profileImageUrl != null
                            ? MemoryImage(base64Decode(_profileImageUrl!))
                            : _localProfileImage != null
                                ? FileImage(_localProfileImage!) as ImageProvider
                                : null,
                        child: (_profileImageUrl == null && _localProfileImage == null)
                            ? const Icon(Icons.person, size: 40)
                            : null,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(left: 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            currentUser?.displayName ?? 'Guest',
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Helvetica Neue',
                            ),
                          ),
                          Text(
                            currentUser?.email ?? 'No email',
                            style: const TextStyle(
                              fontFamily: 'Helvetica Neue',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            if (_story != null)
              Material(
              elevation: 1,
              borderRadius: BorderRadius.circular(25),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary,
                  borderRadius: BorderRadius.circular(25),
                ),
                child: Text(
                  'Story: $_story', 
                  style: const TextStyle(fontFamily: 'Helvetica Neue'),
                ),
              ),
            ),
            const SizedBox(height: 20),
            _buildOptionsContainer(context),
            const SizedBox(height: 20),
            _buildAccountActionsContainer(context),
          ],
        ),
      ),
    );
  }

  Widget _buildOptionsContainer(BuildContext context) {
    return Material(
      elevation: 1,
      borderRadius: BorderRadius.circular(25),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 25, horizontal: 15),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.primary,
          borderRadius: BorderRadius.circular(25),
        ),
        child: Column(
          children: [
            ListTile(
              leading: const Icon(Icons.history),
              title: const Text('History', style: TextStyle(fontSize: 18, fontFamily: 'Helvetica Neue')),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const HistoryPage()),
                );
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.description),
              title: const Text('Update Story', style: TextStyle(fontSize: 18, fontFamily: 'Helvetica Neue')),
              onTap: _updateStory,
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.brightness_6),
              title: const Text('Theme', style: TextStyle(fontSize: 18, fontFamily: 'Helvetica Neue')),
              trailing: DropdownButton<ThemeMode>(
                value: Provider.of<ThemeProvider>(context).themeMode,
                items: const [
                  DropdownMenuItem(
                    value: ThemeMode.system,
                    child: Text('System', style: TextStyle(fontSize: 18, fontFamily: 'Helvetica Neue')),
                  ),
                  DropdownMenuItem(
                    value: ThemeMode.light,
                    child: Text('Light', style: TextStyle(fontSize: 18, fontFamily: 'Helvetica Neue')),
                  ),
                  DropdownMenuItem(
                    value: ThemeMode.dark,
                    child: Text('Dark', style: TextStyle(fontSize: 18, fontFamily: 'Helvetica Neue')),
                  ),
                ],
                onChanged: (ThemeMode? newThemeMode) {
                  if (newThemeMode != null) {
                    Provider.of<ThemeProvider>(context, listen: false).setThemeData(newThemeMode);
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAccountActionsContainer(BuildContext context) {
    return Material(
      elevation: 1,
      borderRadius: BorderRadius.circular(25),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 25, horizontal: 15),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.primary,
          borderRadius: BorderRadius.circular(25),
        ),
        child: Column(
          children: [
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('Logout', style: TextStyle(fontSize: 18, fontFamily: 'Helvetica Neue')),
              onTap: () async {
                await firebase_auth.FirebaseAuth.instance.signOut();
                if (context.mounted) {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (context) => const LoginPage()),
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}