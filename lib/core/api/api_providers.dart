import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'dio_client.dart';

/// Single shared Dio client for the app.
final dioClientProvider = Provider<DioClient>((ref) => DioClient.create());
