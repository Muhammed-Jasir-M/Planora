import 'dart:async';
import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:planora/core/constants/colors.dart';
import 'package:planora/core/constants/sizes.dart';
import 'package:planora/core/services/note_media_service.dart';
import 'package:planora/core/utils/helper_functions.dart';
import 'package:planora/data/models/note_model.dart';
import 'package:planora/shared/widgets/app_sheet.dart';
import 'package:planora/shared/widgets/button.dart';
import 'package:record/record.dart';

/// Displays image/drawing thumbnails and playable audio clips inside [NoteEditorScreen].
class NoteAttachmentsStrip extends StatefulWidget {
  const NoteAttachmentsStrip({
    super.key,
    required this.attachments,
    required this.onRemove,
  });

  final List<NoteAttachment> attachments;
  final ValueChanged<NoteAttachment> onRemove;

  @override
  State<NoteAttachmentsStrip> createState() => _NoteAttachmentsStripState();
}

class _NoteAttachmentsStripState extends State<NoteAttachmentsStrip> {
  AudioPlayer? _player;
  String? _playingId;
  StreamSubscription<void>? _completeSub;

  AudioPlayer _ensurePlayer() {
    if (_player != null) return _player!;
    final p = AudioPlayer();
    _completeSub = p.onPlayerComplete.listen((_) {
      if (mounted) setState(() => _playingId = null);
    });
    _player = p;
    return p;
  }

  @override
  void dispose() {
    _completeSub?.cancel();
    _player?.dispose();
    super.dispose();
  }

  Future<void> _toggleAudio(NoteAttachment item) async {
    try {
      final player = _ensurePlayer();
      if (_playingId == item.id) {
        await player.stop();
        if (mounted) setState(() => _playingId = null);
        return;
      }
      await player.stop();
      await player.play(DeviceFileSource(item.path));
      if (mounted) setState(() => _playingId = item.id);
    } on MissingPluginException {
      if (!mounted) return;
      DHelperFunctions.showSnackBar(
        title: 'Audio Player',
        message: 'Restart the app cleanly to activate audio playback.',
        icon: Icons.mic_none_rounded,
        context: context,
        bgColor: DColors.warmAmber,
      );
    }
  }

