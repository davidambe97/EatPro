class ShoppingItem {
  final String item;
  bool checked;
  final String category;
  
  ShoppingItem({
    required this.item,
    this.checked = false,
    required this.category,
  });

  ShoppingItem copyWith({
    String? item,
    bool? checked,
    String? category,
  }) {
    return ShoppingItem(
      item: item ?? this.item,
      checked: checked ?? this.checked,
      category: category ?? this.category,
    );
  }
}
