import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

// --- CONFIGURATION ---
const String GOOGLE_SCRIPT_URL = "https://script.google.com/macros/s/AKfycbzRast6OQ41y2Ke-tN6XeQthvnjPNCUyRdBMEqehjI8Z_p_MeRe9reAkyS5dTnBkjNp/exec"; 

// --- DATA MODELS ---
class Item {
  final String name;
  final double price;
  final String category;
  final String imagePath;

  Item({required this.name, required this.price, required this.category, required this.imagePath});
  
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'price': price,
      'category': category,
      'imagePath': imagePath,
    };
  }

  factory Item.fromMap(Map<String, dynamic> map) {
    return Item(
      name: map['name'],
      price: map['price'],
      category: map['category'],
      imagePath: map['imagePath'],
    );
  }
}

class Store {
  final String name;
  final String location;
  List<Item> items;

  Store({required this.name, required this.location, required this.items});
}

class Request {
  final String id;
  final String studentName;
  final String itemName;
  final String storeName;
  final String classroom;
  final String section;
  final double totalAmount;
  String status;
  final String timestamp; 

  Request({
    required this.id,
    required this.studentName,
    required this.itemName,
    required this.storeName,
    required this.classroom,
    required this.section,
    required this.totalAmount,
    this.status = "Pending",
    required this.timestamp,
  });

  factory Request.fromJson(Map<String, dynamic> json) {
    return Request(
      id: json['id'].toString(),
      studentName: json['studentName'].toString(),
      itemName: json['itemName'].toString(),
      storeName: json['storeName'].toString(),
      classroom: json['classroom'].toString(),
      section: json['section'].toString(),
      totalAmount: double.tryParse(json['totalAmount'].toString()) ?? 0.0,
      status: json['status'].toString(),
      timestamp: json['timestamp'].toString(),
    );
  }
}

class CartItem {
  final Item item;
  final Store store;
  int quantity;
  CartItem({required this.item, required this.store, this.quantity = 1});
}

// --- DATA MANAGER ---
class DataManager {
  static final DataManager _instance = DataManager._internal();
  factory DataManager() => _instance;
  DataManager._internal();

  String currentUser = "Guest"; 
  void login(String name) => currentUser = name;

  // --- NOTIFIERS (The Dashboard listens to these) ---
  ValueNotifier<ThemeMode> themeNotifier = ValueNotifier(ThemeMode.system);
  ValueNotifier<List<Item>> favoritesNotifier = ValueNotifier([]); 
  ValueNotifier<List<Store>> storesNotifier = ValueNotifier([]);
  ValueNotifier<List<Request>> requests = ValueNotifier([]);
  ValueNotifier<List<CartItem>> cart = ValueNotifier([]);
  ValueNotifier<bool> isLoading = ValueNotifier(false); 

  // --- INITIALIZATION ---
  Future<void> initData() async {
    await _loadLocalPreferences();

    // HARDCODED INVENTORY (You can add more items here)
    storesNotifier.value = [
      Store(
        name: "NDKC Canteen", 
        location: "Main Canteen", 
        items: [
          Item(name: "Chicken Sandwich", price: 35.0, category: "Food", imagePath: "assets/chicken_sandwich.png"),
          Item(name: "Rice Meal (Chicken)", price: 75.0, category: "Food", imagePath: "assets/rice_meal.png"),
          Item(name: "Bottled Water", price: 20.0, category: "Drink", imagePath: "assets/water.png"),
          Item(name: "Turon", price: 10.0, category: "Snack", imagePath: "assets/turon.png"),
          Item(name: "Coke Mismo", price: 25.0, category: "Drink", imagePath: "assets/water.png"),
          Item(name: "Burger", price: 40.0, category: "Food", imagePath: "assets/chicken_sandwich.png"),
        ]
      ),
    ];
    
    await fetchOrders();
  }

  // --- LOCAL PREFERENCES ---
  Future<void> _loadLocalPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    bool? isDark = prefs.getBool('isDarkMode');
    if (isDark != null) {
      themeNotifier.value = isDark ? ThemeMode.dark : ThemeMode.light;
    }

    String? favString = prefs.getString('favorites');
    if (favString != null) {
      List<dynamic> decoded = jsonDecode(favString);
      favoritesNotifier.value = decoded.map((i) => Item.fromMap(i)).toList();
    }
  }

  Future<void> toggleTheme(bool isDark) async {
    themeNotifier.value = isDark ? ThemeMode.dark : ThemeMode.light;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isDarkMode', isDark);
  }

  Future<void> toggleFavorite(Item item) async {
    final prefs = await SharedPreferences.getInstance();
    List<Item> currentFavs = List.from(favoritesNotifier.value);
    
    bool exists = currentFavs.any((element) => element.name == item.name);

    if (exists) {
      currentFavs.removeWhere((element) => element.name == item.name);
    } else {
      currentFavs.add(item);
    }

    favoritesNotifier.value = currentFavs;
    
    List<Map<String, dynamic>> mapList = currentFavs.map((i) => i.toMap()).toList();
    await prefs.setString('favorites', jsonEncode(mapList));
  }

  bool isFavorite(Item item) {
    return favoritesNotifier.value.any((element) => element.name == item.name);
  }

  // --- API CALLS ---
  Future<void> fetchOrders() async {
    isLoading.value = true;
    try {
      final response = await http.get(Uri.parse("$GOOGLE_SCRIPT_URL?action=getOrders"));
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        requests.value = data.map((json) => Request.fromJson(json)).toList().reversed.toList(); 
      }
    } catch (e) {
      print("Error fetching orders: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> checkoutCart(String room, String section) async {
    isLoading.value = true;
    final timestamp = DateTime.now().toIso8601String();
    
    for (var cartItem in cart.value) {
      final newOrder = {
        "action": "createOrder",
        "id": DateTime.now().millisecondsSinceEpoch.toString() + cartItem.item.name,
        "studentName": currentUser,
        "itemName": "${cartItem.item.name} (x${cartItem.quantity})",
        "storeName": cartItem.store.name,
        "classroom": room,
        "section": section,
        "totalAmount": cartItem.item.price * cartItem.quantity,
        "timestamp": timestamp
      };

      try {
        await http.post(Uri.parse(GOOGLE_SCRIPT_URL), body: jsonEncode(newOrder));
      } catch (e) {
        print("Error sending order: $e");
      }
    }
    
    cart.value = []; // Clear Cart
    await fetchOrders(); 
  }

  Future<void> updateStatus(String id, String newStatus) async {
    final index = requests.value.indexWhere((r) => r.id == id);
    if (index != -1) {
      requests.value[index].status = newStatus;
      requests.value = List.from(requests.value); // Trigger update
    }

    try {
      await http.post(
        Uri.parse(GOOGLE_SCRIPT_URL),
        body: jsonEncode({"action": "updateStatus", "id": id, "newStatus": newStatus})
      );
    } catch (e) {
      print("Error updating status: $e");
    }
  }

  // --- CART ---
  void addToCart(Item item, Store store) {
    final index = cart.value.indexWhere((c) => c.item.name == item.name);
    if (index != -1) {
      cart.value[index].quantity++;
      cart.value = List.from(cart.value);
    } else {
      cart.value = [...cart.value, CartItem(item: item, store: store)];
    }
  }

  void removeFromCart(Item item) {
    cart.value = cart.value.where((c) => c.item.name != item.name).toList();
  }

  double getCartTotal() {
    return cart.value.fold(0, (sum, item) => sum + (item.item.price * item.quantity));
  }
}