class ServiceNode {
  final String id;
  final String name;
  final bool isCustom;
  final List<CategoryNode> categories;
  final List<SubCategoryNode> directSubCategories;

  ServiceNode({
    required this.id,
    required this.name,
    this.isCustom = false,
    this.categories = const [],
    this.directSubCategories = const [],
  });

  factory ServiceNode.fromJson(Map<String, dynamic> json) {
    try {
      return ServiceNode(
        id: json['id'] ?? '',
        name: json['name'] ?? 'Unknown Service',
        isCustom: json['is_custom'] ?? false,
        categories: (json['categories'] as List?)?.map((e) => CategoryNode.fromJson(e)).toList() ?? [],
        directSubCategories: (json['direct_sub_categories'] as List?)?.map((e) => SubCategoryNode.fromJson(e)).toList() ?? [],
      );
    } catch (e) {
      print('ERROR parsing ServiceNode: $e');
      return ServiceNode(id: 'error', name: 'Parsing Error');
    }
  }
}

class CategoryNode {
  final String id;
  final String title;
  final List<SubCategoryNode> subCategories;

  CategoryNode({required this.id, required this.title, this.subCategories = const []});

  factory CategoryNode.fromJson(Map<String, dynamic> json) {
    try {
      return CategoryNode(
        id: json['id'] ?? '',
        title: json['title'] ?? 'Unknown Category',
        subCategories: (json['sub_categories'] as List?)?.map((e) => SubCategoryNode.fromJson(e)).toList() ?? [],
      );
    } catch (e) {
      print('ERROR parsing CategoryNode: $e');
      return CategoryNode(id: 'error', title: 'Parsing Error');
    }
  }
}

class SubCategoryNode {
  final String id;
  final String title;
  final String? description;
  final double price;
  final String gender;
  final List<CustomisableGroup> customisables;

  SubCategoryNode({
    required this.id,
    required this.title,
    this.description,
    required this.price,
    required this.gender,
    this.customisables = const [],
  });

  factory SubCategoryNode.fromJson(Map<String, dynamic> json) {
    try {
      return SubCategoryNode(
        id: json['id'] ?? '',
        title: json['title'] ?? 'Unknown Sub-Category',
        description: json['description'],
        price: double.tryParse(json['price']?.toString() ?? '0') ?? 0.0,
        gender: json['gender'] ?? 'both',
        customisables: (json['customisables'] as List?)?.map((e) => CustomisableGroup.fromJson(e)).toList() ?? [],
      );
    } catch (e) {
      print('ERROR parsing SubCategoryNode: $e');
      return SubCategoryNode(id: 'error', title: 'Parsing Error', price: 0, gender: 'both');
    }
  }
}

class CustomisableGroup {
  final String id;
  final String shortTitle;
  final List<CustomisableItem> items;

  CustomisableGroup({
    required this.id,
    required this.shortTitle,
    this.items = const [],
  });

  factory CustomisableGroup.fromJson(Map<String, dynamic> json) {
    return CustomisableGroup(
      id: json['id'],
      shortTitle: json['short_title'],
      items: (json['items'] as List?)?.map((e) => CustomisableItem.fromJson(e)).toList() ?? [],
    );
  }
}

class CustomisableItem {
  final String id;
  final String itemName;
  final double startingPrice;

  CustomisableItem({
    required this.id,
    required this.itemName,
    required this.startingPrice,
  });

  factory CustomisableItem.fromJson(Map<String, dynamic> json) {
    return CustomisableItem(
      id: json['id'],
      itemName: json['item_name'],
      startingPrice: double.tryParse(json['starting_price'].toString()) ?? 0.0,
    );
  }
}
