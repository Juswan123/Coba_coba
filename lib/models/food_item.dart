class FoodItem {
  String id;
  String restaurantName;
  String menuName;
  double price;
  String location;
  String? googleMapsLink;
  String description;
  List<String> imageUrls;
  List<String> tags;
  double rating;
  DateTime createdAt;
  String userId;
  String? userAvatar;
  String? userName;

  FoodItem({
    required this.id,
    required this.restaurantName,
    required this.menuName,
    required this.price,
    required this.location,
    this.googleMapsLink,
    required this.description,
    required this.imageUrls,
    required this.tags,
    this.rating = 0.0,
    required this.createdAt,
    required this.userId,
    this.userAvatar,
    this.userName,
  });

  factory FoodItem.fromJson(Map<String, dynamic> json) {
    return FoodItem(
      id: json['id'],
      restaurantName: json['restaurantName'],
      menuName: json['menuName'],
      price: json['price'].toDouble(),
      location: json['location'],
      googleMapsLink: json['googleMapsLink'],
      description: json['description'],
      imageUrls: List<String>.from(json['imageUrls']),
      tags: List<String>.from(json['tags']),
      rating: json['rating']?.toDouble() ?? 0.0,
      createdAt: DateTime.parse(json['createdAt']),
      userId: json['userId'],
      userAvatar: json['userAvatar'],
      userName: json['userName'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'restaurantName': restaurantName,
      'menuName': menuName,
      'price': price,
      'location': location,
      'googleMapsLink': googleMapsLink,
      'description': description,
      'imageUrls': imageUrls,
      'tags': tags,
      'rating': rating,
      'createdAt': createdAt.toIso8601String(),
      'userId': userId,
      'userAvatar': userAvatar,
      'userName': userName,
    };
  }
}