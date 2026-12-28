import 'package:flutter_dotenv/flutter_dotenv.dart';

class Config {
  // ignore: non_constant_identifier_names, constant_identifier_names
  static final BaseApiString = "${dotenv.env["BASE_API"]}/api/v1";
  // ignore: non_constant_identifier_names, constant_identifier_names
  static final BaseApiStringOrigin = dotenv.env["BASE_API"];
}
