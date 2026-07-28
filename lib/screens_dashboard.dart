import 'package:flutter/material.dart';
import 'data_manager.dart';
import 'screens_intro.dart';

// --- STUDENT DASHBOARD ---
class StudentDashboard extends StatefulWidget {
  const StudentDashboard({super.key});

  @override
  State<StudentDashboard> createState() => _StudentDashboardState();
}

class _StudentDashboardState extends State<StudentDashboard> {
  String _searchQuery = "";
  String _selectedCategory = "All";

  // Helper to format currency
  String formatPeso(double amount) {
    return "₱${amount.toStringAsFixed(2)}";
  }

  @override
  Widget build(BuildContext context) {
    final user = DataManager().currentUser;
    // Check Dark Mode Status
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      
      // 🛒 FLOATING CART
      floatingActionButton: ValueListenableBuilder<List<CartItem>>(
        valueListenable: DataManager().cart,
        builder: (context, cartItems, _) {
          if (cartItems.isEmpty) return const SizedBox.shrink();
          final totalCount = cartItems.fold(0, (sum, item) => sum + item.quantity);
          final totalPrice = DataManager().getCartTotal();
          
          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            child: FloatingActionButton.extended(
              backgroundColor: const Color(0xFFE6D700), // Gold
              foregroundColor: Colors.black,
              elevation: 8,
              onPressed: () => _showCartScreen(context),
              icon: const Icon(Icons.shopping_cart, weight: 800),
              label: Text(
                "$totalCount Items • ${formatPeso(totalPrice)}",
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ),
          );
        },
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,

      body: CustomScrollView(
        slivers: [
          // 🟢 HEADER (Fixed Opacity & Blend)
          SliverAppBar(
            expandedHeight: 180.0,
            floating: true,
            pinned: true,
            backgroundColor: const Color(0xFF05A814),
            elevation: 0,
            actions: [
              Container(
                margin: const EdgeInsets.only(right: 8),
                decoration: const BoxDecoration(color: Colors.black26, shape: BoxShape.circle),
                child: IconButton(
                  // Icon changes based on mode
                  icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode, color: Colors.white),
                  onPressed: () => DataManager().toggleTheme(!isDark),
                ),
              ),
              ValueListenableBuilder<List<Request>>(
                valueListenable: DataManager().requests,
                builder: (context, requests, _) {
                  final myReady = requests.where((r) => r.studentName == user && r.status == "Ready").toList();
                  return Stack(
                    alignment: Alignment.center,
                    children: [
                      IconButton(icon: const Icon(Icons.notifications_none, size: 28), onPressed: () => _showOrderHistory(context, user)),
                      if (myReady.isNotEmpty)
                        Positioned(
                          right: 12, top: 10,
                          child: Container(
                            padding: const EdgeInsets.all(5),
                            decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                            child: Text("${myReady.length}", style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                          ),
                        ),
                    ],
                  );
                },
              ),
              IconButton(icon: const Icon(Icons.logout), onPressed: () => Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const LoginScreen()), (route) => false)),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  // 1. Green Base
                  Container(color: const Color(0xFF05A814)),
                  
                  // 2. Image with Low Opacity (50%)
                  Opacity(
                    opacity: 0.5, // ✅ Barely visible (50%)
                    child: Image.asset(
                      "assets/header_bg.jpg", 
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => const SizedBox(), // Hide if missing
                    ),
                  ),
                  
                  // 3. Gradient Overlay (Bottom Fade)
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, Colors.black.withOpacity(0.6)],
                      ),
                    ),
                  ),

