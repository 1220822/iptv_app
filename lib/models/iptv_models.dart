class IptvCategory {
  final String id;
  final String name;

  IptvCategory({required this.id, required this.name});

  factory IptvCategory.fromJson(Map<String, dynamic> json) {
    return IptvCategory(
      id: json['category_id'].toString(),
      name: json['category_name'].toString(),
    );
  }
}

class IptvChannel {
  final String id;
  final String name;
  final String? logo;
  final String? streamId;
  final String? categoryId;

  IptvChannel({
    required this.id,
    required this.name,
    this.logo,
    this.streamId,
    this.categoryId,
  });

  factory IptvChannel.fromJson(Map<String, dynamic> json) {
    return IptvChannel(
      id: json['num']?.toString() ?? json['stream_id'].toString(),
      name: json['name'].toString(),
      logo: json['stream_icon']?.toString(),
      streamId: json['stream_id'].toString(),
      categoryId: json['category_id'].toString(),
    );
  }
}
