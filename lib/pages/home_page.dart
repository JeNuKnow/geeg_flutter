import 'package:flutter/material.dart';
import 'package:geeg_flutter/theme/theme.dart';
import 'package:geeg_flutter/listings.dart';
import 'package:geeg_flutter/listings_database.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/services.dart';
import 'dart:convert';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import '../pages/profile_page.dart';
import '../pages/requests.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
  
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;
  final listingsDatabase = ListingsDatabase();

  void _navigateBottomBar(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  Widget _styledTextField(String title, TextEditingController controller, {TextInputType? keyboardType}) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 5),
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        border: Border.all(
          color: Theme.of(context).colorScheme.tertiary,
          width: 2,
        ),
        borderRadius: BorderRadius.circular(10),
      ),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: title,
          labelStyle: TextStyle(
            fontFamily: 'Helvetica Neue',
            color: Theme.of(context).colorScheme.tertiary,
          ),
          border: InputBorder.none,
        ),
        style: TextStyle(
          fontFamily: 'Helvetica Neue',
          color: Theme.of(context).colorScheme.tertiary,
        ),
      ),
    );
  }

  void _showCreateListingDialog() {
    TextEditingController titleController = TextEditingController();
    TextEditingController phoneController = TextEditingController();
    TextEditingController amountController = TextEditingController();
    TextEditingController locationController = TextEditingController();
    String selectedGenre = 'Gardening';
    File? selectedImage;

    User? user = FirebaseAuth.instance.currentUser;
    String authorName = user?.displayName ?? 'Anonymous';

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('Create listing', style: TextStyle(fontFamily: 'Helvetica Neue')),
              content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _styledTextField('Enter listing details...', titleController),
                  _styledTextField('Enter phone number...', phoneController, keyboardType: TextInputType.phone),
                  _styledTextField('Enter offered amount...', amountController, keyboardType: TextInputType.number),
                  _styledTextField('Enter location...', locationController),
                  DropdownButton<String>(
                    value: selectedGenre,
                    onChanged: (String? newValue) {
                      if (newValue != null) {
                        setState(() => selectedGenre = newValue);
                      }
                    },
                    items: ['Gardening', 'Pet Care', 'House Work', 'Other']
                        .map((String value) => DropdownMenuItem(
                              value: value,
                              child: Text(value, 
                                style: TextStyle(
                                  fontFamily: 'Helvetica Neue',
                                  color: Theme.of(context).colorScheme.tertiary,
                                )
                              ),
                            ))
                        .toList(),
                  ),
                  const SizedBox(height: 10),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).colorScheme.primary,
                      foregroundColor: Theme.of(context).colorScheme.tertiary,
                    ),
                    onPressed: () async {
                      final picker = ImagePicker();
                      final pickedFile = await picker.pickImage(source: ImageSource.gallery);
                      if (pickedFile != null) {
                        setState(() {
                          selectedImage = File(pickedFile.path);
                        });
                      }
                    },
                    child: const Text('Select Image', style: TextStyle(fontFamily: 'Helvetica Neue')),
                  ),
                  if (selectedImage != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Image.file(
                        selectedImage!,
                        width: 100,
                        height: 100,
                        fit: BoxFit.cover,
                      ),
                    ),
                ],
              ),
            ),
              actions: [
              TextButton(
                style: TextButton.styleFrom(
                  foregroundColor: Theme.of(context).colorScheme.tertiary,
                ),
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Cancel', style: TextStyle(fontFamily: 'Helvetica Neue')),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: accentColor,
                  foregroundColor: Theme.of(context).colorScheme.tertiary,
                ),
                onPressed: () async {
                  if (titleController.text.trim().isEmpty ||
                      phoneController.text.trim().isEmpty ||
                      amountController.text.trim().isEmpty ||
                      locationController.text.trim().isEmpty ||
                      selectedImage == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Please fill in all fields and select an image',
                          style: TextStyle(fontFamily: 'Helvetica Neue'),
                        ),
                      ),
                    );
                    return;
                  }

                  String base64Image = base64Encode(await selectedImage!.readAsBytes());

                  Listings newListing = Listings(
                    author: authorName,
                    genre: selectedGenre,
                    amount: amountController.text.trim(),
                    name: titleController.text.trim(),
                    phone: phoneController.text.trim(),
                    status: '0',
                    jobber: '0',
                    senderName: '',
                    image: base64Image,
                    location: locationController.text.trim(),
                  );

                  await listingsDatabase.createListings(newListing);
                  if (context.mounted) {
                    setState(() {});
                    Navigator.of(context).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Listing created successfully!',
                          style: TextStyle(fontFamily: 'Helvetica Neue'),
                        ),
                      ),
                    );
                  }
                },
                child: const Text('Create', style: TextStyle(fontFamily: 'Helvetica Neue')),
              ),
            ],
            );
          },
        );
      },
    );
  }

  void _showListingDetails(Listings listing) {
    User? user = FirebaseAuth.instance.currentUser;
    bool isOwner = user?.displayName == listing.author;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(listing.name, textAlign: TextAlign.center, style: const TextStyle(fontFamily: 'Helvetica Neue')),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Created by: ${listing.author}', style: const TextStyle(fontFamily: 'Helvetica Neue')),
              Text('Phone: ${listing.phone}', style: const TextStyle(fontFamily: 'Helvetica Neue')),
              Text('Category: ${listing.genre}', style: const TextStyle(fontFamily: 'Helvetica Neue')),
              Text('Price: \$${listing.amount}', style: const TextStyle(fontFamily: 'Helvetica Neue')),
              const SizedBox(height: 20),
              if (!isOwner) ...[
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: accentColor,
                    foregroundColor: Theme.of(context).colorScheme.tertiary,
                  ),
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: listing.phone));
                    Navigator.pop(context);
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Phone number copied to clipboard', style: TextStyle(fontFamily: 'Helvetica Neue'))),
                      );
                    }
                  },
                  child: const Text('Call (Copy Number)', style: TextStyle(fontFamily: 'Helvetica Neue')),
                ),
              ],
              const SizedBox(height: 10),
              if (isOwner) ...[
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: accentColor,
                    foregroundColor: Theme.of(context).colorScheme.tertiary,
                  ),
                  onPressed: () async {
                    _showEditListingDialog(listing);
                  },
                  child: const Text('Edit', style: TextStyle(fontFamily: 'Helvetica Neue')),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: accentColor,
                    foregroundColor: Theme.of(context).colorScheme.tertiary,
                  ),
                  onPressed: () async {
                    _showDeleteConfirmationDialog(listing);
                  },
                  child: const Text('Delete', style: TextStyle(fontFamily: 'Helvetica Neue')),
                ),
              ] else ...[
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: accentColor,
                    foregroundColor: Theme.of(context).colorScheme.tertiary,
                  ),
                  onPressed: () {
                    if (user != null) {
                      _showPhoneNumberDialog(listing);
                    }
                  },
                  child: const Text('Request Gig', style: TextStyle(fontFamily: 'Helvetica Neue')),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  void _showDeleteConfirmationDialog(Listings listing) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete Listing', style: TextStyle(fontFamily: 'Helvetica Neue')),
          content: const Text('Are you sure you want to delete this listing?', style: TextStyle(fontFamily: 'Helvetica Neue')),
          actions: [
            TextButton(
              style: TextButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.tertiary,
              ),
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel', style: TextStyle(fontFamily: 'Helvetica Neue')),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: accentColor,
                foregroundColor: Theme.of(context).colorScheme.tertiary,
              ),
              onPressed: () async {
                if (listing.id != null) {
                  await listingsDatabase.deleteListings(listing.id!);
                  if (context.mounted) {
                    setState(() {});
                    Navigator.of(context).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Listing deleted successfully', style: TextStyle(fontFamily: 'Helvetica Neue'))),
                    );
                  }
                } else {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Error: Listing ID not available', style: TextStyle(fontFamily: 'Helvetica Neue'))),
                    );
                  }
                }
              },
              child: const Text('Delete', style: TextStyle(fontFamily: 'Helvetica Neue')),
            ),
          ],
        );
      },
    );
  }

  void _showEditListingDialog(Listings listing) {
    TextEditingController titleController = TextEditingController(text: listing.name);
    TextEditingController phoneController = TextEditingController(text: listing.phone);
    TextEditingController amountController = TextEditingController(text: listing.amount);

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Edit Listing', style: TextStyle(fontFamily: 'Helvetica Neue')),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _styledTextField('Enter listing details...', titleController),
                _styledTextField('Enter phone number...', phoneController, keyboardType: TextInputType.phone),
                _styledTextField('Enter offered amount...', amountController, keyboardType: TextInputType.number),
              ],
            ),
          ),
          actions: [
            TextButton(
              style: TextButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.tertiary,
              ),
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel', style: TextStyle(fontFamily: 'Helvetica Neue')),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: accentColor,
                foregroundColor: Theme.of(context).colorScheme.tertiary,
              ),
              onPressed: () async {
                listing.name = titleController.text;
                listing.phone = phoneController.text;
                listing.amount = amountController.text;

                await listingsDatabase.updateListings(listing, {
                  'name': titleController.text,
                  'phone': phoneController.text,
                  'amount': amountController.text,
                });

                if (context.mounted) {
                  setState(() {});
                  Navigator.of(context).pop();
                }
              },
              child: const Text('Save Changes', style: TextStyle(fontFamily: 'Helvetica Neue')),
            ),
          ],
        );
      },
    );
  }

  void _showPhoneNumberDialog(Listings listing) {
    TextEditingController phoneNumberController = TextEditingController();
    final accountsDatabase = AccountsDatabase();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Enter Your Phone Number', 
            style: TextStyle(fontFamily: 'Helvetica Neue')
          ),
          content: SingleChildScrollView(
            child: _styledTextField(
              'Enter phone number...', 
              phoneNumberController, 
              keyboardType: TextInputType.phone
            ),
          ),
          actions: [
            TextButton(
              style: TextButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.tertiary,
              ),
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel', 
                style: TextStyle(fontFamily: 'Helvetica Neue')
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: accentColor,
                foregroundColor: Theme.of(context).colorScheme.tertiary,
              ),
              onPressed: () async {
                User? user = FirebaseAuth.instance.currentUser;
                if (user != null) {
                  String phoneNumber = phoneNumberController.text.trim();

                  await accountsDatabase.updateUserPhoneNumber(
                    user.displayName, 
                    phoneNumber
                  );

                  Listings duplicateListing = Listings(
                    author: listing.author,
                    genre: listing.genre,
                    amount: listing.amount,
                    name: listing.name,
                    phone: phoneNumber,
                    status: '0',
                    jobber: '1',
                    senderName: user.displayName ?? 'Unknown',
                    image: listing.image,
                    location: listing.location,
                  );

                  await listingsDatabase.createListings(duplicateListing);

                  if (context.mounted) {
                    Navigator.of(context).pop();
                    Navigator.of(context).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Phone number saved and request submitted successfully!',
                          style: TextStyle(fontFamily: 'Helvetica Neue')
                        ),
                      ),
                    );
                  }
                }
              },
              child: const Text('Submit', 
                style: TextStyle(fontFamily: 'Helvetica Neue')
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = [
      buildHomeContent(),
      const RequestsPage(),
      const ProfilePage(),
    ];

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        centerTitle: true,
        title: const Text('GEEG', style: TextStyle(fontSize: 32, color: accentColor, fontFamily: 'Futura')),
        backgroundColor: Theme.of(context).colorScheme.surface,
      ),
      body: pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        elevation: 0,
        currentIndex: _selectedIndex,
        onTap: _navigateBottomBar,
        selectedItemColor: accentColor,
        unselectedLabelStyle: const TextStyle(fontFamily: 'Helvetica Neue'),
        selectedLabelStyle: const TextStyle(fontFamily: 'Helvetica Neue', fontWeight: FontWeight.bold),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_filled), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.work), label: 'Requests'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
      floatingActionButton: _selectedIndex == 0
          ? FloatingActionButton(
              elevation: 0,
              onPressed: _showCreateListingDialog,
              backgroundColor: accentColor,
              child: const Icon(Icons.add),
            )
          : null,
    );
  }

  Widget buildHomeContent() {
    return StreamBuilder<List<Listings>>(
      stream: listingsDatabase.stream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(child: Text('No listings available.', style: TextStyle(fontFamily: 'Helvetica Neue')));
        }

        var listings = snapshot.data!.where((listing) => listing.jobber == '0').toList();

        return ListView.builder(
          padding: const EdgeInsets.all(10),
          itemCount: listings.length,
          itemBuilder: (context, index) {
            final listing = listings[index];
            return GestureDetector(
              onTap: () => _showListingDetails(listing),
              child: Card(
                color: Theme.of(context).colorScheme.primary,
                margin: const EdgeInsets.symmetric(vertical: 8),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                elevation: 1,
                child: Column(
                  children: [
                    if (listing.image != null)
                      ClipRRect(
                        borderRadius: BorderRadius.only(topLeft: Radius.circular(15), topRight: Radius.circular(15)),
                        child: Image.memory(
                          base64Decode(_normalizeBase64(listing.image!)),
                          width: double.infinity,
                          height: 200,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ListTile(
                      title: Text(
                        listing.name, 
                        style: const TextStyle(
                          fontSize: 18, 
                          fontWeight: FontWeight.bold, 
                          fontFamily: 'Helvetica Neue'
                        ),
                        overflow: TextOverflow.visible,
                        softWrap: true,
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Price: \$${listing.amount} | ${listing.genre}',
                            style: const TextStyle(fontFamily: 'Helvetica Neue'),
                            overflow: TextOverflow.visible,
                            softWrap: true,
                          ),
                          Text(
                            'Location: ${listing.location}',
                            style: const TextStyle(fontFamily: 'Helvetica Neue'),
                            overflow: TextOverflow.visible,
                            softWrap: true,
                          ),
                          const SizedBox(height: 8),
                          Align(
                            alignment: Alignment.bottomLeft,
                            child: Text(
                              'Posted by: ${listing.author}',
                              style: const TextStyle(
                                fontFamily: 'Helvetica Neue', 
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                              overflow: TextOverflow.visible,
                              softWrap: true,
                            ),
                          ),
                        ],
                      ),
                      contentPadding: const EdgeInsets.all(16),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  String _normalizeBase64(String base64String) {
    return base64String.padRight(base64String.length + (4 - base64String.length % 4) % 4, '=');
  }
}
