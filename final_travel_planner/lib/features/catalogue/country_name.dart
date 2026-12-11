// В API имя приходит двумя строками: "name" (по-английски) и "nativeName" (на языке страны).
class CountryName {
  const CountryName({required this.common, required this.native});

  final String common;
  final String native;

  CountryName copyWith({String? common, String? native}) =>
      CountryName(common: common ?? this.common, native: native ?? this.native);
}
