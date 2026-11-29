import 'package:shiftly/core/serialization/api_model_parser.dart';

String fixedShiftDateOnly(Map<String, Object?> json, String key) =>
    ApiModelParser.dateKey(json, key);

String fixedShiftOperationalDate(Map<String, Object?> json, String key) =>
    ApiModelParser.dateKey(json, key, allowTimestamp: true);
