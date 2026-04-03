import 'dart:convert';

class DefaultExtraCodec extends Codec<Object?, Object?> {
  const DefaultExtraCodec();

  @override
  Converter<Object?, Object?> get decoder => const _DefaultExtraCodecConverter();

  @override
  Converter<Object?, Object?> get encoder => const _DefaultExtraCodecConverter();
}

class _DefaultExtraCodecConverter extends Converter<Object?, Object?> {
  const _DefaultExtraCodecConverter();

  @override
  Object? convert(Object? input) => input;
}
