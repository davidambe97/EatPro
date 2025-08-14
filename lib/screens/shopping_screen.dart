import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/shopping_item.dart';
import '../widgets/gradient_button.dart';

class ShoppingScreen extends StatefulWidget {
  final List<ShoppingItem> shoppingList;
  final Function(int) onItemToggled;
  final Function(ShoppingItem) onItemAdded;

  const ShoppingScreen({
    super.key,
    required this.shoppingList,
    required this.onItemToggled,
    required this.onItemAdded,
  });

  @override
  _ShoppingScreenState createState() => _ShoppingScreenState();
}

class _ShoppingScreenState extends State<ShoppingScreen> {
  String searchQuery = '';
  String selectedCategory = 'All';

  List<String> get categories {
    Set<String> cats = widget.shoppingList.map((item) => item.category).toSet();
    cats.add('All');
    return cats.toList()..sort();
  }

  List<ShoppingItem> get filteredList {
    return widget.shoppingList.where((item) {
      bool matchesSearch = item.item.toLowerCase().contains(searchQuery.toLowerCase());
      bool matchesCategory = selectedCategory == 'All' || item.category == selectedCategory;
      return matchesSearch && matchesCategory;
    }).toList();
  }

  Map<String, List<ShoppingItem>> get categorizedItems {
    Map<String, List<ShoppingItem>> categorized = {};
    for (var item in filteredList) {
      if (!categorized.containsKey(item.category)) {
        categorized[item.category] = [];
      }
      categorized[item.category]!.add(item);
    }
    return categorized;
  }

