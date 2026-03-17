import 'package:flutter/material.dart';
import 'dart:math';

void main() => runApp(GstBillingApp());

class GstBillingApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'GST Billing App',
      theme: ThemeData(
        primarySwatch: Colors.deepPurple,
        brightness: Brightness.light,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: BillingHomePage(),
    );
  }
}

class Product {
  final String name;
  final int price; // in paise
  final int gstPercent;
  Product({required this.name, required this.price, required this.gstPercent});
}

class CartItem {
  final Product product;
  int quantity;
  CartItem({required this.product, this.quantity = 1});
}

class BillingHomePage extends StatefulWidget {
  @override
  _BillingHomePageState createState() => _BillingHomePageState();
}

class _BillingHomePageState extends State<BillingHomePage>
    with SingleTickerProviderStateMixin {
  final List<Product> products = [
    Product(name: 'Notebook', price: 5000, gstPercent: 12),
    Product(name: 'Pen', price: 1000, gstPercent: 5),
    Product(name: 'Bag', price: 15000, gstPercent: 18),
    Product(name: 'Shoes', price: 25000, gstPercent: 28),
    Product(name: 'Bottle', price: 8000, gstPercent: 12),
  ];
  final List<CartItem> cart = [];
  final List<Map<String, dynamic>> invoices = [];
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: Duration(milliseconds: 800),
      vsync: this,
    );
    _animation = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void addToCart(Product product) {
    setState(() {
      final idx = cart.indexWhere((item) => item.product.name == product.name);
      if (idx >= 0) {
        cart[idx].quantity++;
      } else {
        cart.add(CartItem(product: product));
      }
    });
  }

  void removeFromCart(CartItem item) {
    setState(() {
      cart.remove(item);
    });
  }

  void clearCart() {
    setState(() {
      cart.clear();
    });
  }

  Map<String, dynamic> calculateTotals() {
    int subtotal = 0;
    int totalCgst = 0;
    int totalSgst = 0;
    int total = 0;
    List<Map<String, dynamic>> items = [];
    for (var item in cart) {
      int price = item.product.price * item.quantity;
      int gst = item.product.gstPercent;
      int cgst = ((price * gst) / 200).round();
      int sgst = ((price * gst) / 200).round();
      int itemTotal = price + cgst + sgst;
      subtotal += price;
      totalCgst += cgst;
      totalSgst += sgst;
      total += itemTotal;
      items.add({
        'name': item.product.name,
        'qty': item.quantity,
        'price': price,
        'cgst': cgst,
        'sgst': sgst,
        'total': itemTotal,
      });
    }
    return {
      'subtotal': subtotal,
      'cgst': totalCgst,
      'sgst': totalSgst,
      'total': total,
      'items': items,
    };
  }

  void saveInvoice() {
    final totals = calculateTotals();
    setState(() {
      invoices.add({
        'date': DateTime.now(),
        ...totals,
      });
      clearCart();
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Invoice saved!'),
        backgroundColor: Colors.green,
        duration: Duration(seconds: 2),
      ),
    );
  }

  String formatMoney(int paise) {
    return '₹' + (paise / 100).toStringAsFixed(2);
  }

  Widget animatedGradientBg({required Widget child}) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, _) {
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.deepPurple,
                Colors.purpleAccent,
                Colors.orangeAccent,
                Colors.lightBlueAccent,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              stops: [0.0, _animation.value * 0.5 + 0.2, _animation.value * 0.8 + 0.1, 1.0],
            ),
          ),
          child: child,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final totals = calculateTotals();
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: animatedGradientBg(
        child: SafeArea(
          child: Column(
            children: [
              SizedBox(height: 10),
              Text(
                'GST Billing App',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  shadows: [Shadow(blurRadius: 8, color: Colors.black26)],
                ),
              ),
              SizedBox(height: 10),
              Expanded(
                child: Row(
                  children: [
                    // Product List
                    Expanded(
                      child: Card(
                        margin: EdgeInsets.all(12),
                        elevation: 8,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                        child: Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Products', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                              SizedBox(height: 8),
                              Expanded(
                                child: ListView.builder(
                                  itemCount: products.length,
                                  itemBuilder: (context, idx) {
                                    final p = products[idx];
                                    return AnimatedContainer(
                                      duration: Duration(milliseconds: 500 + idx * 100),
                                      curve: Curves.easeInOut,
                                      margin: EdgeInsets.symmetric(vertical: 6),
                                      decoration: BoxDecoration(
                                        color: Colors.primaries[idx % Colors.primaries.length].withOpacity(0.15),
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      child: ListTile(
                                        leading: CircleAvatar(
                                          backgroundColor: Colors.primaries[idx % Colors.primaries.length],
                                          child: Text(p.name[0], style: TextStyle(color: Colors.white)),
                                        ),
                                        title: Text(p.name, style: TextStyle(fontWeight: FontWeight.bold)),
                                        subtitle: Text('Price: ${formatMoney(p.price)} | GST: ${p.gstPercent}%'),
                                        trailing: IconButton(
                                          icon: Icon(Icons.add_shopping_cart, color: Colors.deepPurple),
                                          onPressed: () {
                                            addToCart(p);
                                            _controller.forward(from: 0);
                                          },
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    // Cart & Billing
                    Expanded(
                      child: Card(
                        margin: EdgeInsets.all(12),
                        elevation: 8,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                        child: Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Cart', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                              SizedBox(height: 8),
                              Expanded(
                                child: cart.isEmpty
                                    ? Center(child: Text('Cart is empty', style: TextStyle(color: Colors.grey)))
                                    : ListView.builder(
                                        itemCount: cart.length,
                                        itemBuilder: (context, idx) {
                                          final item = cart[idx];
                                          final p = item.product;
                                          int price = p.price * item.quantity;
                                          int cgst = ((price * p.gstPercent) / 200).round();
                                          int sgst = ((price * p.gstPercent) / 200).round();
                                          int itemTotal = price + cgst + sgst;
                                          return Dismissible(
                                            key: Key(p.name),
                                            direction: DismissDirection.endToStart,
                                            onDismissed: (_) => removeFromCart(item),
                                            background: Container(
                                              color: Colors.redAccent,
                                              alignment: Alignment.centerRight,
                                              padding: EdgeInsets.only(right: 20),
                                              child: Icon(Icons.delete, color: Colors.white),
                                            ),
                                            child: AnimatedContainer(
                                              duration: Duration(milliseconds: 400 + idx * 100),
                                              curve: Curves.easeInOut,
                                              margin: EdgeInsets.symmetric(vertical: 6),
                                              decoration: BoxDecoration(
                                                color: Colors.orangeAccent.withOpacity(0.12),
                                                borderRadius: BorderRadius.circular(16),
                                              ),
                                              child: ListTile(
                                                title: Text('${p.name} x${item.quantity}', style: TextStyle(fontWeight: FontWeight.bold)),
                                                subtitle: Text('CGST: ${formatMoney(cgst)}, SGST: ${formatMoney(sgst)}'),
                                                trailing: Column(
                                                  mainAxisAlignment: MainAxisAlignment.center,
                                                  children: [
                                                    Text(formatMoney(itemTotal), style: TextStyle(fontWeight: FontWeight.bold)),
                                                    Row(
                                                      mainAxisSize: MainAxisSize.min,
                                                      children: [
                                                        IconButton(
                                                          icon: Icon(Icons.remove_circle, color: Colors.redAccent),
                                                          onPressed: () {
                                                            setState(() {
                                                              if (item.quantity > 1) item.quantity--;
                                                            });
                                                          },
                                                        ),
                                                        IconButton(
                                                          icon: Icon(Icons.add_circle, color: Colors.green),
                                                          onPressed: () {
                                                            setState(() {
                                                              item.quantity++;
                                                            });
                                                          },
                                                        ),
                                                      ],
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                              ),
                              Divider(),
                              Text('Subtotal: ${formatMoney(totals['subtotal'])}', style: TextStyle(fontSize: 16)),
                              Text('CGST: ${formatMoney(totals['cgst'])}', style: TextStyle(fontSize: 16)),
                              Text('SGST: ${formatMoney(totals['sgst'])}', style: TextStyle(fontSize: 16)),
                              Text('Total: ${formatMoney(totals['total'])}', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                              SizedBox(height: 8),
                              Row(
                                children: [
                                  ElevatedButton.icon(
                                    icon: Icon(Icons.save),
                                    label: Text('Save Invoice'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.deepPurple,
                                    ),
                                    onPressed: cart.isEmpty ? null : saveInvoice,
                                  ),
                                  SizedBox(width: 12),
                                  OutlinedButton.icon(
                                    icon: Icon(Icons.clear),
                                    label: Text('Clear'),
                                    onPressed: cart.isEmpty ? null : clearCart,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // Invoice History
              AnimatedContainer(
                duration: Duration(milliseconds: 700),
                curve: Curves.easeInOut,
                margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.85),
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [BoxShadow(blurRadius: 8, color: Colors.black12)],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.history, color: Colors.deepPurple),
                        SizedBox(width: 8),
                        Text('Invoice History', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    SizedBox(height: 6),
                    invoices.isEmpty
                        ? Text('No invoices yet.', style: TextStyle(color: Colors.grey))
                        : SizedBox(
                            height: 80,
                            child: ListView.builder(
                              scrollDirection: Axis.horizontal,
                              itemCount: invoices.length,
                              itemBuilder: (context, idx) {
                                final inv = invoices[idx];
                                return Card(
                                  color: Colors.primaries[idx % Colors.primaries.length].withOpacity(0.2),
                                  margin: EdgeInsets.symmetric(horizontal: 8),
                                  child: Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text('Date: ${inv['date'].toString().substring(0, 16)}', style: TextStyle(fontWeight: FontWeight.bold)),
                                        Text('Total: ${formatMoney(inv['total'])}'),
                                        Text('Items: ${inv['items'].length}'),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
