import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

enum AnimatedIconType {
  cart,
  heart,
  fire,
  notification,
  category,
  delivery,
  star,
  search,
  sparkle,
  success,
}

class AnimatedIconWidget extends StatefulWidget {
  final AnimatedIconType type;
  final double size;
  final Color? color;
  final String? animatedGifUrl;

  const AnimatedIconWidget({
    super.key,
    required this.type,
    this.size = 28.0,
    this.color,
    this.animatedGifUrl,
  });

  @override
  State<AnimatedIconWidget> createState() => _AnimatedIconWidgetState();
}

class _AnimatedIconWidgetState extends State<AnimatedIconWidget> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _rotationAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    _scaleAnimation = Tween<double>(begin: 0.92, end: 1.1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    _rotationAnimation = Tween<double>(begin: -0.06, end: 0.06).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  IconData _getIconData() {
    switch (widget.type) {
      case AnimatedIconType.cart:
        return Icons.shopping_cart_rounded;
      case AnimatedIconType.heart:
        return Icons.favorite_rounded;
      case AnimatedIconType.fire:
        return Icons.local_fire_department_rounded;
      case AnimatedIconType.notification:
        return Icons.notifications_active_rounded;
      case AnimatedIconType.category:
        return Icons.grid_view_rounded;
      case AnimatedIconType.delivery:
        return Icons.local_shipping_rounded;
      case AnimatedIconType.star:
        return Icons.star_rounded;
      case AnimatedIconType.search:
        return Icons.search_rounded;
      case AnimatedIconType.sparkle:
        return Icons.auto_awesome_rounded;
      case AnimatedIconType.success:
        return Icons.check_circle_rounded;
    }
  }

  Color _getDefaultColor() {
    switch (widget.type) {
      case AnimatedIconType.cart:
        return AppColors.primary;
      case AnimatedIconType.heart:
        return Colors.redAccent;
      case AnimatedIconType.fire:
        return Colors.orangeAccent;
      case AnimatedIconType.notification:
        return Colors.amber.shade700;
      case AnimatedIconType.category:
        return AppColors.primary;
      case AnimatedIconType.delivery:
        return Colors.green;
      case AnimatedIconType.star:
        return Colors.amber;
      case AnimatedIconType.search:
        return AppColors.primary;
      case AnimatedIconType.sparkle:
        return Colors.purpleAccent;
      case AnimatedIconType.success:
        return Colors.green;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.animatedGifUrl != null && widget.animatedGifUrl!.isNotEmpty) {
      return Image.network(
        widget.animatedGifUrl!,
        width: widget.size,
        height: widget.size,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => _buildFallbackIcon(),
      );
    }

    return _buildFallbackIcon();
  }

  Widget _buildFallbackIcon() {
    final iconColor = widget.color ?? _getDefaultColor();

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: Transform.rotate(
            angle: widget.type == AnimatedIconType.notification ? _rotationAnimation.value : 0.0,
            child: Container(
              padding: EdgeInsets.all(widget.size * 0.15),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: iconColor.withValues(alpha: 0.12),
                boxShadow: [
                  BoxShadow(
                    color: iconColor.withValues(alpha: 0.2),
                    blurRadius: 8 * _scaleAnimation.value,
                    spreadRadius: 1 * _scaleAnimation.value,
                  )
                ],
              ),
              child: Icon(
                _getIconData(),
                size: widget.size,
                color: iconColor,
              ),
            ),
          ),
        );
      },
    );
  }
}
