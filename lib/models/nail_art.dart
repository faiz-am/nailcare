class NailArt {
  final String image;
  final String event;
  final String ecommerce;
  final List<String> shapes;

  NailArt({
    required this.image,
    required this.event,
    required this.ecommerce,
    required this.shapes,
  });

  Map<String, dynamic> toJson() {
    return {
      "image": image,
      "event": event,
      "ecommerce": ecommerce,
      "shapes": shapes,
    };
  }

  factory NailArt.fromJson(Map<String, dynamic> json) {
    return NailArt(
      image: json["image"],
      event: json["event"],
      ecommerce: json["ecommerce"],
      shapes: List<String>.from(json["shapes"]),
    );
  }
}
