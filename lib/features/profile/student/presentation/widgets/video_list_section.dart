import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import '../../domain/entities/user_profile_entity.dart';
import 'video_player_screen.dart';

/// Displays videos in a fixed grid of 3 per row using clean thumbnail cards.
///
/// Each card shows the thumbnail image with a centred play overlay and the
/// title below.  Tapping a card plays the video **inline** at the same fixed
/// size.  An inline rotate/full-screen button opens the dedicated
/// [VideoPlayerScreen].
class VideosHorizontalListView extends StatelessWidget {
  final List<ProfileVideo> videos;

  const VideosHorizontalListView({super.key, required this.videos});

  @override
  Widget build(BuildContext context) {
    if (videos.isEmpty) return const SizedBox.shrink();

    return Column(
      children: [
        // Build rows of 3 thumbnails
        for (int i = 0; i < videos.length; i += 3)
          Padding(
            padding: EdgeInsets.only(top: i > 0 ? 10 : 0),
            child: Row(
              children: [
                for (int j = i; j < (i + 3).clamp(0, videos.length); j++)
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(left: j == i ? 0 : 8),
                      child: _InlineVideoPlayer(video: videos[j]),
                    ),
                  ),
                // Fill remaining space if last row has < 3 items
                if ((i + 3) > videos.length)
                  for (int k = 0; k < (i + 3) - videos.length; k++)
                    const Expanded(child: SizedBox()),
              ],
            ),
          ),
        // Video titles below the grid
        for (int i = 0; i < videos.length; i += 3)
          Padding(
            padding: EdgeInsets.only(top: i > 0 ? 6 : 6),
            child: Row(
              children: [
                for (int j = i; j < (i + 3).clamp(0, videos.length); j++)
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(left: j == i ? 0 : 8),
                      child: Text(
                        videos[j].title,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 11,
                          color: Color(0xFF1F2937),
                          letterSpacing: -0.1,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                if ((i + 3) > videos.length)
                  for (int k = 0; k < (i + 3) - videos.length; k++)
                    const Expanded(child: SizedBox()),
              ],
            ),
          ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Inline video player card  (fixed 71 px height)
// ─────────────────────────────────────────────────────────────────────────────

/// A single video card that plays the video **inline** at the same fixed
/// thumbnail size (71 px).  An inline full-screen button lets the user open
/// the dedicated [VideoPlayerScreen] when desired.
class _InlineVideoPlayer extends StatefulWidget {
  final ProfileVideo video;
  const _InlineVideoPlayer({required this.video});

  @override
  State<_InlineVideoPlayer> createState() => _InlineVideoPlayerState();
}

class _InlineVideoPlayerState extends State<_InlineVideoPlayer> {
  late VideoPlayerController _controller;
  late Future<void> _initializeFuture;

  bool _isInitialized = false;
  bool _showThumbnail = true; // show thumbnail before user taps play
  bool _isPlaying = false;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.networkUrl(
      Uri.parse(widget.video.image),
    );
    _initializeFuture = _controller.initialize().then((_) {
      if (mounted) {
        setState(() => _isInitialized = true);
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // ── Actions ──

  /// Called when user taps the card (thumbnail or playing video).
  void _onTap() {
    if (_showThumbnail) {
      // Start inline playback (keeping the same 71 px container)
      setState(() => _showThumbnail = false);
      _initializeFuture.then((_) {
        if (mounted) {
          _controller.play();
          setState(() => _isPlaying = true);
        }
      });
    } else {
      _togglePlayPause();
    }
  }

  void _togglePlayPause() {
    setState(() {
      if (_controller.value.isPlaying) {
        _controller.pause();
        _isPlaying = false;
      } else {
        _controller.play();
        _isPlaying = true;
      }
    });
  }

  /// Opens the dedicated full-screen player, preserving the current position.
  void _openFullscreen() {
    final pos = _controller.value.position;
    _controller.pause();
    Navigator.of(context)
        .push<Widget>(
          MaterialPageRoute(
            builder: (_) => VideoPlayerScreen(
              videoUrl: widget.video.image,
              title: widget.video.title,
              initialPosition: pos,
            ),
          ),
        )
        .then((_) {
          // Resume inline playback when returning from full screen
          if (mounted) {
            _controller.seekTo(pos);
            _controller.play();
            setState(() => _isPlaying = true);
          }
        });
  }

  // ── Formatting ──

  String _formatDuration(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '${d.inHours > 0 ? '${d.inHours}:' : ''}$m:$s';
  }

  // ── Build ──

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _onTap,
      child: Container(
        height: 71, // always the same fixed size
        decoration: BoxDecoration(
          color: Colors.black,
          borderRadius: BorderRadius.circular(12),
        ),
        clipBehavior: Clip.antiAlias,
        child: _showThumbnail ? _buildThumbnail() : _buildInlinePlayer(),
      ),
    );
  }

  /// Static thumbnail with centred play overlay.
  Widget _buildThumbnail() {
    return Stack(
      alignment: Alignment.center,
      children: [
        Positioned.fill(
          child: Image.network(
            widget.video.image,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) =>
                const ColoredBox(color: Color(0xFF374151)),
          ),
        ),
        // Semi-transparent gradient overlay
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Colors.transparent, Color(0x80000000)],
              stops: [0.6, 1.0],
            ),
          ),
        ),
        // Play icon
        Container(
          padding: const EdgeInsets.all(5),
          decoration: const BoxDecoration(
            color: Color(0x99FFFFFF),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.play_arrow_rounded,
            color: Color(0xFF1F2937),
            size: 16,
          ),
        ),
      ],
    );
  }

  /// Inline video player at the same 71 px height.
  Widget _buildInlinePlayer() {
    return FutureBuilder<void>(
      future: _initializeFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.white,
              ),
            ),
          );
        }

        if (snapshot.hasError || !_isInitialized) {
          return const Center(
            child: Icon(Icons.videocam_off, color: Colors.white54, size: 28),
          );
        }

        return Stack(
          fit: StackFit.expand,
          children: [
            // ── Video fills the container ──
            Center(child: VideoPlayer(_controller)),

            // ── Compact control bar at the bottom ──
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                height: 24,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [
                      Colors.black.withValues(alpha: 0.8),
                      Colors.transparent,
                    ],
                  ),
                ),
                child: Row(
                  children: [
                    // Play / pause
                    SizedBox(
                      width: 24,
                      child: IconButton(
                        padding: EdgeInsets.zero,
                        icon: Icon(
                          _isPlaying
                              ? Icons.pause_rounded
                              : Icons.play_arrow_rounded,
                          color: Colors.white,
                          size: 14,
                        ),
                        onPressed: _togglePlayPause,
                      ),
                    ),

                    // Current time
                    Text(
                      _formatDuration(_controller.value.position),
                      style: const TextStyle(color: Colors.white, fontSize: 8),
                    ),

                    // Seek bar
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: VideoProgressIndicator(
                          _controller,
                          allowScrubbing: true,
                          colors: const VideoProgressColors(
                            playedColor: Colors.white,
                            bufferedColor: Colors.white30,
                            backgroundColor: Colors.white12,
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 4),
                        ),
                      ),
                    ),

                    // Total time
                    Text(
                      _formatDuration(_controller.value.duration),
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.7),
                        fontSize: 8,
                      ),
                    ),

                    // Full-screen / rotate button
                    SizedBox(
                      width: 24,
                      child: IconButton(
                        padding: EdgeInsets.zero,
                        icon: const Icon(
                          Icons.fullscreen_rounded,
                          color: Colors.white,
                          size: 14,
                        ),
                        onPressed: _openFullscreen,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
