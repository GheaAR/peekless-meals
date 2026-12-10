
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../features/customer/notification_model.dart';

class NotificationService {
  final SupabaseClient _supabase = Supabase.instance.client;

  String? get currentUserId =>
      _supabase.auth.currentUser?.id;

  Future<List<AppNotification>> getNotifications() async {
    final userId = currentUserId;

    if (userId == null) {
      return [];
    }

    final response = await _supabase
        .from('notifications')
        .select()
        .eq('user_id', userId)
        .order('created_at', ascending: false);

    return (response as List)
        .map((item) => AppNotification.fromMap(item))
        .toList();
  }

  Future<void> markAsRead(String notificationId) async {
    final userId = currentUserId;

    if (userId == null) return;

    await _supabase
        .from('notifications')
        .update({'is_read': true})
        .eq('id', notificationId)
        .eq('user_id', userId);
  }

  Future<void> markAllAsRead() async {
    final userId = currentUserId;

    if (userId == null) return;

    await _supabase
        .from('notifications')
        .update({'is_read': true})
        .eq('user_id', userId)
        .eq('is_read', false);
  }

  Stream<List<AppNotification>> watchNotifications() {
    final userId = currentUserId;

    if (userId == null) {
      return Stream.value([]);
    }

    return _supabase
        .from('notifications')
        .stream(primaryKey: ['id'])
        .eq('user_id', userId)
        .order('created_at', ascending: false)
        .map(
          (data) => data
              .map((item) => AppNotification.fromMap(item))
              .toList(),
        );
  }
}
