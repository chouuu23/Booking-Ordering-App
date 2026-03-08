

class BannerModel {
  final int id;
  final String image;

  BannerModel({
    required this.id,
    required this.image,
  });

  factory BannerModel.fromJson(Map<String, dynamic> json) {
    final rawImage = json['image'] ?? '';

    return BannerModel(
      id: json['id'],
      image: rawImage.startsWith('http')
          ? rawImage
          : 'https://lychou19.pythonanywhere.com/static/banners/$rawImage',
    );
  }
}
