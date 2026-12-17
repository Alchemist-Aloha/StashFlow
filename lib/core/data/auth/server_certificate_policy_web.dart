import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../features/setup/domain/models/server_profile.dart';

void configureServerCertificates(Dio dio, ServerProfile? profile) {}

void installServerCertificatePolicy(SharedPreferencesWithCache preferences) {}
