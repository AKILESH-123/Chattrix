import 'package:flutter/material.dart';

class NavbarItemModel {
  final int id;
  final String navKey;
  final String label;
  final String iconKey;
  final String destination;
  final bool isEnabled;
  final int displayOrder;
  final bool isSystem;

  const NavbarItemModel({
    required this.id,
    required this.navKey,
    required this.label,
    required this.iconKey,
    required this.destination,
    this.isEnabled = true,
    this.displayOrder = 0,
    this.isSystem = false,
  });

  factory NavbarItemModel.fromJson(Map<String, dynamic> json) {
    return NavbarItemModel(
      id: json['id'] is int ? json['id'] : int.tryParse('${json['id']}') ?? 0,
      navKey: (json['nav_key'] ?? json['navKey'] ?? '').toString(),
      label: (json['label'] ?? '').toString(),
      iconKey: (json['icon'] ?? json['iconKey'] ?? 'chat').toString(),
      destination: (json['destination'] ?? '').toString(),
      isEnabled: json['is_enabled'] == true || json['is_enabled'] == 1,
      displayOrder: json['display_order'] is int
          ? json['display_order']
          : int.tryParse('${json['display_order']}') ?? 0,
      isSystem: json['is_system'] == true || json['is_system'] == 1,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'nav_key': navKey,
        'label': label,
        'icon': iconKey,
        'destination': destination,
        'is_enabled': isEnabled,
        'display_order': displayOrder,
        'is_system': isSystem,
      };

  IconData get iconData {
    switch (iconKey.toLowerCase()) {
      case 'chat':
        return Icons.chat_rounded;
      case 'call':
        return Icons.call_rounded;
      case 'contacts':
        return Icons.people_alt_rounded;
      case 'settings':
        return Icons.settings_rounded;
      case 'groups':
      case 'communities':
        return Icons.groups_rounded;
      case 'status':
        return Icons.auto_awesome_rounded;
      case 'discover':
        return Icons.explore_rounded;
      case 'wallet':
        return Icons.account_balance_wallet_rounded;
      case 'help':
        return Icons.help_outline_rounded;
      case 'games':
        return Icons.sports_esports_rounded;
      default:
        return Icons.circle_outlined;
    }
  }

  static const List<NavbarItemModel> defaultItems = [
    NavbarItemModel(
      id: 1,
      navKey: 'chats',
      label: 'Chats',
      iconKey: 'chat',
      destination: 'chats',
      displayOrder: 0,
      isSystem: true,
    ),
    NavbarItemModel(
      id: 2,
      navKey: 'calls',
      label: 'Calls',
      iconKey: 'call',
      destination: 'calls',
      displayOrder: 1,
      isSystem: true,
    ),
    NavbarItemModel(
      id: 3,
      navKey: 'contacts',
      label: 'Contacts',
      iconKey: 'contacts',
      destination: 'contacts',
      displayOrder: 2,
      isSystem: true,
    ),
    NavbarItemModel(
      id: 4,
      navKey: 'settings',
      label: 'Settings',
      iconKey: 'settings',
      destination: 'settings',
      displayOrder: 3,
      isSystem: true,
    ),
  ];
}
