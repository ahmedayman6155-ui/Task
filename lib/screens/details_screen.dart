import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/api_service.dart';
import '../providers/wishlist_provider.dart';

class DetailsScreen extends StatefulWidget {
  final int productId;
  DetailsScreen({required this.productId});
  @override
  _DetailsScreenState createState() => _DetailsScreenState();
}

class _DetailsScreenState extends State<DetailsScreen> {
  bool loading = true;
  dynamic product;
  String error = '';
  final api = ApiService();

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState((){ loading = true; error = ''; });
    try {
      product = await api.fetchProductById(widget.productId);
    } catch (e) {
      error = e.toString();
    } finally {
      setState(()=> loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final w = Provider.of<WishlistProvider>(context);
    return Scaffold(
      appBar: AppBar(
        title: Text('Details'),
        actions: [
          if (!loading && product != null)
            IconButton(
              icon: Icon(w.isSaved(product.id) ? Icons.favorite : Icons.favorite_border),
              onPressed: () => w.toggle(product.id),
            )
        ],
      ),
      body: loading ? Center(child: CircularProgressIndicator()) :
      error.isNotEmpty ? Center(child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [Text('Error'), ElevatedButton(onPressed: _load, child: Text('Retry'))],
      )) :
      SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: 250,
              child: PageView(
                children: (product.images as List).map<Widget>((img){
                  return Image.network(img, fit: BoxFit.cover);
                }).toList(),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(product.title, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  SizedBox(height: 6),
                  Text('\$${product.price}'),
                  SizedBox(height: 12),
                  Text(product.description),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}