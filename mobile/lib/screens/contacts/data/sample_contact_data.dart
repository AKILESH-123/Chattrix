import 'package:chattrix/core/models/contact_model.dart';

class SampleContactData {
  static List<ContactModel> getSampleContacts() {
    return [
      // A
      ContactModel(
        id: 201,
        userId: 201,
        email: 'aaradhya@chattrix.app',
        fullName: 'Aaradhya Mehta',
        username: 'aaradhya',
        isOnline: true,
        about: 'Design is intelligence made visible ✨',
      ),
      ContactModel(
        id: 202,
        userId: 202,
        email: 'arjun@chattrix.app',
        fullName: 'Arjun Patel',
        username: 'arjunp',
        isOnline: false,
        lastSeen: DateTime.now().subtract(const Duration(hours: 2)),
        about: 'Building great products 🚀',
      ),
      ContactModel(
        id: 203,
        userId: 203,
        email: 'ayush@chattrix.app',
        fullName: 'Ayush Verma',
        username: 'ayushv',
        isOnline: true,
        about: 'Exploring the unknown.',
      ),

      // B
      ContactModel(
        id: 204,
        userId: 204,
        email: 'bhavya@chattrix.app',
        fullName: 'Bhavya Shah',
        username: 'bhavya',
        isOnline: false,
        lastSeen: DateTime.now().subtract(const Duration(hours: 1)),
        about: 'Coffee & Code ☕',
      ),

      // K
      ContactModel(
        id: 205,
        userId: 205,
        email: 'karan@chattrix.app',
        fullName: 'Karan Bhosle',
        username: 'karanb',
        isOnline: false,
        lastSeen: DateTime.now().subtract(const Duration(days: 1)),
        about: 'Available',
      ),

      // P
      ContactModel(
        id: 206,
        userId: 206,
        email: 'priya@chattrix.app',
        fullName: 'Priya Sharma',
        username: 'priyasharma',
        isOnline: true,
        about: 'Connect. Chat. Stay Close.',
      ),

      // S
      ContactModel(
        id: 207,
        userId: 207,
        email: 'sneha@chattrix.app',
        fullName: 'Sneha Iyer',
        username: 'snehaiyer',
        isOnline: true,
        about: 'Music lover 🎵',
      ),
    ];
  }

  static List<ContactModel> getSampleRequests() {
    return [
      ContactModel(
        id: 301,
        userId: 301,
        requestId: 101,
        email: 'rohit@chattrix.app',
        fullName: 'Rohit Verma',
        username: 'rohitv',
        isOnline: true,
        relationshipStatus: 'PENDING',
        isIncomingRequest: true,
      ),
      ContactModel(
        id: 302,
        userId: 302,
        requestId: 102,
        email: 'meera@chattrix.app',
        fullName: 'Meera Nambiar',
        username: 'meeran',
        isOnline: false,
        relationshipStatus: 'PENDING',
        isIncomingRequest: true,
      ),
    ];
  }
}
