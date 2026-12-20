import 'package:chattrix/core/models/call_model.dart';

class SampleCallData {
  static List<CallModel> getSampleCalls() {
    final now = DateTime.now();

    return [
      // 1. Priya Sharma - Outgoing Call, 10:24 AM, 12:36
      CallModel(
        id: 1001,
        callType: 'VOICE',
        status: 'COMPLETED',
        direction: 'OUTGOING',
        duration: 756, // 12:36
        startedAt: DateTime(now.year, now.month, now.day, 10, 24),
        callerName: 'Me',
        otherName: 'Priya Sharma',
        otherUsername: 'priyasharma',
        isOnline: true,
      ),

      // 2. Arun Kumar - Incoming Call, Yesterday, 08:14
      CallModel(
        id: 1002,
        callType: 'VOICE',
        status: 'COMPLETED',
        direction: 'INCOMING',
        duration: 494, // 08:14
        startedAt: now.subtract(const Duration(days: 1)),
        callerName: 'Arun Kumar',
        otherName: 'Me',
        callerUsername: 'arunkumar',
        isOnline: false,
      ),

      // 3. Project Team - Group Call, Yesterday, 34:21 (Video Call)
      CallModel(
        id: 1003,
        callType: 'VIDEO',
        status: 'COMPLETED',
        direction: 'INCOMING',
        duration: 2061, // 34:21
        startedAt: now.subtract(const Duration(days: 1)),
        callerName: 'Project Team',
        otherName: 'Me',
        isGroupCall: true,
      ),

      // 4. Sneha Iyer - Missed Call, 12 Jul, 2026, —
      CallModel(
        id: 1004,
        callType: 'VOICE',
        status: 'MISSED',
        direction: 'INCOMING',
        duration: 0,
        startedAt: DateTime(2026, 7, 12, 11, 15),
        callerName: 'Sneha Iyer',
        otherName: 'Me',
        callerUsername: 'snehaiyer',
        isOnline: true,
      ),

      // 5. Vikram Das - Outgoing Call, 12 Jul, 2026, 05:42
      CallModel(
        id: 1005,
        callType: 'VOICE',
        status: 'COMPLETED',
        direction: 'OUTGOING',
        duration: 342, // 05:42
        startedAt: DateTime(2026, 7, 12, 9, 30),
        callerName: 'Me',
        otherName: 'Vikram Das',
        otherUsername: 'vikramdas',
        isOnline: false,
      ),

      // 6. Family - Missed Call, 11 Jul, 2026, —
      CallModel(
        id: 1006,
        callType: 'VOICE',
        status: 'MISSED',
        direction: 'INCOMING',
        duration: 0,
        startedAt: DateTime(2026, 7, 11, 18, 45),
        callerName: 'Family',
        otherName: 'Me',
        isGroupCall: true,
      ),

      // 7. Ananya R - Incoming Call, 10 Jul, 2026, 16:08 (Video Call)
      CallModel(
        id: 1007,
        callType: 'VIDEO',
        status: 'COMPLETED',
        direction: 'INCOMING',
        duration: 968, // 16:08
        startedAt: DateTime(2026, 7, 10, 14, 20),
        callerName: 'Ananya R',
        otherName: 'Me',
        callerUsername: 'ananyar',
        isOnline: true,
      ),

      // 8. Chattrix Support - Outgoing Call, 10 Jul, 2026, 03:15
      CallModel(
        id: 1008,
        callType: 'VOICE',
        status: 'COMPLETED',
        direction: 'OUTGOING',
        duration: 195, // 03:15
        startedAt: DateTime(2026, 7, 10, 10, 0),
        callerName: 'Me',
        otherName: 'Chattrix Support',
        otherUsername: 'support',
        isOnline: false,
      ),
    ];
  }
}
