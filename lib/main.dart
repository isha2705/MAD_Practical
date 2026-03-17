import 'package:flutter/material.dart';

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
      home: MainNavPage(),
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

class MainNavPage extends StatefulWidget {
  @override
  State<MainNavPage> createState() => _MainNavPageState();
}

class _MainNavPageState extends State<MainNavPage> {
  int _selectedIndex = 0;
  final List<Product> products = [];
  final List<CartItem> cart = [];
  final List<Map<String, dynamic>> invoices = [];

  void _onNavTapped(int idx) {
    setState(() => _selectedIndex = idx);
  }

  void addProduct(Product p) {
    setState(() => products.add(p));
  }

  void addToCart(Product p) {
    setState(() {
      final idx = cart.indexWhere((item) => item.product.name == p.name);
      if (idx >= 0) {
        cart[idx].quantity++;
      } else {
        cart.add(CartItem(product: p));
      }
    });
  }

  void removeFromCart(CartItem item) {
    setState(() => cart.remove(item));
  }

  void clearCart() {
    setState(() => cart.clear());
  }

  Map<String, dynamic> calculateTotals() {
    int subtotal = 0, totalCgst = 0, totalSgst = 0, total = 0;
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

  @override
  Widget build(BuildContext context) {
    final pages = [
      ProductsPage(products: products, onAdd: addProduct),
      CartPage(
        products: products,
        cart: cart,
        onAddToCart: addToCart,
        onRemove: removeFromCart,
        onClear: clearCart,
        onSave: saveInvoice,
        formatMoney: formatMoney,
        calculateTotals: calculateTotals,
      ),
      InvoicesPage(invoices: invoices, formatMoney: formatMoney),
    ];
    return Scaffold(
      body: pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onNavTapped,
        selectedItemColor: Colors.deepPurple,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.add_box), label: 'Products'),
          BottomNavigationBarItem(icon: Icon(Icons.shopping_cart), label: 'Billing'),
          BottomNavigationBarItem(icon: Icon(Icons.receipt_long), label: 'Invoices'),
        ],
      ),
    );
  }
}

class ProductsPage extends StatefulWidget {
  final List<Product> products;
  final void Function(Product) onAdd;
  ProductsPage({required this.products, required this.onAdd});
  @override
  State<ProductsPage> createState() => _ProductsPageState();
}

class _ProductsPageState extends State<ProductsPage> {
  final _formKey = GlobalKey<FormState>();
  String name = '';
  String price = '';
  int gst = 5;
  final gstOptions = [5, 12, 18, 28];

