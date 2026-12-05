import '../../core/api/json_read.dart';

// Вложенный объект "name": {"common": ..., "official": ...} — свой fromJson (R13).
class CountryName {
  const CountryName({required this.common, required this.official});

  final String common;
  final String official;

  factory CountryName.fromJson(Map<String, dynamic> json) => CountryName(
    common: json.read<String>('common'),
    official: json.read<String>('official'),
  );

  Map<String, dynamic> toJson() => {'common': common, 'official': official};

  CountryName copyWith({String? common, String? official}) => CountryName(
    common: common ?? this.common,
    official: official ?? this.official,
  );
}
