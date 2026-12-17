/// Serialización temporal única: UTC e ISO-8601 con seis decimales fijos.
///
/// La precisión fija permite comparar/ordenar los TEXT en SQLite de forma
/// lexicográfica sin que los valores sin fracción se ordenen mal frente a
/// valores con milisegundos o microsegundos.
abstract final class DateTimeCodec {
  static String toUtcIso(DateTime value) {
    final date = value.toUtc();
    String two(int value) => value.toString().padLeft(2, '0');
    final micros = date.millisecond * 1000 + date.microsecond;
    return '${date.year.toString().padLeft(4, '0')}-${two(date.month)}-'
        '${two(date.day)}T${two(date.hour)}:${two(date.minute)}:'
        '${two(date.second)}.${micros.toString().padLeft(6, '0')}Z';
  }

  static DateTime fromUtcIso(String value) => DateTime.parse(value).toUtc();
}
