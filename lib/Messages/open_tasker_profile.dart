import 'package:flutter/material.dart';
import 'package:latache/Home/model/tasker.dart';
import 'package:latache/Home/view/tasker_profile_screen.dart';
import 'package:latache/Messages/model/conversation.dart';
import 'package:persistent_bottom_nav_bar_v2/persistent_bottom_nav_bar_v2.dart';

/// Opens the tasker's profile from a chat: the same full profile the rest of
/// the app shows (about, skills with their years, rating, reviews, work
/// photos), loaded from `GET /api/taskers/:id` as the screen opens.
///
/// The chat knows only who they are, so the profile is seeded with that and
/// fills in the rest itself, the way the "hired tasker" screen does.
/// [withNavBar] keeps the bottom bar on a full chat screen; a sheet over a
/// booking screen has none, so it opens above everything instead.
void openChatTaskerProfile(
  BuildContext context,
  Conversation conversation, {
  bool withNavBar = true,
}) {
  if (conversation.taskerId.isEmpty) return;
  final Widget screen = TaskerProfileScreen(
    tasker: Tasker(
      id: conversation.taskerId,
      name: conversation.name,
      profession: conversation.profession,
      photoUrl: conversation.photoUrl,
      rating: 0,
      jobsDone: 0,
      distanceKm: 0,
      hourlyRate: 0,
    ),
    serviceName: conversation.profession,
  );
  if (withNavBar) {
    pushScreen(context, withNavBar: true, screen: screen);
  } else {
    Navigator.of(
      context,
      rootNavigator: true,
    ).push(MaterialPageRoute<void>(builder: (_) => screen));
  }
}
