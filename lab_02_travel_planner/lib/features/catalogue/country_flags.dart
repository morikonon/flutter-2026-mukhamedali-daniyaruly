import '../../core/api/json_read.dart';

class CountryFlags {
  const CountryFlags({required this.png, this.alt});

  final String png;
  final String? alt;

  factory CountryFlags.fromJson(Map<String, dynamic> json) => CountryFlags(
    png: json.read<String>('png'),
    alt: json.read<String?>('alt'),
  );

  Map<String, dynamic> toJson() => {'png': png, 'alt': alt};

  CountryFlags copyWith({String? png, String? alt}) =>
      CountryFlags(png: png ?? this.png, alt: alt ?? this.alt);
}
