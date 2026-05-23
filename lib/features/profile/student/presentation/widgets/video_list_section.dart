import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import '../../domain/entities/user_profile_entity.dart';
import '../../../../../../global/core/constants/text/text_color.dart';
import 'video_player_screen.dart';

/// Displays videos in a single horizontally scrollable row of polished cards.
///
/// Tapping a card plays the video **inline** inside that card — the card
/// transforms into a mini player with play/pause and full-screen controls.
/// Only one card can be active at a time; tapping another card stops the
/// current video and starts the new one.
class VideosHorizontalListView extends StatefulWidget {
  final List<ProfileVideo> videos;

  const VideosHorizontalListView({super.key, required this.videos});

  @override
  State<VideosHorizontalListView> createState() =>
      _VideosHorizontalListViewState();
}

class _VideosHorizontalListViewState extends State<VideosHorizontalListView> {
  /// Index of the card currently playing, or -1 if none.
  int _activeIndex = -1;

  VideoPlayerController? _controller;
  bool _isInitialized = false;
  bool _isPlaying = false;
  bool _isDisposed = false;

  @override
  void dispose() {
    _isDisposed = true;
    _controller?.dispose();
    super.dispose();
  }

  // ── Play / stop helpers ──

  void _playAtIndex(int index) {
    if (index == _activeIndex) return; // already playing
    // Dispose previous
    _controller?.pause();
    _controller?.dispose();
    _controller = null;
    _isInitialized = false;
    _isPlaying = false;

    final video = widget.videos[index];
    _controller = VideoPlayerController.networkUrl(Uri.parse(video.image));
    _controller!
        .initialize()
        .then((_) {
          if (!mounted || _isDisposed) return;
          setState(() {
            _activeIndex = index;
            _isInitialized = true;
            _isPlaying = true;
          });
          _controller!.play();
        })
        .catchError((_) {
          if (mounted && !_isDisposed) {
            setState(() {
              _activeIndex = index; // still show error state on the card
              _isInitialized = false;
              _hasError = true;
            });
          }
        });
  }

  bool _hasError = false;

  void _stopActive() {
    _controller?.pause();
    _controller?.dispose();
    _controller = null;
    if (mounted) {
      setState(() {
        _activeIndex = -1;
        _isInitialized = false;
        _isPlaying = false;
        _hasError = false;
      });
    }
  }

  void _togglePlayPause() {
    if (_controller == null || !_isInitialized) return;
    if (_controller!.value.isPlaying) {
      _controller!.pause();
      setState(() => _isPlaying = false);
    } else {
      _controller!.play();
      setState(() => _isPlaying = true);
    }
  }

  void _openFullScreen() {
    if (_activeIndex < 0 || _controller == null) return;
    final position = _controller!.value.position;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => VideoPlayerScreen(
          videoUrl: widget.videos[_activeIndex].image,
          title: widget.videos[_activeIndex].title,
          initialPosition: position,
        ),
      ),
    );
  }

  // ── Build ──

  @override
  Widget build(BuildContext context) {
    if (widget.videos.isEmpty) return const SizedBox.shrink();

    return SizedBox(
      height: 71 + 8 + 36, // card height + gap + estimated text height
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: widget.videos.length,
        itemBuilder: (context, index) {
          final video = widget.videos[index];
          final isLast = index == widget.videos.length - 1;
          final isActive = index == _activeIndex;
          return Padding(
            padding: EdgeInsets.only(right: isLast ? 0 : 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 109,
                  height: 71,
                  child: _VideoCard(
                    video: video,
                    isActive: isActive,
                    isInitialized: _isInitialized,
                    isPlaying: _isPlaying,
                    hasError: _hasError,
                    controller: _controller,
                    onTap: () => _playAtIndex(index),
                    onPlayPause: isActive ? _togglePlayPause : null,
                    onFullScreen: isActive ? _openFullScreen : null,
                    onClose: isActive ? _stopActive : null,
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: 109,
                  child: Text(
                    video.title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 11,
                      color: TextColor.primaryTextColor,
                      letterSpacing: -0.1,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Card widget: static placeholder or active video player
// ─────────────────────────────────────────────────────────────────────────────

class _VideoCard extends StatelessWidget {
  final ProfileVideo video;
  final bool isActive;
  final bool isInitialized;
  final bool isPlaying;
  final bool hasError;
  final VideoPlayerController? controller;
  final VoidCallback onTap;
  final VoidCallback? onPlayPause;
  final VoidCallback? onFullScreen;
  final VoidCallback? onClose;

  const _VideoCard({
    required this.video,
    required this.isActive,
    required this.isInitialized,
    required this.isPlaying,
    required this.hasError,
    required this.controller,
    required this.onTap,
    this.onPlayPause,
    this.onFullScreen,
    this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 71,
      child: isActive ? _buildActivePlayer() : _buildPlaceholder(),
    );
  }

  // ── Static placeholder (inactive card) ──

  Widget _buildPlaceholder() {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF374151),
          borderRadius: BorderRadius.circular(14),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            const ColoredBox(color: Color(0xFF374151)),
            // Dark gradient overlay
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.1),
                    Colors.black.withValues(alpha: 0.6),
                  ],
                  stops: const [0.4, 1.0],
                ),
              ),
            ),
            // Centred play button
            Center(
              child: Container(
                width: 28,
                height: 28,
                decoration: const BoxDecoration(
                  color: Color(0xCCFFFFFF),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.play_arrow_rounded,
                  color: Color(0xFF1F2937),
                  size: 18,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Active video player ──

  Widget _buildActivePlayer() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(14),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Video or error
          if (hasError)
            const Center(
              child: Icon(Icons.videocam_off, color: Colors.white54, size: 20),
            )
          else if (isInitialized && controller != null)
            VideoPlayer(controller!)
          else
            const Center(
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white70,
                ),
              ),
            ),

          // Gradient overlay for controls
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Container(
              height: 28,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.6),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),

          // Close button (top-right)
          Positioned(
            top: 2,
            right: 2,
            child: GestureDetector(
              onTap: onClose,
              child: Container(
                width: 20,
                height: 20,
                decoration: const BoxDecoration(
                  color: Color(0x99000000),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.close, color: Colors.white, size: 12),
              ),
            ),
          ),

          // Play/pause overlay (center, only visible when paused)
          if (!isPlaying && isInitialized)
            Center(
              child: GestureDetector(
                onTap: onPlayPause,
                child: Container(
                  width: 28,
                  height: 28,
                  decoration: const BoxDecoration(
                    color: Color(0xCCFFFFFF),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.play_arrow_rounded,
                    color: Color(0xFF1F2937),
                    size: 18,
                  ),
                ),
              ),
            ),

          // Full-screen button (bottom-right)
          Positioned(
            bottom: 2,
            right: 2,
            child: GestureDetector(
              onTap: onFullScreen,
              child: Container(
                width: 20,
                height: 20,
                decoration: const BoxDecoration(
                  color: Color(0x99000000),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.fullscreen,
                  color: Colors.white,
                  size: 12,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
