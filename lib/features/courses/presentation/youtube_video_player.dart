import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';

class YoutubeVideoPlayer extends StatefulWidget {
  final String youtubeUrl;
  final String title;
  final String courseId;
  final String materialId;

  const YoutubeVideoPlayer({
    super.key,
    required this.youtubeUrl,
    required this.title,
    required this.courseId,
    required this.materialId,
  });

  @override
  State<YoutubeVideoPlayer> createState() => _YoutubeVideoPlayerState();
}

class _YoutubeVideoPlayerState extends State<YoutubeVideoPlayer> {
  late YoutubePlayerController _controller;

  @override
  void initState() {
    super.initState();
    final videoId = YoutubePlayer.convertUrlToId(widget.youtubeUrl) ?? '';

    _controller = YoutubePlayerController(
      initialVideoId: videoId,
      flags: const YoutubePlayerFlags(
        autoPlay: false,
        mute: false,
        loop: false,
        showLiveFullscreenButton: false,
      ),
    );

    // Save progress every 3 seconds
    _controller.addListener(_saveProgress);
  }

  void _saveProgress() async {
    if (!mounted) return;

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final currentPosition = _controller.value.position.inSeconds;
    final totalDuration = _controller.value.metaData.duration.inSeconds;

    if (totalDuration <= 0) return;

    final progressPercentage = (currentPosition / totalDuration) * 100;

    try {
      // Find enrollment and update progress
      final enrollmentQuery = await FirebaseFirestore.instance
          .collection('enrollments')
          .where('userId', isEqualTo: user.uid)
          .where('courseId', isEqualTo: widget.courseId)
          .get();

      if (enrollmentQuery.docs.isNotEmpty) {
        await enrollmentQuery.docs.first.reference.update({
          'progress': progressPercentage,
          'lastWatchedMaterial': widget.materialId,
          'lastUpdated': FieldValue.serverTimestamp(),
        });
      }
    } catch (e) {
      // Silent fail - don't show error to user
      debugPrint('Progress save failed: $e');
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_saveProgress);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return YoutubePlayer(
      controller: _controller,
      showVideoProgressIndicator: true,
      progressIndicatorColor: Colors.blue,
      onReady: () {
        // Video is ready to play
      },
    );
  }
}