  double get completionProgress {
    if (widget.shoppingList.isEmpty) return 0.0;
    int completed = widget.shoppingList.where((item) => item.checked).length;
    return completed / widget.shoppingList.length;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            _buildProgressSection(),
            _buildSearchAndFilters(),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () async {
                  await Future.delayed(Duration(seconds: 1));
                },
                child: filteredList.isEmpty
                    ? _buildEmptyState()
                    : _buildShoppingList(),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddItemDialog,
        backgroundColor: Color(0xFF10B981),
        icon: Icon(Icons.add, color: Colors.white),
        label: Text(
          'Add Item',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color(0xFF10B981),
            Color(0xFF14B8A6),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Shopping List',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.shopping_cart,
                  color: Colors.white,
                  size: 20,
                ),
              ),
            ],
          ),
          SizedBox(height: 8),
          Text(
            '${widget.shoppingList.length} items total',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressSection() {
    int completedItems = widget.shoppingList.where((item) => item.checked).length;
    int totalItems = widget.shoppingList.length;

    return Padding(
      padding: EdgeInsets.all(16),
      child: Card(
        child: Padding(
          padding: EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Progress',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  Text(
                    '$completedItems/$totalItems',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF10B981),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 16),
              LinearProgressIndicator(
                value: completionProgress,
                backgroundColor: Colors.grey[200],
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF10B981)),
                minHeight: 8,
              ),
              SizedBox(height: 8),
              Text(
                '${(completionProgress * 100).toInt()}% complete',
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 14,
                ),
              ),
              if (completedItems > 0) ...[
                SizedBox(height: 12),
                Row(
                  children: [
                    Icon(Icons.check_circle, color: Color(0xFF10B981), size: 16),
                    SizedBox(width: 8),
                    Text(
                      '$completedItems items purchased',
                      style: TextStyle(
                        color: Color(0xFF10B981),
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSearchAndFilters() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          // Search bar
          TextField(
            onChanged: (query) {
              setState(() {
                searchQuery = query;
              });
            },
            decoration: InputDecoration(
              hintText: 'Search items...',
              prefixIcon: Icon(Icons.search, color: Colors.grey[600]),
              filled: true,
              fillColor: Colors.grey[100],
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
          ),
          SizedBox(height: 16),
          // Category filters
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: categories.map((category) => Padding(
                padding: EdgeInsets.only(right: 8),
                child: FilterChip(
                  label: Text(category),
                  selected: selectedCategory == category,
                  onSelected: (selected) {
                    setState(() {
                      selectedCategory = category;
                    });
                  },
                  selectedColor: Color(0xFF10B981).withOpacity(0.2),
                  checkmarkColor: Color(0xFF10B981),
                  labelStyle: TextStyle(
                    color: selectedCategory == category ? Color(0xFF10B981) : Colors.grey[700],
                    fontWeight: selectedCategory == category ? FontWeight.w600 : FontWeight.normal,
                  ),
                ),
              )).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShoppingList() {
    return ListView.builder(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: categorizedItems.length,
      itemBuilder: (context, index) {
        String category = categorizedItems.keys.elementAt(index);
        List<ShoppingItem> items = categorizedItems[category]!;
        
        return _buildCategorySection(category, items);
      },
    );
  }

  Widget _buildCategorySection(String category, List<ShoppingItem> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: 16),
        // Category header
        Container(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: _getCategoryColor(category).withOpacity(0.1),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                _getCategoryIcon(category),
                size: 16,
                color: _getCategoryColor(category),
              ),
              SizedBox(width: 8),
              Text(
                category,
                style: TextStyle(
                  color: _getCategoryColor(category),
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 12),
        // Items in category
        ...items.map((item) => _buildShoppingItem(item)),
      ],
    );
  }

  Widget _buildShoppingItem(ShoppingItem item) {
    int itemIndex = widget.shoppingList.indexOf(item);
    
    return AnimatedContainer(
      duration: Duration(milliseconds: 300),
      margin: EdgeInsets.only(bottom: 8),
      child: Card(
        child: CheckboxListTile(
          value: item.checked,
          onChanged: (bool? value) {
            HapticFeedback.lightImpact();
            widget.onItemToggled(itemIndex);
          },
          title: Text(
            item.item,
            style: TextStyle(
              decoration: item.checked ? TextDecoration.lineThrough : null,
              color: item.checked ? Colors.grey[600] : Colors.grey[800],
              fontWeight: FontWeight.w500,
            ),
          ),
          controlAffinity: ListTileControlAffinity.leading,
          activeColor: Color(0xFF10B981),
          checkColor: Colors.white,
          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          tileColor: item.checked ? Colors.grey[50] : null,
          secondary: item.checked
              ? Container(
                  padding: EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Color(0xFF10B981),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.check,
                    color: Colors.white,
                    size: 16,
                  ),
                )
              : null,
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color: Colors.grey[100],
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.shopping_cart_outlined,
              size: 60,
              color: Colors.grey[400],
            ),
          ),
          SizedBox(height: 24),
          Text(
            'Shopping list is empty',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              color: Colors.grey[600],
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Add items to get started with your shopping',
            style: TextStyle(
              color: Colors.grey[500],
              fontSize: 16,
            ),
          ),
          SizedBox(height: 24),
          GradientButton(
            text: 'Add Your First Item',
            onPressed: _showAddItemDialog,
            gradientColors: [Color(0xFF10B981), Color(0xFF14B8A6)],
            icon: Icons.add,
          ),
        ],
      ),
    );
  }

  Color _getCategoryColor(String category) {
    switch (category) {
      case 'Protein':
        return Color(0xFFF97316);
      case 'Dairy':
        return Color(0xFF3B82F6);
      case 'Grains':
        return Color(0xFF8B5CF6);
      case 'Vegetables':
        return Color(0xFF10B981);
      case 'Fruits':
        return Color(0xFFEC4899);
      case 'Supplements':
        return Color(0xFFF59E0B);
      case 'Snacks':
        return Color(0xFF6B7280);
      case 'Sweeteners':
        return Color(0xFF14B8A6);
      default:
        return Color(0xFF6B7280);
    }
  }

  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'Protein':
        return Icons.fitness_center;
      case 'Dairy':
        return Icons.local_drink;
      case 'Grains':
        return Icons.grain;
      case 'Vegetables':
        return Icons.eco;
      case 'Fruits':
        return Icons.apple;
      case 'Supplements':
        return Icons.medication;
      case 'Snacks':
        return Icons.cake;
      case 'Sweeteners':
        return Icons.cake_outlined;
      default:
        return Icons.shopping_basket;
    }
  }

  void _showAddItemDialog() {
    HapticFeedback.lightImpact();
    
    final _formKey = GlobalKey<FormState>();
    final _itemController = TextEditingController();
    String _selectedCategory = 'Protein';
    
    final List<String> availableCategories = [
      'Protein',
      'Dairy',
      'Grains',
      'Vegetables',
      'Fruits',
      'Supplements',
      'Snacks',
      'Sweeteners',
      'Beverages',
      'Condiments',
      'Other',
    ];

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.add_shopping_cart, color: Color(0xFF10B981)),
            SizedBox(width: 8),
            Text('Add Shopping Item'),
          ],
        ),
        content: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Item Name
              TextFormField(
                controller: _itemController,
                decoration: InputDecoration(
                  labelText: 'Item Name *',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  prefixIcon: Icon(Icons.shopping_basket),
                  hintText: 'e.g., Chicken breast (2kg)',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter an item name';
                  }
                  return null;
                },
              ),
              SizedBox(height: 16),
              
              // Category Selection
              Text('Category:', style: TextStyle(fontWeight: FontWeight.w600)),
              SizedBox(height: 8),
              Container(
                width: double.infinity,
                child: DropdownButtonFormField<String>(
                  value: _selectedCategory,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    prefixIcon: Icon(Icons.category),
                  ),
                  items: availableCategories.map((category) {
                    return DropdownMenuItem(
                      value: category,
                      child: Row(
                        children: [
                          Icon(
                            _getCategoryIcon(category),
                            color: _getCategoryColor(category),
                            size: 20,
                          ),
                          SizedBox(width: 8),
                          Text(category),
                        ],
                      ),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      _selectedCategory = value;
                    }
                  },
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (_formKey.currentState!.validate()) {
                // Create new shopping item
                final newItem = ShoppingItem(
                  item: _itemController.text.trim(),
                  category: _selectedCategory,
                  checked: false,
                );
                
                // Add item to list
                widget.onItemAdded(newItem);
                
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('${newItem.item} added to shopping list!'),
                    backgroundColor: Color(0xFF10B981),
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Color(0xFF10B981),
              foregroundColor: Colors.white,
            ),
            child: Text('Add Item'),
          ),
        ],
      ),
    );
  }
}
