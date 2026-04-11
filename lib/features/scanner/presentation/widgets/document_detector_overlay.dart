import 'package:flutter/material.dart';

class DocumentDetectorOverlay extends StatelessWidget {
  const DocumentDetectorOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: CustomPaint(
        painter: _DocumentDetectorPainter(),
        child: Container(
          width: MediaQuery.of(context).size.width * 0.85,
          height: MediaQuery.of(context).size.height * 0.6,
        ),
      ),
    );
  }
}

class _DocumentDetectorPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.3)
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;

    // Draw document outline with rounded corners
    final rect = Rect.fromLTWH(0, 0, size.width, size.height);
    final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(12));
    
    canvas.drawRRect(rrect, paint);

    // Draw corner markers
    final markerLength = 30.0;
    final markerPaint = Paint()
      ..color = Colors.blue
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke;

    // Top-left corner
    canvas.drawLine(
      Offset(0, markerLength),
      Offset(0, 0),
      markerPaint,
    );
    canvas.drawLine(
      Offset(0, 0),
      Offset(markerLength, 0),
      markerPaint,
    );

    // Top-right corner
    canvas.drawLine(
      Offset(size.width - markerLength, 0),
      Offset(size.width, 0),
      markerPaint,
    );
    canvas.drawLine(
      Offset(size.width, 0),
      Offset(size.width, markerLength),
      markerPaint,
    );

    // Bottom-left corner
    canvas.drawLine(
      Offset(0, size.height - markerLength),
      Offset(0, size.height),
      markerPaint,
    );
    canvas.drawLine(
      Offset(0, size.height),
      Offset(markerLength, size.height),
      markerPaint,
    );

    // Bottom-right corner
    canvas.drawLine(
      Offset(size.width - markerLength, size.height),
      Offset(size.width, size.height),
      markerPaint,
    );
    canvas.drawLine(
      Offset(size.width, size.height - markerLength),
      Offset(size.width, size.height),
      markerPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
