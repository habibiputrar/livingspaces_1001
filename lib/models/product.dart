class Product {
  const Product({
    required this.id,
    required this.title,
    required this.description,
    required this.thumbnail,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final title = json['title'];
    final description = json['description'];
    final thumbnail = json['thumbnail'];
    if (id is! int ||
        title is! String ||
        description is! String ||
        thumbnail is! String) {
      throw const FormatException('Data produk tidak lengkap.');
    }
    return Product(
      id: id,
      title: title,
      description: description,
      thumbnail: thumbnail,
    );
  }

  final int id;
  final String title;
  final String description;
  final String thumbnail;
}
