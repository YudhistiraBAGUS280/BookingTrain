import 'api_client.dart';
import 'auth_api.dart';
import 'customer_api.dart';
import 'employee_api.dart';
import 'purchase_api.dart';
import 'schedule_api.dart';
import 'token_storage.dart';
import 'train_api.dart';

const String apiBaseUrl = 'https://ukk-p1.smktelkom-mlg.sch.id/api';

const String apiKey = 'ee1c0866e5109d724f48d16b9ca4c8f04404bf69';
const String apiKeyHeaderName = 'APP-KEY';

final ApiClient apiClient = ApiClient(
  baseUrl: apiBaseUrl,
  defaultHeaders: apiKey.isEmpty ? const {} : {apiKeyHeaderName: apiKey},
  authTokenProvider: TokenStorage.readToken,
);

final AuthApi authApi = AuthApi(apiClient);

final CustomerApi customerApi = CustomerApi(apiClient);

final EmployeeApi employeeApi = EmployeeApi(apiClient);

final ScheduleApi scheduleApi = ScheduleApi(apiClient);

final TrainApi trainApi = TrainApi(apiClient);

final PurchaseApi purchaseApi = PurchaseApi(apiClient);
