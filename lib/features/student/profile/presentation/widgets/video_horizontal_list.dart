import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

class VideoEntry {
  final String title, duration, thumbnailUrl, videoUrl;
  VideoEntry({
    required this.title,
    required this.duration,
    required this.thumbnailUrl,
    required this.videoUrl,
  });
}

class VideoHorizontalList extends StatelessWidget {
  const VideoHorizontalList({super.key});

  @override
  Widget build(BuildContext context) {
    // These are reliable, testable video URLs
    final List<VideoEntry> videos = [
      VideoEntry(
        title: "Introduction to UI Design",
        duration: "05:20",
        thumbnailUrl:
            "https://images.unsplash.com/photo-1618005182384-a83a8bd57fbe?w=400",
        videoUrl:
            "https://flutter.github.io/assets-for-api-docs/assets/videos/bee.mp4",
      ),
      VideoEntry(
        title: "Figma Prototyping Basics",
        duration: "08:45",
        thumbnailUrl:
            "https://images.unsplash.com/photo-1614741118887-7a4ee193a5fa?w=400",
        videoUrl:
            "https://flutter.github.io/assets-for-api-docs/assets/videos/butterfly.mp4",
      ),
      VideoEntry(
        title: "Design System Scaling",
        duration: "12:30",
        thumbnailUrl:
            "https://images.unsplash.com/photo-1634017839464-5c339ebe3cb4?w=400",
        videoUrl:
            "https://flutter.github.io/assets-for-api-docs/assets/videos/bee.mp4",
      ),
    ];
    return SizedBox(
      height: 210,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: videos.length,
        separatorBuilder: (_, __) => const SizedBox(width: 16),
        itemBuilder: (context, index) => _VideoCard(video: videos[index]),
      ),
    );
  }
}

class _VideoCard extends StatelessWidget {
  final VideoEntry video;
  const _VideoCard({required this.video});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 240,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _FunctionalVideoPlayerSurface(video: video),
          const SizedBox(height: 10),
          Text(
            video.title,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 14,
              color: Color(0xFF1F2937),
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _FunctionalVideoPlayerSurface extends StatefulWidget {
  final VideoEntry video;
  const _FunctionalVideoPlayerSurface({required this.video});

  @override
  State<_FunctionalVideoPlayerSurface> createState() =>
      _FunctionalVideoPlayerSurfaceState();
}

class _FunctionalVideoPlayerSurfaceState
    extends State<_FunctionalVideoPlayerSurface> {
  VideoPlayerController? _controller;
  bool _isInitialized = false;
  bool _hasError = false;

  void _initializeAndPlay() {
    debugPrint("🎥 Play button tapped for: ${widget.video.title}");
    if (_controller == null) {
      _controller =
          VideoPlayerController.networkUrl(Uri.parse(widget.video.videoUrl))
            ..initialize()
                .then((_) {
                  debugPrint("✅ Video initialized: ${widget.video.title}");
                  if (mounted) {
                    setState(() {
                      _isInitialized = true;
                      _controller!.play();
                    });
                  }
                })
                .catchError((error) {
                  debugPrint("❌ Video Player Error: $error");
                  if (mounted) {
                    setState(() {
                      _hasError = true;
                    });
                  }
                });
    } else {
      debugPrint(
        "🔄 Toggling play/pause: ${_controller!.value.isPlaying ? 'Pausing' : 'Playing'}",
      );
      setState(() {
        _controller!.value.isPlaying
            ? _controller!.pause()
            : _controller!.play();
      });
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isPlaying = _controller?.value.isPlaying ?? false;

    return GestureDetector(
      onTap: _initializeAndPlay,
      child: Container(
        height: 135,
        width: 240,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: Colors.black,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            if (_isInitialized && _controller != null)
              Center(
                child: AspectRatio(
                  aspectRatio: 16 / 9,
                  child: VideoPlayer(_controller!),
                ),
              ),
            if (!isPlaying)
              Positioned.fill(
                child: Image.network(
                  widget.video.thumbnailUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) =>
                      Container(color: const Color(0xFF1F2937)),
                ),
              ),
            if (!isPlaying)
              Positioned.fill(
                child: Container(color: Colors.black.withOpacity(0.15)),
              ),
            if (_controller != null && !_isInitialized && !_hasError)
              const Center(
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  color: Colors.white,
                ),
              )
            else if (_hasError)
              const Icon(Icons.error_outline, color: Colors.white, size: 40)
            else if (!isPlaying)
              Container(
                padding: const EdgeInsets.all(8),
                decoration: const BoxDecoration(
                  color: Colors.black45,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.play_arrow_rounded,
                  color: Colors.white,
                  size: 40,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