  void _previewImage(NoteAttachment item) {
    showDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.black,
        insetPadding: const EdgeInsets.all(DSizes.md),
        child: Stack(
          children: [
            InteractiveViewer(
              child: Image.file(
                File(item.path),
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) => const Center(
                  child: Icon(
                    Icons.broken_image_outlined,
                    color: DColors.white,
                    size: 48,
                  ),
                ),
              ),
            ),
            Positioned(
              top: 8,
              right: 8,
              child: IconButton(
                icon: const Icon(Icons.close_rounded, color: DColors.white),
                onPressed: () => Navigator.pop(ctx),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDuration(int? ms) {
    final seconds = ((ms ?? 0) / 1000).round();
    final mins = (seconds ~/ 60).toString().padLeft(2, '0');
    final secs = (seconds % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  @override
  Widget build(BuildContext context) {
    if (widget.attachments.isEmpty) return const SizedBox.shrink();
    final isDark = DHelperFunctions.isDarkMode(context);

    final visualItems = widget.attachments
        .where((a) => a.type != NoteAttachmentType.audio)
        .toList();
    final audioItems = widget.attachments
        .where((a) => a.type == NoteAttachmentType.audio)
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (visualItems.isNotEmpty)
          SizedBox(
            height: 86,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: visualItems.length,
              separatorBuilder: (_, _) => const SizedBox(width: DSizes.xs),
              itemBuilder: (context, index) {
                final item = visualItems[index];
                return Stack(
                  children: [
                    GestureDetector(
                      onTap: () => _previewImage(item),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(
                          DSizes.borderRadiusMd,
                        ),
                        child: Container(
                          width: 86,
                          height: 86,
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: isDark
                                  ? DColors.darkBorder
                                  : DColors.lightBorder,
                              width: DSizes.hairlineBorder,
                            ),
                            borderRadius: BorderRadius.circular(
                              DSizes.borderRadiusMd,
                            ),
                          ),
                          child: Image.file(
                            File(item.path),
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => const Icon(
                              Icons.broken_image_outlined,
                              size: 24,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 4,
                      right: 4,
                      child: GestureDetector(
                        onTap: () => widget.onRemove(item),
                        child: Container(
                          padding: const EdgeInsets.all(2),
                          decoration: const BoxDecoration(
                            color: Colors.black54,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.close_rounded,
                            size: 14,
                            color: DColors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        if (audioItems.isNotEmpty) ...[
          if (visualItems.isNotEmpty) const SizedBox(height: DSizes.xs),
          Wrap(
            spacing: DSizes.xs,
            runSpacing: DSizes.xs,
            children: audioItems.map((item) {
              final isPlaying = _playingId == item.id;
              return Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: DSizes.sm,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: isDark ? DColors.cardDark : DColors.cardLight,
                  borderRadius: BorderRadius.circular(DSizes.borderRadiusMd),
                  border: Border.all(
                    color: isDark ? DColors.darkBorder : DColors.lightBorder,
                    width: DSizes.hairlineBorder,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(
                        minWidth: 28,
                        minHeight: 28,
                      ),
                      icon: Icon(
                        isPlaying
                            ? Icons.stop_rounded
                            : Icons.play_arrow_rounded,
                        color: DColors.primary,
                      ),
                      onPressed: () => _toggleAudio(item),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Voice · ${_formatDuration(item.durationMs)}',
                      style: Theme.of(context).textTheme.labelMedium,
                    ),
                    const SizedBox(width: 6),
                    GestureDetector(
                      onTap: () => widget.onRemove(item),
                      child: const Icon(Icons.close_rounded, size: 16),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
        const SizedBox(height: DSizes.sm),
      ],
    );
  }
}

/// Modal bottom sheet to record a voice clip and return a [NoteAttachment].
Future<NoteAttachment?> showVoiceRecorderSheet(BuildContext context) {
  return showAppSheet<NoteAttachment>(
    context: context,
    builder: (ctx) => const _VoiceRecorderSheet(),
  );
}

class _VoiceRecorderSheet extends StatefulWidget {
  const _VoiceRecorderSheet();

  @override
  State<_VoiceRecorderSheet> createState() => _VoiceRecorderSheetState();
}

class _VoiceRecorderSheetState extends State<_VoiceRecorderSheet> {
  final AudioRecorder _recorder = AudioRecorder();
  bool _isRecording = false;
  String? _path;
  int _elapsedMs = 0;
  Timer? _timer;
  String? _error;

  @override
  void initState() {
    super.initState();
    _startRecording();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _recorder.dispose();
    super.dispose();
  }

  Future<void> _startRecording() async {
    try {
      final hasPermission = await _recorder.hasPermission();
      if (!hasPermission) {
        if (mounted) {
          setState(() => _error = 'Microphone permission is required.');
        }
        return;
      }
      final path = await NoteMediaService().allocateAudioPath();
      await _recorder.start(
        const RecordConfig(encoder: AudioEncoder.aacLc),
        path: path,
      );
      if (!mounted) return;
      setState(() {
        _path = path;
        _isRecording = true;
      });
      _timer = Timer.periodic(const Duration(milliseconds: 250), (_) {
        if (mounted) setState(() => _elapsedMs += 250);
      });
    } catch (_) {
      if (mounted) setState(() => _error = 'Could not start recording.');
    }
  }

  Future<void> _stopAndSave() async {
    _timer?.cancel();
    final savedPath = await _recorder.stop() ?? _path;
    if (!mounted) return;
    if (savedPath == null) {
      Navigator.pop(context);
      return;
    }
    Navigator.pop(
      context,
      NoteAttachment(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        type: NoteAttachmentType.audio,
        path: savedPath,
        createdAt: DateTime.now().toIso8601String(),
        durationMs: _elapsedMs,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final seconds = (_elapsedMs / 1000).floor();
    final label =
        '${(seconds ~/ 60).toString().padLeft(2, '0')}:${(seconds % 60).toString().padLeft(2, '0')}';

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        DSizes.md,
        DSizes.xs,
        DSizes.md,
        DSizes.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Voice Recording',
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: DSizes.md),
          if (_error != null)
            Text(
              _error!,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: DColors.terracotta),
            )
          else ...[
            Icon(
              Icons.mic_rounded,
              size: 42,
              color: _isRecording ? DColors.terracotta : DColors.primary,
            ),
            const SizedBox(height: DSizes.xs),
            Text(
              label,
              style: Theme.of(context).textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: DSizes.md),
            DButton(
              btnTitle: 'Stop & Attach',
              icon: Icons.stop_rounded,
              width: double.infinity,
              onTap: _isRecording ? _stopAndSave : () {},
            ),
          ],
        ],
      ),
    );
  }
}
