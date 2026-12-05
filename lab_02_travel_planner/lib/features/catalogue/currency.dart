import '../../core/api/json_read.dart';

// В API валюты — это словарь {"EUR": {"name": "Euro", "symbol": "€"}}; код берём из ключа.
class Currency {
  const Currency({required this.code, required this.name, this.symbol});

  final String code;
  final String name;
  final String? symbol;

  factory Currency.fromJson(String code, Map<String, dynamic> json) => Currency(
    code: code,
    name: json.read<String>('name'),
    symbol: json.read<String?>('symbol'),
  );

  Map<String, dynamic> toJson() => {'name': name, 'symbol': symbol};

  String get label =>
      symbol == null ? '$name ($code)' : '$name ($symbol, $code)';

  Currency copyWith({String? code, String? name, String? symbol}) => Currency(
    code: code ?? this.code,
    name: name ?? this.name,
    symbol: symbol ?? this.symbol,
  );
}
