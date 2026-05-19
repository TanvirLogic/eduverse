import 'package:flutter/material.dart';

/// Data class for a single video item displayed in the profile.
class VideoItem {
  final String title;
  final String duration;
  final String thumbnailUrl;
  final String videoUrl;

  const VideoItem({
    required this.title,
    required this.duration,
    required this.thumbnailUrl,
    required this.videoUrl,
  });
}

/// Displays videos in a fixed grid of 3 per row using clean thumbnail cards.
///
/// Each card is 109×71 px with a rounded thumbnail and a centred play overlay.
/// There is no video playback — the card simply responds to taps (ready for
/// future navigation to a video detail screen).
class VideosHorizontalListView extends StatelessWidget {
  final List<VideoItem> videos;

  const VideosHorizontalListView({super.key, required this.videos});

  @override
  Widget build(BuildContext context) {
    if (videos.isEmpty) return const SizedBox.shrink();

    return Column(
      children: [
        // Build rows of 3
        for (int i = 0; i < videos.length; i += 3)
          Padding(
            padding: EdgeInsets.only(top: i > 0 ? 10 : 0),
            child: Row(
              children: [
                for (int j = i; j < (i + 3).clamp(0, videos.length); j++)
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(left: j == i ? 0 : 8),
                      child: _VideoThumbnailCard(video: videos[j]),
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

/// A single 109×71 px thumbnail card with play overlay.
class _VideoThumbnailCard extends StatelessWidget {
  final VideoItem video;
  const _VideoThumbnailCard({required this.video});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        // Future: navigate to video detail / full player screen
      },
      child: Container(
        height: 71,
        decoration: BoxDecoration(
          color: Colors.black,
          borderRadius: BorderRadius.circular(12),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Thumbnail
            Positioned.fill(
              child: Image.network(
                video.thumbnailUrl,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) =>
                    const ColoredBox(color: Color(0xFF374151)),
              ),
            ),
            // Semi-transparent overlay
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
            // Duration badge
            Positioned(
              bottom: 4,
              right: 4,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                decoration: BoxDecoration(
                  color: Colors.black87,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  video.duration,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 8,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
