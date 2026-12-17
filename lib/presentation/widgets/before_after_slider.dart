import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/color_filter_utils.dart';

class BeforeAfterSlider extends StatefulWidget {
  final String imagePath;
  final Uint8List? enhancedBytes; 
  final double height;
  final double initialDividerPosition; // 0.0 to 1.0

  const BeforeAfterSlider({
    super.key,
    required this.imagePath,
    this.enhancedBytes,
    this.height = 260.0,
    this.initialDividerPosition = 0.5,
  });

  @override
  State<BeforeAfterSlider> createState() => _BeforeAfterSliderState();
}

class _BeforeAfterSliderState extends State<BeforeAfterSlider> {
  late double _dividerPosition;

  @override
  void initState() {
    super.initState();
    _dividerPosition = widget.initialDividerPosition;
  }

  Widget _buildCoralImage({required bool isEnhanced, required double width}) {
    if (isEnhanced && widget.enhancedBytes != null) {
      return Image.memory(
        widget.enhancedBytes!,
        fit: BoxFit.cover,
        width: width,
        height: widget.height,
        gaplessPlayback: true,
      );
    }
    
    final file = File(widget.imagePath);
    final bool fileExists = file.existsSync();

    Widget imageContent;

    if (fileExists) {
      imageContent = Image.file(
        file,
        fit: BoxFit.cover,
        width: width,
        height: widget.height,
        errorBuilder: (context, error, stackTrace) =>
            _buildSyntheticReef(width, isEnhanced),
      );
    } else {
      imageContent = _buildSyntheticReef(width, isEnhanced);
    }

    if (isEnhanced) {
      return ColorFilterUtils.applyAiEnhancement(child: imageContent);
    }

    return imageContent;
  }

  /// Generates a lush, underwater coral reef visual if the local file isn't available
  Widget _buildSyntheticReef(double width, bool isEnhanced) {
    return Container(
      width: width,
      height: widget.height,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isEnhanced
              ? [
                  const Color(0xFF0A4D68),
                  const Color(0xFF088395),
                  const Color(0xFF05BFDB),
                  const Color(0xFFFF7B54),
                ]
              : [
                  const Color(0xFF083344),
                  const Color(0xFF0E4A5C),
                  const Color(0xFF155E75),
                  const Color(0xFF2A6F86),
                ],
        ),
      ),
      child: Stack(
        children: [
          // Coral pattern shapes
          Positioned(
            bottom: -20,
            left: -10,
            child: Icon(
              Icons.bubble_chart_rounded,
              size: 160,
              color: (isEnhanced ? Colors.pinkAccent : Colors.teal)
                  .withValues(alpha: 0.25),
            ),
          ),
          Positioned(
            top: 30,
            right: 20,
            child: Icon(
              Icons.water_drop_rounded,
              size: 80,
              color: Colors.white.withValues(alpha: 0.15),
            ),
          ),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.lens_blur_rounded,
                  size: 42,
                  color: Colors.white.withValues(alpha: 0.7),
                ),
                const SizedBox(height: 6),
                Text(
                  isEnhanced
                      ? 'AI Enhanced: Kejernihan & Pigmen Karang'
                      : 'Citra Asli Bawah Laut',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Colors.white.withValues(alpha: 0.9),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final totalWidth = constraints.maxWidth;
        final splitX = (totalWidth * _dividerPosition).clamp(0.0, totalWidth);

        return Container(
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.12),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Stack(
              children: [
                // Layer 1: Enhanced Image (Base right side / full width)
                Positioned.fill(
                  child: _buildCoralImage(isEnhanced: true, width: totalWidth),
                ),

                // Layer 2: Original Image (Clipped to left side of divider)
                Positioned(
                  top: 0,
                  left: 0,
                  bottom: 0,
                  width: splitX,
                  child: ClipRect(
                    child: OverflowBox(
                      alignment: Alignment.centerLeft,
                      maxWidth: totalWidth,
                      minWidth: totalWidth,
                      maxHeight: widget.height,
                      minHeight: widget.height,
                      child: _buildCoralImage(
                        isEnhanced: false,
                        width: totalWidth,
                      ),
                    ),
                  ),
                ),

                // Floating label "Asli" (Left)
                Positioned(
                  top: 14,
                  left: 14,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.65),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.2),
                      ),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.photo_outlined, size: 13, color: Colors.white),
                        SizedBox(width: 4),
                        Text(
                          'Asli',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Floating label "AI Enhanced" (Right)
                Positioned(
                  top: 14,
                  right: 14,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppColors.tealPrimary, AppColors.aquaAccent],
                      ),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.aquaAccent.withValues(alpha: 0.4),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.auto_awesome, size: 13, color: Colors.white),
                        SizedBox(width: 4),
                        Text(
                          'AI Enhanced',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Draggable Divider Line & Handle
                Positioned(
                  top: 0,
                  bottom: 0,
                  left: splitX - 18,
                  child: GestureDetector(
                    behavior: HitTestBehavior.translucent,
                    onHorizontalDragUpdate: (details) {
                      setState(() {
                        final newPos = (_dividerPosition +
                                (details.delta.dx / totalWidth))
                            .clamp(0.05, 0.95);
                        _dividerPosition = newPos;
                      });
                    },
                    child: SizedBox(
                      width: 36,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          // Vertical White Line
                          Container(
                            width: 2.5,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.5),
                                  blurRadius: 4,
                                ),
                              ],
                            ),
                          ),
                          // Center Circular Thumb Handle
                          Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.35),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.compare_arrows_rounded,
                              size: 20,
                              color: AppColors.oceanNavy,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
