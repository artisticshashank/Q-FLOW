
class Category {
  final int categoryId;
  final String name;
  final String iconName; // Storing the name of the icon, e.g., 'restaurant'
  final String subtitle;
  final int organizationCount;

  Category({
    required this.categoryId,
    required this.name,
    required this.iconName,
    required this.subtitle,
    required this.organizationCount,
  });

  factory Category.fromMap(Map<String, dynamic> map) {
    return Category(
      categoryId: map['categoryId'] ?? 0,
      name: map['name'] ?? '',
      iconName: map['iconName'] ?? 'storefront',
      subtitle: map['subtitle'] ?? 'Book a slot',
      organizationCount: map['organizationCount'] ?? 0,
    );
  }
}