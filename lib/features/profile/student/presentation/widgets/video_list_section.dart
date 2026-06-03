import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import '../../domain/entities/user_profile_entity.dart';
import 'video_player_screen.dart';

bool _isVideoUrl(String url) {
  final lower = url.toLowerCase();
  return lower.endsWith('.mp4') ||
      lower.endsWith('.mov') ||
      lower.endsWith('.webm') ||
      lower.endsWith('.avi') ||
      lower.endsWith('.mkv');
}

/// Displays videos in a single horizontally scrollable row of polished cards.
///
/// If the [ProfileVideo.image] URL points to a video file (e.g. `.mp4`),
/// tapping a card plays the video inline with play/pause and full-screen
/// controls. Otherwise the image is shown as a thumbnail placeholder.
class VideosHorizontalListView extends StatefulWidget {
  final List<ProfileVideo> videos;

  const VideosHorizontalListView({super.key, required this.videos});

  @override
  State<VideosHorizontalListView> createState() =>
      _VideosHorizontalListViewState();
}

class _VideosHorizontalListViewState extends State<VideosHorizontalListView> {
  int _activeIndex = -1;

  VideoPlayerController? _controller;
  bool _isInitialized = false;
  bool _isPlaying = false;
  bool _isDisposed = false;
  bool _hasError = false;
  bool _showControls = true;

  @override
  void dispose() {
    _isDisposed = true;
    _controller?.dispose();
    super.dispose();
  }

  void _startControlHideTimer() {
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted && _isPlaying && !_isDisposed) {
        setState(() => _showControls = false);
      }
    });
  }

  void _toggleControls() {
    setState(() => _showControls = !_showControls);
    if (_showControls) _startControlHideTimer();
  }

  void _playAtIndex(int index) {
    if (index == _activeIndex) return;

    _controller?.pause();
    _controller?.dispose();
    _controller = null;
    _isInitialized = false;
    _isPlaying = false;
    _hasError = false;

    final video = widget.videos[index];
    if (!_isVideoUrl(video.video)) {
      return;
    }

    _controller = VideoPlayerController.networkUrl(Uri.parse(video.video));
    _controller!
        .initialize()
        .then((_) {
          if (!mounted || _isDisposed) return;
          setState(() {
            _activeIndex = index;
            _isInitialized = true;
            _isPlaying = true;
            _showControls = true;
          });
          _controller!.play();
          _startControlHideTimer();
        })
        .catchError((_) {
          if (mounted && !_isDisposed) {
            setState(() {
              _activeIndex = index;
              _isInitialized = false;
              _hasError = true;
            });
          }
        });
  }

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
      setState(() {
        _isPlaying = false;
        _showControls = true;
      });
    } else {
      _controller!.play();
      setState(() => _isPlaying = true);
      _startControlHideTimer();
    }
  }

  void _openFullScreen() {
    if (_activeIndex < 0 || _controller == null) return;
    final position = _controller!.value.position;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => VideoPlayerScreen(
          videoUrl: widget.videos[_activeIndex].video,
          title: widget.videos[_activeIndex].title,
          initialPosition: position,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.videos.isEmpty) return const SizedBox.shrink();

    return SizedBox(
      height: 71 + 8 + 36,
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
                    showControls: _showControls,
                    controller: _controller,
                    onTap: () => _playAtIndex(index),
                    onPlayPause: isActive ? _togglePlayPause : null,
                    onFullScreen: isActive ? _openFullScreen : null,
                    onClose: isActive ? _stopActive : null,
                    onToggleControls: isActive ? _toggleControls : null,
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: 109,
                  child: Text(
                    video.title,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 11,
                      color: Theme.of(context).colorScheme.onSurface,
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
  final bool showControls;
  final VideoPlayerController? controller;
  final VoidCallback onTap;
  final VoidCallback? onPlayPause;
  final VoidCallback? onFullScreen;
  final VoidCallback? onClose;
  final VoidCallback? onToggleControls;

  const _VideoCard({
    required this.video,
    required this.isActive,
    required this.isInitialized,
    required this.isPlaying,
    required this.hasError,
    required this.showControls,
    required this.controller,
    required this.onTap,
    this.onPlayPause,
    this.onFullScreen,
    this.onClose,
    this.onToggleControls,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return SizedBox(
      height: 71,
      child: isActive ? _buildActivePlayer(cs) : _buildPlaceholder(cs),
    );
  }

  Widget _buildPlaceholder(ColorScheme cs) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: cs.outlineVariant,
          borderRadius: BorderRadius.circular(14),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (video.image.isNotEmpty)
              CachedNetworkImage(imageUrl: video.image, fit: BoxFit.cover, errorWidget: (_, __, ___) => ColoredBox(color: cs.outlineVariant))
            else
              ColoredBox(color: cs.outlineVariant),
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
            Center(
              child: Container(
                width: 28,
                height: 28,
                decoration: const BoxDecoration(
                  color: Color(0xCCFFFFFF),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.play_arrow_rounded,
                  color: cs.onSurface,
                  size: 18,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActivePlayer(ColorScheme cs) {
    return GestureDetector(
      onTap: onToggleControls,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.black,
          borderRadius: BorderRadius.circular(14),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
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

            if (showControls) ...[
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

              Center(
                child: GestureDetector(
                  onTap: onPlayPause,
                  child: Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: isPlaying
                          ? Colors.black.withValues(alpha: 0.4)
                          : const Color(0xCCFFFFFF),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      isPlaying ? Icons.pause : Icons.play_arrow_rounded,
                      color: isPlaying ? Colors.white : cs.onSurface,
                      size: isPlaying ? 16 : 18,
                    ),
                  ),
                ),
              ),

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
          ],
        ),
      ),
    );
  }
}
