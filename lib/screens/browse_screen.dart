import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/product_provider.dart';
import '../providers/wishlist_provider.dart';
import 'details_screen.dart';

class BrowseScreen extends StatefulWidget {
  @override
  _BrowseScreenState createState() => _BrowseScreenState();
}

class _BrowseScreenState extends State<BrowseScreen> {
  final ScrollController _sc = ScrollController();

  @override
  void initState() {
    super.initState();
    final p = Provider.of<ProductProvider>(context, listen: false);
    p.loadInitial();
    _sc.addListener(() {
      // simple infinite: if near bottom, load more by reapplying (API is small)
      if (_sc.position.pixels > _sc.position.maxScrollExtent - 200) {
        // here API returns full list, so do nothing heavy - keep simple
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = Provider.of<ProductProvider>(context);
    final w = Provider.of<WishlistProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('Browse'),
        actions: [
          IconButton(
            icon: Icon(Icons.favorite),
            onPressed: () {
              // open simple wishlist screen later (or reuse search with filter)
              Navigator.push(context, MaterialPageRoute(builder: (_) => WishlistScreen()));
            },
          )
        ],
      ),
      body: Column(
        children: [
          _buildSearchRow(p),
          Expanded(
            child: RefreshIndicator(
              onRefresh: p.refresh,
              child: Builder(builder: (_) {
                if (p.loading) return Center(child: CircularProgressIndicator());
                if (p.error.isNotEmpty) {
                  return ListView(
                    children: [
                      SizedBox(height: 50),
                      Center(child: Text('Error: ${p.error}')),
                      Center(child: ElevatedButton(onPressed: p.loadInitial, child: Text('Retry'))),
                    ],
                  );
                }
                if (p.products.isEmpty) return ListView(children: [Center(child: Text('Empty'))]);
                return ListView.builder(
                  controller: _sc,
                  itemCount: p.products.length,
                  itemBuilder: (ctx, i) {
                    final prod = p.products[i];
                    final saved = w.isSaved(prod.id);
                    return ListTile(
                      leading: Image.network(prod.image, width: 60, height: 60, fit: BoxFit.cover),
                      title: Text(prod.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                      subtitle: Text('\$${prod.price.toString()}'),
                      trailing: IconButton(
                        icon: Icon(saved ? Icons.favorite : Icons.favorite_border, color: saved ? Colors.red : null),
                        onPressed: () => w.toggle(prod.id),
                      ),
                      onTap: () {
                        Navigator.push(context, MaterialPageRoute(builder: (_) => DetailsScreen(productId: prod.id)));
                      },
                    );
                  },
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchRow(ProductProvider p) {
    final catController = TextEditingController(text: p.category ?? '');
    return Padding(
      padding: EdgeInsets.all(8),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              decoration: InputDecoration(hintText: 'Search...'),
              onChanged: p.setSearch,
            ),
          ),
          SizedBox(width: 8),
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'All') p.setCategory(null);
              else p.setCategory(value);
            },
            itemBuilder: (_) => [
              PopupMenuItem(child: Text('All'), value: 'All'),
              PopupMenuItem(child: Text('electronics'), value: 'electronics'),
              PopupMenuItem(child: Text('jewelery'), value: 'jewelery'),
              PopupMenuItem(child: Text("men's clothing"), value: "men's clothing"),
              PopupMenuItem(child: Text("women's clothing"), value: "women's clothing"),
            ],
            icon: Icon(Icons.filter_list),
          )
        ],
      ),
    );
  }
}

class WishlistScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final w = Provider.of<WishlistProvider>(context);
    final p = Provider.of<ProductProvider>(context);
    final saved = p.products.where((prod) => w.isSaved(prod.id)).toList();
    return Scaffold(
      appBar: AppBar(title: Text('My Wishlist')),
      body: saved.isEmpty ? Center(child: Text('No items saved')) :
        ListView.builder(
          itemCount: saved.length,
          itemBuilder: (_,i){
            final prod = saved[i];
            return ListTile(
              title: Text(prod.title),
              subtitle: Text('\$${prod.price}'),
            );
          }
        ),
    );
  }
}