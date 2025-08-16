import 'package:hooks_riverpod/hooks_riverpod.dart';

import 'dio_http_client.dart';
import 'http_client_interface.dart';

final httpClientProvider = Provider<HttpClientInterface>((ref) {
  return DioHttpClient();
});
