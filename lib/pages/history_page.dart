import 'package:flutter/material.dart';
import 'package:geeg_flutter/theme/theme.dart';
import 'package:geeg_flutter/listings.dart';
import 'package:geeg_flutter/listings_database.dart';
import 'package:firebase_auth/firebase_auth.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  final listingsDatabase = ListingsDatabase();
  User? user = FirebaseAuth.instance.currentUser;
  int completedByUser = 0;
  int completedForUser = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Completed Listings', style: TextStyle(fontWeight: FontWeight.bold, color: accentColor, fontFamily: 'Helvetica Neue')),
        centerTitle: true,
        backgroundColor: Theme.of(context).colorScheme.surface,
      ),
      body: StreamBuilder<List<Listings>>(
        stream: listingsDatabase.stream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No completed listings found.', style: TextStyle(fontFamily: 'Helvetica Neue')));
          }

          var completedListings = snapshot.data!
              .where((listing) => listing.senderName == user?.displayName && listing.status == '1')
              .toList();

          var completedForUserListings = snapshot.data!
              .where((listing) => listing.author == user?.displayName && listing.status == '1')
              .toList();

          completedByUser = completedListings.length;
          completedForUser = completedForUserListings.length;

          var uniqueListings = <Listings>[];

          for (var listing in completedListings) {
            bool isDuplicate = uniqueListings.any((uniqueListing) =>
                uniqueListing.name == listing.name &&
                uniqueListing.senderName == listing.senderName);

            if (!isDuplicate) {
              uniqueListings.add(listing);
            }
          }

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Completed by Me: $completedByUser",
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, fontFamily: 'Helvetica Neue'),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          "Completed for Me: $completedForUser",
                          style: const TextStyle(fontSize: 16, color: Colors.grey, fontFamily: 'Helvetica Neue'),
                        ),
                      ],
                    ),
                    const Icon(Icons.list_alt, color: accentColor, size: 30),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(10),
                  itemCount: uniqueListings.length,
                  itemBuilder: (context, index) {
                    final listing = uniqueListings[index];
                    return GestureDetector(
                      onTap: () => _showListingOptionsDialog(listing),
                      child: Card(
                        margin: const EdgeInsets.symmetric(vertical: 8),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                        color: Theme.of(context).colorScheme.primary,
                        elevation: 1,
                        child: ListTile(
                          title: Text(listing.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, fontFamily: 'Helvetica Neue')),
                          subtitle: Text('Requested by: ${listing.senderName}\nPrice: \$${listing.amount} | ${listing.genre}', style: const TextStyle(fontFamily: 'Helvetica Neue')),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showListingOptionsDialog(Listings listing) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Manage Completed Listing: ${listing.name}', style: const TextStyle(fontFamily: 'Helvetica Neue')),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Requested by: ${listing.senderName}', style: const TextStyle(fontFamily: 'Helvetica Neue')),
              Text('Price: \$${listing.amount}', style: const TextStyle(fontFamily: 'Helvetica Neue')),
              Text('Category: ${listing.genre}', style: const TextStyle(fontFamily: 'Helvetica Neue')),
            ],
          ),
          actions: [
            ElevatedButton(
              onPressed: () async {
                await _deleteListing(listing);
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

  Future<void> _deleteListing(Listings listing) async {
    try {
      await listingsDatabase.deleteListings(listing.id!);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Listing deleted successfully', style: TextStyle(fontFamily: 'Helvetica Neue'))),
        );
      }
    } catch (e) {
      print('Error deleting listing: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Error deleting listing', style: TextStyle(fontFamily: 'Helvetica Neue'))),
        );
      }
    }
  }
}