import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:geeg_flutter/listings.dart';

class ListingsDatabase {
  final SupabaseClient supabase = Supabase.instance.client;

  Future<void> createListings(Listings newListing) async {
    await supabase.from('listings').insert(newListing.toMap());
  }

  final Stream<List<Listings>> stream = Supabase.instance.client
      .from('listings')
      .stream(primaryKey: ['id'])
      .map((data) => data.map((listingsMap) => Listings.fromMap(listingsMap)).toList());

  Future<void> deleteListings(int id) async {
    await supabase.from('listings').delete().eq('id', id);
  }

  Future<void> updateListings(Listings oldListings, Map<String, dynamic> newListingData) async {
    await supabase.from('listings').update(newListingData).eq('id', oldListings.id!);
  }

  Future<List<Listings>> getListingsByAuthor(String author) async {
    final response = await supabase.from('listings').select().eq('author', author);
    return response.map((map) => Listings.fromMap(map)).toList();
  }

  Future<int> countCompletedRequestsBySender(String senderName) async {
    final response = await supabase
        .from('listings')
        .select('id')
        .eq('senderName', senderName)
        .eq('status', '1');

    return response.length;
  }
}

class AccountsDatabase {
  final SupabaseClient supabase = Supabase.instance.client;

  Future<void> createAccount(Accounts account) async {
    try {
      await supabase.from('accounts').insert({
        'displayName2': account.displayName2,
        'emailAddress': account.emailAddress,
        'phoneNumber': account.phoneNumber,
        'description': account.description,
      });
    } catch (e) {
      print("❌ Supabase insert error: $e");
    }
  }

  Future<Accounts?> getUserByEmail(String email) async {
    try {
      final response = await supabase.from('accounts').select().eq('emailAddress', email).maybeSingle();
      if (response != null) {
        return Accounts.fromMap(response);
      }
      return null;
    } catch (e) {
      print("❌ Supabase query error: $e");
      return null;
    }
  }

  Future<Accounts?> getUserByDisplayName(String displayName) async {
    try {
      final response = await supabase.from('accounts').select().eq('displayName2', displayName).maybeSingle();
      if (response != null) {
        return Accounts.fromMap(response);
      }
      return null;
    } catch (e) {
      print("❌ Supabase query error: $e");
      return null;
    }
  }

  Future<void> updateUserPhoneNumber(String? displayName, String phoneNumber) async {
    if (displayName != null) {
      try {
        await supabase.from('accounts').update({'phoneNumber': phoneNumber}).eq('displayName2', displayName);
      } catch (e) {
        print("❌ Error updating phone number: $e");
      }
    } else {
      print("❌ Display name is null, cannot update phone number.");
    }
  }

  Future<void> updateUserDescription(String displayName, String description) async {
    if (displayName.isNotEmpty) {
      try {
        await supabase.from('accounts').update({'description': description}).eq('displayName2', displayName);
      } catch (e) {
        print("❌ Error updating description: $e");
      }
    } else {
      print("❌ Display name is empty, cannot update description.");
    }
  }

  Future<void> updateUserGardening(String displayName, String gardening) async {
    if (displayName.isNotEmpty) {
      try {
        await supabase.from('accounts').update({'gardening': gardening}).eq('displayName2', displayName);
      } catch (e) {
        print("❌ Error updating gardening: $e");
      }
    } else {
      print("❌ Display name is empty, cannot update gardening.");
    }
  }

  Future<void> updateUserCleaning(String displayName, String cleaning) async {
    if (displayName.isNotEmpty) {
      try {
        await supabase.from('accounts').update({'cleaning': cleaning}).eq('displayName2', displayName);
      } catch (e) {
        print("❌ Error updating cleaning: $e");
      }
    } else {
      print("❌ Display name is empty, cannot update cleaning.");
    }
  }

  Future<void> updateUserPetCare(String displayName, String petCare) async {
    if (displayName.isNotEmpty) {
      try {
        await supabase.from('accounts').update({'petCare': petCare}).eq('displayName2', displayName);
      } catch (e) {
        print("❌ Error updating pet care: $e");
      }
    } else {
      print("❌ Display name is empty, cannot update pet care.");
    }
  }

  Future<void> updateUserHouseWork(String displayName, String houseWork) async {
    if (displayName.isNotEmpty) {
      try {
        await supabase.from('accounts').update({'houseWork': houseWork}).eq('displayName2', displayName);
      } catch (e) {
        print("❌ Error updating house work: $e");
      }
    } else {
      print("❌ Display name is empty, cannot update house work.");
    }
  }

  Future<void> updateUserStory(String displayName, String story) async {
    if (displayName.isNotEmpty) {
      try {
        await supabase.from('accounts').update({'story': story}).eq('displayName2', displayName);
      } catch (e) {
        print("❌ Error updating story: $e");
      }
    } else {
      print("❌ Display name is empty, cannot update story.");
    }
  }
}