                  // 4. Text Info
                  Positioned(
                    bottom: 25, left: 20,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text("NDKC Market", style: TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w900, letterSpacing: 1)),
                        const SizedBox(height: 5),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(color: Colors.black45, borderRadius: BorderRadius.circular(20)),
                          child: Text("Student: $user", style: const TextStyle(color: Colors.white, fontSize: 14)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          // 🔍 SEARCH & TABS
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 10),
              child: Column(
                children: [
                  TextField(
                    onChanged: (val) => setState(() => _searchQuery = val),
                    // Text color changes in Dark Mode
                    style: TextStyle(color: isDark ? Colors.white : Colors.black),
                    decoration: InputDecoration(
                      hintText: "Search items...",
                      hintStyle: TextStyle(color: isDark ? Colors.grey : Colors.grey[400]),
                      prefixIcon: Icon(Icons.search, color: isDark ? Colors.white70 : Colors.grey),
                      filled: true,
                      // Input background changes in Dark Mode
                      fillColor: isDark ? const Color(0xFF2C2C2C) : Colors.white,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                    ),
                  ),
                  const SizedBox(height: 20),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: ["All", "Favorites", "Food", "Drink", "Snack"].map((cat) {
                        final isSelected = _selectedCategory == cat;
                        final isFavTab = cat == "Favorites";
                        return Padding(
                          padding: const EdgeInsets.only(right: 10),
                          child: GestureDetector(
                            onTap: () => setState(() => _selectedCategory = cat),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                              decoration: BoxDecoration(
                                // Button color changes in Dark Mode
                                color: isSelected 
                                    ? (isFavTab ? Colors.red : const Color(0xFF05A814)) 
                                    : (isDark ? const Color(0xFF2C2C2C) : Colors.white),
                                borderRadius: BorderRadius.circular(30),
                                border: Border.all(color: isSelected ? Colors.transparent : Colors.grey.withOpacity(0.3)),
                              ),
                              child: Row(
                                children: [
                                  if (isFavTab) Icon(Icons.favorite, size: 16, color: isSelected ? Colors.white : Colors.red),
                                  if (isFavTab) const SizedBox(width: 5),
                                  Text(
                                    cat, 
                                    style: TextStyle(
                                      // Text color changes in Dark Mode
                                      color: isSelected ? Colors.white : (isDark ? Colors.white70 : Colors.black87), 
                                      fontWeight: FontWeight.bold
                                    )
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  )
                ],
              ),
            ),
          ),

          // 📦 PRODUCT GRID
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 100),
            sliver: ValueListenableBuilder<List<Store>>(
              valueListenable: DataManager().storesNotifier,
              builder: (context, stores, _) {
                final allItems = [];
                for(var s in stores) {
                  for(var i in s.items) {
                    if (_selectedCategory == "Favorites") {
                      if (!DataManager().isFavorite(i)) continue;
                    } else if (_selectedCategory != "All" && i.category != _selectedCategory) {
                      continue;
                    }
                    if (_searchQuery.isNotEmpty && !i.name.toLowerCase().contains(_searchQuery.toLowerCase())) continue;
                    allItems.add({'item': i, 'store': s});
                  }
                }
                
                if (allItems.isEmpty) return const SliverToBoxAdapter(child: Center(child: Padding(padding: EdgeInsets.only(top: 50), child: Text("No items found", style: TextStyle(color: Colors.grey)))));

                return SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: 0.75, mainAxisSpacing: 16, crossAxisSpacing: 16),
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final data = allItems[index];
                      return _buildPremiumCard(context, data['item'] as Item, data['store'] as Store);
                    },
                    childCount: allItems.length,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // 💎 PREMIUM CARD (Fixed for Dark Mode)
  Widget _buildPremiumCard(BuildContext context, Item item, Store store) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Container(
      decoration: BoxDecoration(
        // Card Background adapts to Dark Mode
        color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(isDark ? 0.3 : 0.08), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 5,
                child: ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                  child: Container(
                    color: isDark ? Colors.grey[800] : Colors.grey[100],
                    width: double.infinity,
                    child: Image.asset(item.imagePath, fit: BoxFit.cover, errorBuilder: (_,__,___) => Icon(Icons.fastfood, size: 40, color: Colors.grey[400])),
                  ),
                ),
              ),
              Expanded(
                flex: 4,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Item Name Text (Fixed for Dark Mode)
                          Text(
                            item.name, 
                            maxLines: 1, 
                            overflow: TextOverflow.ellipsis, 
                            style: TextStyle(
                              fontWeight: FontWeight.bold, 
                              fontSize: 15,
                              color: isDark ? Colors.white : Colors.black // ✅ Explicit color fix
                            )
                          ),
                          Text(formatPeso(item.price), style: const TextStyle(color: Color(0xFF05A814), fontWeight: FontWeight.w900, fontSize: 16)),
                        ],
                      ),
                      SizedBox(
                        width: double.infinity,
                        height: 32,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF05A814), padding: EdgeInsets.zero, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                          onPressed: () {
                            DataManager().addToCart(item, store);
                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Added ${item.name}"), duration: const Duration(milliseconds: 500), backgroundColor: const Color(0xFF05A814)));
                          },
                          child: const Text("ADD", style: TextStyle(fontSize: 12, color: Colors.white, fontWeight: FontWeight.bold)),
                        ),
                      )
                    ],
                  ),
                ),
              ),
            ],
          ),
          Positioned(
            top: 8, right: 8,
            child: ValueListenableBuilder<List<Item>>(
              valueListenable: DataManager().favoritesNotifier,
              builder: (context, favs, _) {
                final isFav = DataManager().isFavorite(item);
                return GestureDetector(
                  onTap: () => DataManager().toggleFavorite(item),
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(color: Colors.white.withOpacity(0.9), shape: BoxShape.circle),
                    child: Icon(isFav ? Icons.favorite : Icons.favorite_border, color: isFav ? Colors.red : Colors.grey, size: 20),
                  ),
                );
              },
            ),
          )
        ],
      ),
    );
  }

  // 🛒 CART SHEET (With Keyboard Fix)
  void _showCartScreen(BuildContext context) {
    final roomCtrl = TextEditingController();
    final sectionCtrl = TextEditingController();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showModalBottomSheet(
      context: context, 
      isScrollControlled: true, // ✅ Required for keyboard resizing
      backgroundColor: Colors.transparent,
      builder: (context) => Padding(
        // ✅ THIS PADDING FIXES THE KEYBOARD ISSUE
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: Container(
          height: MediaQuery.of(context).size.height * 0.70, // Slightly shorter for better view
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor, 
            borderRadius: const BorderRadius.vertical(top: Radius.circular(30))
          ),
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min, // shrink to fit content
            children: [
              Text("Your Cart", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.primary)),
              const Divider(),
              Expanded(
                child: ValueListenableBuilder<List<CartItem>>(
                  valueListenable: DataManager().cart,
                  builder: (context, cartItems, _) {
                    if (cartItems.isEmpty) return const Center(child: Text("Cart is empty"));
                    return ListView.separated(
                      itemCount: cartItems.length, separatorBuilder: (_,__) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final c = cartItems[index];
                        return ListTile(
                          leading: Image.asset(c.item.imagePath, width: 50, height: 50, fit: BoxFit.cover, errorBuilder: (_,__,___)=>const Icon(Icons.fastfood)),
                          title: Text(c.item.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text("${formatPeso(c.item.price)} x ${c.quantity}"),
                          trailing: IconButton(icon: const Icon(Icons.delete_outline, color: Colors.red), onPressed: () => DataManager().removeFromCart(c.item)),
                        );
                      },
                    );
                  },
                ),
              ),
              const SizedBox(height: 20),
              // INPUTS
              Row(children: [
                Expanded(child: TextField(
                  controller: roomCtrl, 
                  style: TextStyle(color: isDark ? Colors.white : Colors.black), 
                  decoration: const InputDecoration(labelText: "Room #", prefixIcon: Icon(Icons.meeting_room), border: OutlineInputBorder())
                )),
                const SizedBox(width: 10),
                Expanded(child: TextField(
                  controller: sectionCtrl, 
                  style: TextStyle(color: isDark ? Colors.white : Colors.black), 
                  decoration: const InputDecoration(labelText: "Section", prefixIcon: Icon(Icons.groups), border: OutlineInputBorder())
                )),
              ]),
              const SizedBox(height: 20),
              SizedBox(width: double.infinity, height: 60, child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF05A814)),
                onPressed: () {
                  if(roomCtrl.text.isEmpty || sectionCtrl.text.isEmpty) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Please fill in Room & Section"))); return; }
                  DataManager().checkoutCart(roomCtrl.text, sectionCtrl.text);
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Order Submitted Successfully!")));
                },
                child: const Text("CHECKOUT NOW", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
              ))
            ],
          ),
        ),
      ),
    );
  }

  void _showOrderHistory(BuildContext context, String studentName) {
    showModalBottomSheet(
      context: context, backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.7,
        decoration: BoxDecoration(color: Theme.of(context).scaffoldBackgroundColor, borderRadius: const BorderRadius.vertical(top: Radius.circular(30))),
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Text("Order History", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.primary)),
            const Divider(),
            Expanded(
              child: ValueListenableBuilder<List<Request>>(
                valueListenable: DataManager().requests,
                builder: (context, requests, _) {
                  final myOrders = requests.where((r) => r.studentName == studentName).toList();
                  if (myOrders.isEmpty) return const Center(child: Text("No past orders found."));
                  return ListView.separated(
                    itemCount: myOrders.length, separatorBuilder: (_,__) => const Divider(),
                    itemBuilder: (context, index) {
                      final req = myOrders[index];
                      Color color = Colors.grey;
                      if (req.status == "Approved") color = Colors.blue;
                      if (req.status == "Ready") color = const Color(0xFF05A814);
                      return ListTile(
                        leading: CircleAvatar(backgroundColor: color.withOpacity(0.1), child: Icon(Icons.receipt, color: color)),
                        title: Text(req.itemName, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text(req.status, style: TextStyle(color: color, fontWeight: FontWeight.bold)),
                        trailing: Text(formatPeso(req.totalAmount)),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// --- FACULTY & STORE DASHBOARDS (UNCHANGED) ---
class TeacherDashboard extends StatelessWidget {
  const TeacherDashboard({super.key});
  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Faculty Access"), 
          backgroundColor: const Color(0xFF05A814), 
          foregroundColor: Colors.white,
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: () async {
                await DataManager().fetchOrders();
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Orders updated!")));
              },
            ),
            IconButton(icon: const Icon(Icons.logout), onPressed: () => Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const LoginScreen()), (route) => false)),
          ],
          bottom: const TabBar(
            indicatorColor: Colors.white, labelColor: Colors.white, unselectedLabelColor: Colors.white60,
            tabs: [Tab(text: "Pending"), Tab(text: "History")],
          ),
        ),
        body: TabBarView(
          children: [
            _buildRequestList(context, "Pending"),
            _buildRequestList(context, "History"),
          ],
        ),
      ),
    );
  }

  Widget _buildRequestList(BuildContext context, String type) {
     return ValueListenableBuilder(
       valueListenable: DataManager().requests,
       builder: (context, requests, _) {
         final list = type == "Pending" 
             ? requests.where((r) => r.status == "Pending").toList()
             : requests.where((r) => r.status != "Pending").toList().reversed.toList();
         
         if (list.isEmpty) return Center(child: Text("No $type Orders"));
         
         return ListView.builder(
           itemCount: list.length, padding: const EdgeInsets.all(16),
           itemBuilder: (context, index) {
             final req = list[index];
             return Card(child: ListTile(
               leading: CircleAvatar(backgroundColor: const Color(0xFFE6D700), child: Text(req.studentName[0].toUpperCase(), style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold))),
               title: Text(req.studentName, style: const TextStyle(fontWeight: FontWeight.bold)),
               subtitle: Text("${req.itemName}\nRoom ${req.classroom} - ${req.section}"), isThreeLine: true,
               trailing: type == "Pending" 
                 ? ElevatedButton(
                     style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF05A814)), 
                     onPressed: () => DataManager().updateStatus(req.id, "Approved"), 
                     child: const Text("APPROVE", style: TextStyle(color: Colors.white))
                   ) 
                 : Text(req.status, style: TextStyle(fontWeight: FontWeight.bold, color: req.status == "Approved" ? Colors.blue : Colors.black)),
             ));
           },
         );
       },
     );
  }
}

