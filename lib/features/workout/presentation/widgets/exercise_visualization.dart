import 'package:flutter/material.dart';
import '../models/exercise_visualization_config.dart';
import '../models/exercise_visualization_layout.dart';
import '../cache/exercise_visualization_cache.dart';
import '../renderers/exercise_renderer.dart';
import '../renderers/exercise_renderer_resolver.dart';
import '../renderers/skeleton_renderer.dart';
import '../renderers/webp_renderer.dart';
import '../renderers/png_renderer.dart';

class ExerciseVisualization extends StatefulWidget {
  final String exerciseId;
  final String exerciseName;
  final double height;
  final ExerciseVisualizationLayout layout;
  final ColorScheme? overrideColors;

  const ExerciseVisualization({
    super.key,
    required this.exerciseId,
    required this.exerciseName,
    this.height = 220,
    this.layout = ExerciseVisualizationLayout.dualPanel,
    this.overrideColors,
  });

  @override
  State<ExerciseVisualization> createState() => _ExerciseVisualizationState();
}

class _ExerciseVisualizationState extends State<ExerciseVisualization> {
  final _resolver = ExerciseRendererResolver();
  final _cache = ExerciseVisualizationCache();
  ExerciseRenderer? _currentRenderer;
  ExerciseRenderer? _nextRenderer;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadRenderer();
  }

  @override
  void didUpdateWidget(covariant ExerciseVisualization oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.exerciseId != widget.exerciseId) {
      _loadRenderer();
    }
  }

  Future<void> _loadRenderer() async {
    try {
      final config =
          await _resolver.resolve(widget.exerciseId, widget.exerciseName);
      final renderer = _buildRenderer(config);
      _cache.put(widget.exerciseId, renderer);
      if (mounted) {
        setState(() {
          _nextRenderer = renderer;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _nextRenderer = _buildFallbackRenderer();
          _loading = false;
        });
      }
    }
  }

  ExerciseRenderer _buildRenderer(ExerciseVisualizationConfig config) {
    final cached = _cache.get(widget.exerciseId);
    if (cached != null) return cached;

    switch (config.type) {
      case RendererType.webp:
        return WebpRenderer(
          assetPath: config.assetPath ?? '',
          exerciseId: config.exerciseId ?? widget.exerciseId,
          exerciseName: config.exerciseName ?? widget.exerciseName,
        );
      case RendererType.skeleton:
        return _buildSkeletonRenderer();
      case RendererType.png:
        return PngRenderer(
          assetPath: config.assetPath ?? '',
          exerciseId: config.exerciseId ?? widget.exerciseId,
          exerciseName: config.exerciseName ?? widget.exerciseName,
        );
    }
  }

  ExerciseRenderer _buildSkeletonRenderer() {
    return SkeletonRenderer(
      exerciseId: widget.exerciseId,
      exerciseName: widget.exerciseName,
    );
  }

  ExerciseRenderer _buildFallbackRenderer() {
    return _buildSkeletonRenderer();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return SizedBox(
        height: widget.height,
        child: const Center(child: CircularProgressIndicator()),
      );
    }

    final previous = _currentRenderer;
    final next = _nextRenderer;
    _currentRenderer = next;

    if (previous == null) {
      return _buildRendererWidget(next!);
    }

    return AnimatedCrossFade(
      duration: widget.layout == ExerciseVisualizationLayout.dualPanel
          ? const Duration(milliseconds: 300)
          : const Duration(milliseconds: 200),
      firstChild: _buildRendererWidget(previous),
      secondChild: _buildRendererWidget(next!),
      crossFadeState: CrossFadeState.showSecond,
    );
  }

  Widget _buildRendererWidget(ExerciseRenderer renderer) {
    return SizedBox(
      height: widget.height,
      child: renderer.build(
        context,
        height: widget.height,
        overrideColors: widget.overrideColors,
      ),
    );
  }
}
