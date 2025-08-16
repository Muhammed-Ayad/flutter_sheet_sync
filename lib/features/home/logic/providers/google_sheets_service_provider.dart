import 'package:flutter_google_sheets_back_end/core/services/http_client_provider.dart';
import 'package:flutter_google_sheets_back_end/features/home/logic/services/google_sheets_service.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

final googleSheetsServiceProvider = Provider<GoogleSheetsService>((ref) {
  final httpClient = ref.read(httpClientProvider);
  return GoogleSheetsService(httpClient: httpClient);
});
