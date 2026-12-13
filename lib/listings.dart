class Listings {
  int? id;
  String author;
  String genre;
  String amount;
  String name;
  String phone;
  String status;
  String? jobber;
  String? senderName;
  String? image;
  String? location;


  Listings({
    this.id,
    required this.author,
    required this.genre,
    required this.amount,
    required this.name,
    required this.phone,
    required this.status,
    this.jobber,
    this.senderName,
    this.image,
    this.location,
  });

  factory Listings.fromMap(Map<String, dynamic> map) {
    return Listings(
      id: map['id'] as int,
      author: map['author'] as String,
      genre: map['genre'] as String,
      amount: map['amount'] as String,
      name: map['name'] as String,
      phone: map['phone'] as String,
      status: map['status'] as String,
      jobber: map['jobber'] as String,
      senderName: map['senderName'] as String,
      image: map['image'] as String,
      location: map['location'] as String,
    );

  }

  Map<String, dynamic> toMap() {
    return {
      'author': author,
      'genre': genre,
      'amount': amount,
      'name': name,
      'phone': phone,
      'status': status,
      'jobber': jobber,
      'senderName': senderName,
      'image': image,
      'location': location,
    };
  }
}

class Accounts {
  int? id;
  String displayName2;
  String? phoneNumber;
  String emailAddress;
  String? completedListings;
  String? description;
  String? cleaning;
  String? petCare;
  String? houseWork;
  String? gardening;
  String? story;

  Accounts({
    this.id,
    required this.displayName2,
    this.phoneNumber,
    required this.emailAddress,
    this.completedListings,
    this.description,
    this.cleaning,
    this.gardening,
    this.houseWork,
    this.petCare,
    this.story,
  });

  factory Accounts.fromMap(Map<String, dynamic> map) {
    return Accounts(
      id: map['id'] as int,
      displayName2: map['displayName2'] as String,
      phoneNumber: map['phoneNumber'] as String,
      emailAddress: map['emailAddress'] as String,
      completedListings: map['completedListings'] as String,
      description: map['description'] as String,
      cleaning: map['cleaning'] as String,
      gardening: map['gardening'] as String,
      houseWork: map['houseWork'] as String,
      petCare: map['petCare'] as String,
      story: map['story'] as String,

    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'displayName2': displayName2,
      'phoneNumber': phoneNumber,
      'emailAddress': emailAddress,
      'completedListings': completedListings,
      'description': description,
      'cleaning': cleaning,
      'gardening': gardening,
      'houseWork': houseWork,
      'petCare': petCare,
      'story': story,
    };
  }
}