class StoreDashboard extends StatelessWidget {
  const StoreDashboard({super.key});
  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2, 
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Store Panel"), 
          backgroundColor: Colors.black, foregroundColor: Colors.white,
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: () async {
                await DataManager().fetchOrders();
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Orders updated!")));
              },
            ),
            IconButton(icon: const Icon(Icons.logout), onPressed: () => Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const LoginScreen()), (route) => false)),
          ],
          bottom: const TabBar(
            indicatorColor: Color(0xFFE6D700), labelColor: Color(0xFFE6D700), unselectedLabelColor: Colors.grey,
            tabs: [Tab(text: "Active Orders"), Tab(text: "History")],
          ),
        ),
        body: const TabBarView(children: [_OrdersView(), _HistoryView()]),
      ),
    );
  }
}

class _OrdersView extends StatelessWidget {
  const _OrdersView();
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: DataManager().requests,
      builder: (context, requests, _) {
        final active = requests.where((r) => r.status == "Approved" || r.status == "Ready").toList();
        
        if (active.isEmpty) return const Center(child: Text("No Active Orders"));
        
        return ListView.builder(
          itemCount: active.length, padding: const EdgeInsets.all(16),
          itemBuilder: (context, index) {
            final req = active[index];
            final isReady = req.status == "Ready";
            return Card(
              color: isReady ? Colors.green.withOpacity(0.1) : null, 
              child: ListTile(
                title: Text(req.itemName, style: const TextStyle(fontWeight: FontWeight.bold)), 
                subtitle: Text("For: ${req.studentName} (Rm ${req.classroom})"),
                trailing: isReady 
                  ? ElevatedButton(
                      onPressed: () => DataManager().updateStatus(req.id, "Claimed"), 
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.black), 
                      child: const Text("MARK CLAIMED", style: TextStyle(color: Colors.white))
                    )
                  : ElevatedButton(
                      onPressed: () => DataManager().updateStatus(req.id, "Ready"), 
                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE6D700), foregroundColor: Colors.black), 
                      child: const Text("MARK READY")
                    ),
              ),
            );
          },
        );
      },
    );
  }
}

class _HistoryView extends StatelessWidget {
  const _HistoryView();
  @override
  Widget build(BuildContext context) {
    String formatPeso(double amount) {
      return "₱${amount.toStringAsFixed(2)}";
    }

    return ValueListenableBuilder(
      valueListenable: DataManager().requests,
      builder: (context, requests, _) {
        final claimed = requests.where((r) => r.status == "Claimed").toList().reversed.toList();
        if (claimed.isEmpty) return const Center(child: Text("No Completed Orders Yet"));
        return ListView.separated(
          itemCount: claimed.length, padding: const EdgeInsets.all(16), separatorBuilder: (_,__) => const Divider(),
          itemBuilder: (context, index) {
            final req = claimed[index];
            return ListTile(
              leading: const Icon(Icons.check_circle, color: Colors.green),
              title: Text(req.itemName),
              subtitle: Text("Sold to: ${req.studentName}"),
              trailing: Text(formatPeso(req.totalAmount)),
            );
          },
        );
      },
    );
  }
}