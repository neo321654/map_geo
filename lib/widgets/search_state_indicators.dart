import 'package:flutter/material.dart';

/// Loading indicator widget for search operations
class SearchLoadingIndicator extends StatelessWidget {
  final String? message;
  final double size;
  final Color? color;
  final double strokeWidth;

  const SearchLoadingIndicator({
    super.key,
    this.message,
    this.size = 16.0,
    this.color,
    this.strokeWidth = 2.0,
  });

  @override
  Widget build(BuildContext context) {
    final indicator = SizedBox(
      width: size,
      height: size,
      child: CircularProgressIndicator(
        strokeWidth: strokeWidth,
        valueColor: color != null 
            ? AlwaysStoppedAnimation<Color>(color!)
            : null,
      ),
    );

    if (message != null) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          indicator,
          const SizedBox(width: 8),
          Text(
            message!,
            style: TextStyle(
              fontSize: size * 0.875, // Proportional text size
              color: color,
            ),
          ),
        ],
      );
    }

    return indicator;
  }
}

/// Error indicator widget for search operations
class SearchErrorIndicator extends StatelessWidget {
  final String message;
  final IconData? icon;
  final Color? color;
  final VoidCallback? onRetry;
  final double iconSize;
  final TextStyle? textStyle;

  const SearchErrorIndicator({
    super.key,
    required this.message,
    this.icon,
    this.color,
    this.onRetry,
    this.iconSize = 16.0,
    this.textStyle,
  });

  @override
  Widget build(BuildContext context) {
    final errorColor = color ?? Colors.red[600];
    final actualIcon = icon ?? Icons.error_outline;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          actualIcon,
          color: errorColor,
          size: iconSize,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            message,
            style: textStyle ?? TextStyle(
              color: errorColor,
              fontSize: iconSize * 0.875,
            ),
          ),
        ),
        if (onRetry != null) ...[
          const SizedBox(width: 8),
          InkWell(
            onTap: onRetry,
            child: Icon(
              Icons.refresh,
              color: errorColor,
              size: iconSize,
            ),
          ),
        ],
      ],
    );
  }
}

/// Empty state indicator for when no results are found
class SearchEmptyIndicator extends StatelessWidget {
  final String? message;
  final IconData? icon;
  final Color? color;
  final double iconSize;
  final TextStyle? textStyle;

  const SearchEmptyIndicator({
    super.key,
    this.message,
    this.icon,
    this.color,
    this.iconSize = 16.0,
    this.textStyle,
  });

  @override
  Widget build(BuildContext context) {
    final emptyColor = color ?? Colors.grey[600];
    final actualIcon = icon ?? Icons.search_off;
    final actualMessage = message ?? 'No results found';

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          actualIcon,
          color: emptyColor,
          size: iconSize,
        ),
        const SizedBox(width: 8),
        Text(
          actualMessage,
          style: textStyle ?? TextStyle(
            color: emptyColor,
            fontSize: iconSize * 0.875,
          ),
        ),
      ],
    );
  }
}

/// Animated state transition widget
class AnimatedSearchStateIndicator extends StatefulWidget {
  final Widget child;
  final Duration duration;
  final Curve curve;

  const AnimatedSearchStateIndicator({
    super.key,
    required this.child,
    this.duration = const Duration(milliseconds: 300),
    this.curve = Curves.easeInOut,
  });

  @override
  State<AnimatedSearchStateIndicator> createState() => 
      _AnimatedSearchStateIndicatorState();
}

class _AnimatedSearchStateIndicatorState 
    extends State<AnimatedSearchStateIndicator>
    with SingleTickerProviderStateMixin {
  
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: widget.duration,
      vsync: this,
    );
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: widget.curve,
    ));
    
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(AnimatedSearchStateIndicator oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.child.runtimeType != widget.child.runtimeType) {
      _controller.reset();
      _controller.forward();
    }
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: widget.child,
    );
  }
}

/// Composite widget that shows appropriate state indicator
class SearchStateWidget extends StatelessWidget {
  final bool isLoading;
  final String? errorMessage;
  final bool isEmpty;
  final String? loadingMessage;
  final String? emptyMessage;
  final VoidCallback? onRetry;
  final bool animated;

  const SearchStateWidget({
    super.key,
    required this.isLoading,
    this.errorMessage,
    required this.isEmpty,
    this.loadingMessage,
    this.emptyMessage,
    this.onRetry,
    this.animated = true,
  });

  @override
  Widget build(BuildContext context) {
    Widget child;

    if (isLoading) {
      child = SearchLoadingIndicator(
        message: loadingMessage ?? 'Searching...',
      );
    } else if (errorMessage != null) {
      child = SearchErrorIndicator(
        message: errorMessage!,
        onRetry: onRetry,
      );
    } else if (isEmpty) {
      child = SearchEmptyIndicator(
        message: emptyMessage,
      );
    } else {
      child = const SizedBox.shrink();
    }

    if (animated) {
      return AnimatedSearchStateIndicator(child: child);
    }

    return child;
  }
}

/// Overlay widget for showing search states over other content
class SearchStateOverlay extends StatelessWidget {
  final Widget child;
  final bool isLoading;
  final String? errorMessage;
  final VoidCallback? onRetry;
  final Color? overlayColor;
  final double overlayOpacity;

  const SearchStateOverlay({
    super.key,
    required this.child,
    required this.isLoading,
    this.errorMessage,
    this.onRetry,
    this.overlayColor,
    this.overlayOpacity = 0.7,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        child,
        if (isLoading || errorMessage != null)
          Positioned.fill(
            child: Container(
              color: (overlayColor ?? Colors.white).withOpacity(overlayOpacity),
              child: Center(
                child: SearchStateWidget(
                  isLoading: isLoading,
                  errorMessage: errorMessage,
                  isEmpty: false,
                  onRetry: onRetry,
                ),
              ),
            ),
          ),
      ],
    );
  }
}