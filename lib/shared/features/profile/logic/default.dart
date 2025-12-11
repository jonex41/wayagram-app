
import 'package:flutter/foundation.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'package:wayagram/shared/engagement/provider/post_engagement_monitor.dart';
import 'package:wayagram/shared/features/profile/model/post.dart';

String removeHashtags(String text) {
  return text.replaceAll(RegExp(r'#\w+'), '').trim();
}

String formatTimeAgo(String dateString) {
  try {
    // Check if dateString is empty or null
    if (dateString.isEmpty) {
      return 'Unknown time';
    }
    
    DateTime dateTime = DateTime.parse(dateString); // Convert string to DateTime
    return timeago.format(dateTime); // Convert to "time ago" format
  } catch (e) {
    debugPrint("Invalid date format: $e");
    return 'Unknown time';
  }
}

void postEngagement(PostEngagementMonitor provider, PostModel post, int point) {
  //add tag point
  // if (post.hashtags.isNotEmpty) {
  //   for (String tag in post.hashtags) {
  //     provider.addTag(tag, point);
  //   }
  // }

  // add cat point
  if (post.categories != null && post.categories!.isNotEmpty) {
    for (String cat in post.categories!) {
      provider.addCategory(cat, point);
    }
  }
}
