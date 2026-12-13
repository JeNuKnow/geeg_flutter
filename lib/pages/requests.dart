import 'package:flutter/material.dart';
import 'package:geeg_flutter/theme/theme.dart';
import 'package:geeg_flutter/listings.dart';
import 'package:geeg_flutter/listings_database.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'dart:convert';
import 'package:supabase_flutter/supabase_flutter.dart' as supabase;

class RequestsPage extends StatefulWidget {
  const RequestsPage({super.key});

  @override
  State<RequestsPage> createState() => _RequestsPageState();
}

class _RequestsPageState extends State<RequestsPage> {
  final listingsDatabase = ListingsDatabase();
  final accountsDatabase = AccountsDatabase();
  firebase_auth.User? user = firebase_auth.FirebaseAuth.instance.currentUser;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Active Requests', style: TextStyle(color: accentColor, fontFamily: 'Helvetica Neue')),
        backgroundColor: Theme.of(context).colorScheme.surface,
      ),
      body: StreamBuilder<List<Listings>>(
        stream: listingsDatabase.stream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No requests found.', style: TextStyle(fontFamily: 'Helvetica Neue')));
          }

          var myRequests = snapshot.data!
              .where((listing) => listing.author == user?.displayName && listing.jobber == '1' && listing.status != '1')
              .toList();

          if (myRequests.isEmpty) {
            return const Center(child: Text('No active requests.', style: TextStyle(fontFamily: 'Helvetica Neue')));
          }

          var uniqueRequests = <Listings>[];

          for (var listing in myRequests) {
            bool isDuplicate = uniqueRequests.any((uniqueListing) =>
                uniqueListing.name == listing.name &&
                uniqueListing.author == listing.author &&
                uniqueListing.senderName == listing.senderName);

            if (!isDuplicate) {
              uniqueRequests.add(listing);
            }
          }

          return ListView.builder(
            padding: const EdgeInsets.all(10),
            itemCount: uniqueRequests.length,
            itemBuilder: (context, index) {
              final listing = uniqueRequests[index];
              return GestureDetector(
                onTap: () => _showListingOptionsDialog(listing),
                child: Card(
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  color: Theme.of(context).colorScheme.primary,
                  elevation: 1,
                  child: ListTile(
                    title: Text(listing.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, fontFamily: 'Helvetica Neue')),
                    subtitle: Text('Requested by: ${listing.senderName}\nPhone Number: ${listing.phone} | ${listing.genre}', style: const TextStyle(fontFamily: 'Helvetica Neue')),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  void _showListingOptionsDialog(Listings listing) async {
    final senderName = listing.senderName ?? "Unknown";
    String? profileImageUrl;
    String? story;

    if (senderName != "Unknown") {
      final response = await supabase.Supabase.instance.client
          .from('accounts')
          .select('description, story')
          .eq('displayName2', senderName)
          .maybeSingle();

      if (response != null && mounted) {
        profileImageUrl = response['description'];
        story = response['story'];
      }
    }

    final completedRequests = senderName != "Unknown" ? await listingsDatabase.countCompletedRequestsBySender(senderName) : 0;

    if (!mounted) return;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          titlePadding: const EdgeInsets.all(16),
          contentPadding: const EdgeInsets.all(16),
          title: Row(
            children: [
              CircleAvatar(
                radius: 30,
                backgroundImage: profileImageUrl != null && profileImageUrl.isNotEmpty
                    ? _decodeBase64Image(profileImageUrl)
                    : const AssetImage('assets/images/default_profile.png') as ImageProvider,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(senderName, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, fontFamily: 'Helvetica Neue')),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (story != null && story.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    'Description: $story',
                    style: const TextStyle(fontFamily: 'Helvetica Neue', fontSize: 14, fontStyle: FontStyle.italic),
                  ),
                ),
              Text('Phone Number: ${listing.phone}', style: const TextStyle(fontFamily: 'Helvetica Neue')),
              Text('Category: ${listing.genre}', style: const TextStyle(fontFamily: 'Helvetica Neue')),
              Text('Completed Requests: $completedRequests', style: const TextStyle(fontSize: 14, fontFamily: 'Helvetica Neue', fontWeight: FontWeight.bold)),
            ],
          ),
          actions: [
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: accentColor,
              ),
              onPressed: () async {
                await listingsDatabase.updateListings(listing, {'status': '1'});
                if (context.mounted) {
                  setState(() {});
                  Navigator.of(context).pop();
                }
              },
              child: const Text('Mark as Complete', style: TextStyle(fontFamily: 'Helvetica Neue')),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: accentColor,
              ),
              onPressed: () async {
                await _deleteListingAndDuplicates(listing);
                if (context.mounted) {
                  setState(() {});
                  Navigator.of(context).pop();
                }
              },
              child: const Text('Delete', style: TextStyle(fontFamily: 'Helvetica Neue')),
            ),
          ],
        );
      },
    );
  }

  ImageProvider? _decodeBase64Image(String base64String) {
    try {
      return MemoryImage(base64Decode(base64String));
    } catch (e) {
      print("❌ Invalid Base64 string: $e");
      return null;
    }
  }

  Future<void> _deleteListingAndDuplicates(Listings listing) async {
    try {
      await listingsDatabase.deleteListings(listing.id!);
      setState(() {});
    } catch (e) {
      print("❌ Error deleting listing: $e");
    }
  }
}