  void _submit() {
    if (_formKey.currentState!.validate()) {
      widget.onAdd(Product(
        name: name,
        price: ((double.tryParse(price) ?? 0) * 100).toInt(), // Fix: multiply by 100 after parsing
        gstPercent: gst,
      ));
      setState(() {
        name = '';
        price = '';
        gst = 5;
      });
      FocusScope.of(context).unfocus();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Product added!'), backgroundColor: Colors.deepPurple),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.deepPurple, Colors.purpleAccent, Colors.orangeAccent],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: SafeArea(
        child: Column(
          children: [
            SizedBox(height: 16),
            Text('Add Product', style: TextStyle(fontSize: 28, color: Colors.white, fontWeight: FontWeight.bold)),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                elevation: 8,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        TextFormField(
                          decoration: InputDecoration(labelText: 'Product Name'),
                          onChanged: (v) => setState(() => name = v),
                          validator: (v) => v == null || v.isEmpty ? 'Enter name' : null,
                          initialValue: name,
                        ),
                        TextFormField(
                          decoration: InputDecoration(labelText: 'Price (₹)'),
                          keyboardType: TextInputType.number,
                          onChanged: (v) => setState(() => price = v),
                          validator: (v) => v == null || v.isEmpty ? 'Enter price' : null,
                          initialValue: price,
                        ),
                        DropdownButtonFormField<int>(
                          value: gst,
                          items: [for (var g in gstOptions) DropdownMenuItem(value: g, child: Text('$g% GST'))],
                          onChanged: (v) => setState(() => gst = v ?? 5),
                          decoration: InputDecoration(labelText: 'GST %'),
                        ),
                        SizedBox(height: 12),
                        ElevatedButton.icon(
                          icon: Icon(Icons.add),
                          label: Text('Add Product'),
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.deepPurple),
                          onPressed: _submit,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Divider(color: Colors.white70),
            Text('Product List', style: TextStyle(fontSize: 20, color: Colors.white)),
            Expanded(
              child: widget.products.isEmpty
                  ? Center(child: Text('No products yet.', style: TextStyle(color: Colors.white70)))
                  : ListView.builder(
                      itemCount: widget.products.length,
                      itemBuilder: (context, idx) {
                        final p = widget.products[idx];
                        return AnimatedContainer(
                          duration: Duration(milliseconds: 400 + idx * 80),
                          curve: Curves.easeInOut,
                          margin: EdgeInsets.symmetric(vertical: 6, horizontal: 16),
                          decoration: BoxDecoration(
                            color: Colors.primaries[idx % Colors.primaries.length].withOpacity(0.18),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: Colors.primaries[idx % Colors.primaries.length],
                              child: Text(p.name[0], style: TextStyle(color: Colors.white)),
                            ),
                            title: Text(p.name, style: TextStyle(fontWeight: FontWeight.bold)),
                            subtitle: Text('₹${(p.price / 100).toStringAsFixed(2)} | GST: ${p.gstPercent}%'),
                          ),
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

class CartPage extends StatelessWidget {
  final List<Product> products;
  final List<CartItem> cart;
  final void Function(Product) onAddToCart;
  final void Function(CartItem) onRemove;
  final void Function() onClear;
  final void Function() onSave;
  final String Function(int) formatMoney;
  final Map<String, dynamic> Function() calculateTotals;
  CartPage({required this.products, required this.cart, required this.onAddToCart, required this.onRemove, required this.onClear, required this.onSave, required this.formatMoney, required this.calculateTotals});

  @override
  Widget build(BuildContext context) {
    final totals = calculateTotals();
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.orangeAccent, Colors.purpleAccent, Colors.lightBlueAccent],
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ),
      ),
      child: SafeArea(
        child: Column(
          children: [
            SizedBox(height: 16),
            Text('Billing', style: TextStyle(fontSize: 28, color: Colors.white, fontWeight: FontWeight.bold)),
            SizedBox(height: 10),
            Text('Tap a product to add to cart', style: TextStyle(color: Colors.white70)),
            SizedBox(
              height: 120, // Increased height to prevent overflow
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: products.length,
                itemBuilder: (context, idx) {
                  final p = products[idx];
                  return GestureDetector(
                    onTap: () => onAddToCart(p),
                    child: AnimatedContainer(
                      duration: Duration(milliseconds: 400 + idx * 80),
                      curve: Curves.easeInOut,
                      margin: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                      padding: EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.primaries[idx % Colors.primaries.length].withOpacity(0.22),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [BoxShadow(blurRadius: 4, color: Colors.black12)],
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.add_box, color: Colors.deepPurple, size: 32),
                          SizedBox(height: 4),
                          Text(p.name, style: TextStyle(fontWeight: FontWeight.bold, color: Colors.deepPurple)),
                          Text('₹${(p.price / 100).toStringAsFixed(2)}', style: TextStyle(color: Colors.black87)),
                          Text('${p.gstPercent}% GST', style: TextStyle(color: Colors.black54, fontSize: 12)),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            Divider(color: Colors.white70),
            Text('Cart', style: TextStyle(fontSize: 20, color: Colors.white)),
            Expanded(
              child: cart.isEmpty
                  ? Center(child: Text('Cart is empty', style: TextStyle(color: Colors.white70)))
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
                          onDismissed: (_) => onRemove(item),
                          background: Container(
                            color: Colors.redAccent,
                            alignment: Alignment.centerRight,
                            padding: EdgeInsets.only(right: 20),
                            child: Icon(Icons.delete, color: Colors.white),
                          ),
                          child: AnimatedContainer(
                            duration: Duration(milliseconds: 400 + idx * 80),
                            curve: Curves.easeInOut,
                            margin: EdgeInsets.symmetric(vertical: 6, horizontal: 16),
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
                                          if (item.quantity > 1) {
                                            item.quantity--;
                                            (context as Element).markNeedsBuild();
                                          }
                                        },
                                      ),
                                      IconButton(
                                        icon: Icon(Icons.add_circle, color: Colors.green),
                                        onPressed: () {
                                          item.quantity++;
                                          (context as Element).markNeedsBuild();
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
            Divider(color: Colors.white70),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Subtotal: ${formatMoney(totals['subtotal'])}', style: TextStyle(fontSize: 16, color: Colors.white)),
                  Text('CGST: ${formatMoney(totals['cgst'])}', style: TextStyle(fontSize: 16, color: Colors.white)),
                  Text('SGST: ${formatMoney(totals['sgst'])}', style: TextStyle(fontSize: 16, color: Colors.white)),
                  Text('Total: ${formatMoney(totals['total'])}', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                ],
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton.icon(
                  icon: Icon(Icons.save),
                  label: Text('Save Invoice'),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.deepPurple),
                  onPressed: cart.isEmpty ? null : onSave,
                ),
                SizedBox(width: 12),
                OutlinedButton.icon(
                  icon: Icon(Icons.clear),
                  label: Text('Clear'),
                  onPressed: cart.isEmpty ? null : onClear,
                ),
              ],
            ),
            SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class InvoicesPage extends StatelessWidget {
  final List<Map<String, dynamic>> invoices;
  final String Function(int) formatMoney;
  InvoicesPage({required this.invoices, required this.formatMoney});
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.lightBlueAccent, Colors.deepPurple, Colors.orangeAccent],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: SafeArea(
        child: Column(
          children: [
            SizedBox(height: 16),
            Text('Invoices', style: TextStyle(fontSize: 28, color: Colors.white, fontWeight: FontWeight.bold)),
            Divider(color: Colors.white70),
            Expanded(
              child: invoices.isEmpty
                  ? Center(child: Text('No invoices yet.', style: TextStyle(color: Colors.white70)))
                  : ListView.builder(
                      itemCount: invoices.length,
                      itemBuilder: (context, idx) {
                        final inv = invoices[idx];
                        return Card(
                          color: Colors.primaries[idx % Colors.primaries.length].withOpacity(0.18),
                          margin: EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                          child: Padding(
                            padding: const EdgeInsets.all(12.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Date: ${inv['date'].toString().substring(0, 16)}', style: TextStyle(fontWeight: FontWeight.bold)),
                                Divider(),
                                ...List.generate(inv['items'].length, (i) {
                                  final it = inv['items'][i];
                                  return Padding(
                                    padding: const EdgeInsets.symmetric(vertical: 2.0),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text('${it['name']} x${it['qty']}', style: TextStyle(fontWeight: FontWeight.bold)),
                                        Row(
                                          children: [
                                            Text('Base: ', style: TextStyle(fontSize: 12)),
                                            Text(formatMoney(it['price']), style: TextStyle(fontSize: 12)),
                                            SizedBox(width: 8),
                                            Text('CGST: ', style: TextStyle(fontSize: 12)),
                                            Text(formatMoney(it['cgst']), style: TextStyle(fontSize: 12)),
                                            SizedBox(width: 8),
                                            Text('SGST: ', style: TextStyle(fontSize: 12)),
                                            Text(formatMoney(it['sgst']), style: TextStyle(fontSize: 12)),
                                            SizedBox(width: 8),
                                            Text('Total: ', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                                            Text(formatMoney(it['total']), style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                                          ],
                                        ),
                                      ],
                                    ),
                                  );
                                }),
                                Divider(),
                                Text('Subtotal: ${formatMoney(inv['subtotal'])}', style: TextStyle(fontSize: 14)),
                                Text('CGST: ${formatMoney(inv['cgst'])}', style: TextStyle(fontSize: 14)),
                                Text('SGST: ${formatMoney(inv['sgst'])}', style: TextStyle(fontSize: 14)),
                                Text('Total: ${formatMoney(inv['total'])}', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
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
    );
  }
}
