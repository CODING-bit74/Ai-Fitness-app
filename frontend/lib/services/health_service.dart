import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:health/health.dart';
import 'package:permission_handler/permission_handler.dart';

class HealthService {
  static final Health _health = Health();
  static bool _hasPermissionsCache = false;

  // Define the types of data we want to read
  static final List<HealthDataType> _dataTypes = [
    HealthDataType.STEPS,
    HealthDataType.ACTIVE_ENERGY_BURNED,
    HealthDataType.HEART_RATE,
  ];

  static Future<bool> requestPermissions() async {
    if (_hasPermissionsCache) {
      debugPrint("HealthService: Using cached permissions");
      return true;
    }

    debugPrint("HealthService: Requesting permissions...");
    // Configure Health package at the very beginning
    _health.configure();

    bool? hasPermissions;
    try {
      hasPermissions = await _health.hasPermissions(_dataTypes);
      debugPrint(
        "HealthService: hasPermissions check returned: $hasPermissions",
      );
    } catch (e) {
      debugPrint("HealthService: Error checking hasPermissions: $e");
    }

    // Specifically handle Activity Recognition on Android first
    if (Platform.isAndroid) {
      debugPrint("HealthService: Requesting Android Activity Recognition...");
      final status = await Permission.activityRecognition.request();
      debugPrint("HealthService: Activity Recognition status: $status");
      if (!status.isGranted) {
        return false;
      }
    }

    if (hasPermissions != true) {
      debugPrint("HealthService: Requesting authorization from native OS...");
      try {
        hasPermissions = await _health.requestAuthorization(_dataTypes);
        debugPrint(
          "HealthService: Native authorization result: $hasPermissions",
        );
      } catch (e) {
        debugPrint("HealthService: Exception in requestAuthorization: $e");
        return false;
      }
    }

    debugPrint("HealthService: Final permission status: $hasPermissions");
    _hasPermissionsCache = hasPermissions ?? false;
    return _hasPermissionsCache;
  }

  static Future<Map<String, dynamic>> fetchDailyStats() async {
    final now = DateTime.now();
    final midnight = DateTime(now.year, now.month, now.day);

    Map<String, dynamic> stats = {'steps': 0, 'calories': 0, 'heart_rate': 0};

    try {
      // 1. Fetch Steps
      int? steps = await _health.getTotalStepsInInterval(midnight, now);
      stats['steps'] = steps ?? 0;
      debugPrint("HealthService: Fetched steps: ${stats['steps']}");

      // 2. Fetch all health data points for today
      List<HealthDataPoint> healthData = await _health.getHealthDataFromTypes(
        types: [HealthDataType.ACTIVE_ENERGY_BURNED, HealthDataType.HEART_RATE],
        startTime: midnight,
        endTime: now,
      );

      healthData = _health.removeDuplicates(healthData);

      double totalCalories = 0;
      int latestHeartRate = 0;
      DateTime? latestHeartRateTime;

      for (HealthDataPoint point in healthData) {
        if (point.type == HealthDataType.ACTIVE_ENERGY_BURNED) {
          final value = point.value as NumericHealthValue;
          totalCalories += value.numericValue.toDouble();
        } else if (point.type == HealthDataType.HEART_RATE) {
          final value = point.value as NumericHealthValue;
          if (latestHeartRateTime == null ||
              point.dateTo.isAfter(latestHeartRateTime)) {
            latestHeartRate = value.numericValue.toInt();
            latestHeartRateTime = point.dateTo;
          }
        }
      }

      stats['calories'] = totalCalories.toInt();
      stats['heart_rate'] = latestHeartRate;
      debugPrint(
        "HealthService: Fetched calories: ${stats['calories']}, heart_rate: ${stats['heart_rate']}",
      );
    } catch (e) {
      debugPrint("HealthService: Error fetching health data: $e");
    }

    return stats;
  }
}
