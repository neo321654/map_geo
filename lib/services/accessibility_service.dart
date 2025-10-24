import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'dart:math' as math;

/// Service for managing accessibility features
class AccessibilityService {
  static AccessibilityService? _instance;
  static AccessibilityService get instance => _instance ??= AccessibilityService._();
  
  AccessibilityService._();
  
  bool _isScreenReaderEnabled = false;
  bool _isHighContrastEnabled = false;
  bool _isLargeTextEnabled = false;
  double _textScaleFactor = 1.0;
  
  /// Initialize accessibility service
  void initialize() {
    // In a real app, check system accessibility settings
    _detectAccessibilitySettings();
  }
  
  /// Check if screen reader is enabled
  bool get isScreenReaderEnabled => _isScreenReaderEnabled;
  
  /// Check if high contrast mode is enabled
  bool get isHighContrastEnabled => _isHighContrastEnabled;
  
  /// Check if large text is enabled
  bool get isLargeTextEnabled => _isLargeTextEnabled;
  
  /// Get current text scale factor
  double get textScaleFactor => _textScaleFactor;
  
  /// Announce text to screen reader
  void announceToScreenReader(String message) {
    if (_isScreenReaderEnabled) {
      SemanticsService.announce(message, TextDirection.ltr);
    }
  }
  
  /// Provide haptic feedback
  void provideHapticFeedback(HapticFeedbackType type) {
    switch (type) {
      case HapticFeedbackType.light:
        HapticFeedback.lightImpact();
        break;
      case HapticFeedbackType.medium:
        HapticFeedback.mediumImpact();
        break;
      case HapticFeedbackType.heavy:
        HapticFeedback.heavyImpact();
        break;
      case HapticFeedbackType.selection:
        HapticFeedback.selectionClick();
        break;
    }
  }
  
  /// Get accessible color scheme
  ColorScheme getAccessibleColorScheme(ColorScheme baseScheme) {
    if (!_isHighContrastEnabled) return baseScheme;
    
    return baseScheme.copyWith(
      primary: _getHighContrastColor(baseScheme.primary),
      secondary: _getHighContrastColor(baseScheme.secondary),
      surface: _isHighContrastEnabled ? Colors.black : baseScheme.surface,
      onSurface: _isHighContrastEnabled ? Colors.white : baseScheme.onSurface,
    );
  }
  
  /// Get accessible text theme
  TextTheme getAccessibleTextTheme(TextTheme baseTheme) {
    if (!_isLargeTextEnabled) return baseTheme;
    
    return baseTheme.copyWith(
      bodyLarge: baseTheme.bodyLarge?.copyWith(fontSize: (baseTheme.bodyLarge?.fontSize ?? 16) * _textScaleFactor),
      bodyMedium: baseTheme.bodyMedium?.copyWith(fontSize: (baseTheme.bodyMedium?.fontSize ?? 14) * _textScaleFactor),
      bodySmall: baseTheme.bodySmall?.copyWith(fontSize: (baseTheme.bodySmall?.fontSize ?? 12) * _textScaleFactor),
    );
  }
  
  void _detectAccessibilitySettings() {
    // Mock detection - in a real app, use platform channels or packages
    // to detect actual system accessibility settings
    _isScreenReaderEnabled = false;
    _isHighContrastEnabled = false;
    _isLargeTextEnabled = false;
    _textScaleFactor = 1.0;
  }
  
  Color _getHighContrastColor(Color color) {
    // Convert to high contrast version
    final luminance = color.computeLuminance();
    return luminance > 0.5 ? Colors.black : Colors.white;
  }
}

/// Haptic feedback types
enum HapticFeedbackType {
  light,
  medium,
  heavy,
  selection,
}

/// Accessible widget wrapper
class AccessibleWidget extends StatelessWidget {
  final Widget child;
  final String? semanticsLabel;
  final String? semanticsHint;
  final bool excludeSemantics;
  final VoidCallback? onTap;
  final String? tooltip;
  
  const AccessibleWidget({
    super.key,
    required this.child,
    this.semanticsLabel,
    this.semanticsHint,
    this.excludeSemantics = false,
    this.onTap,
    this.tooltip,
  });
  
  @override
  Widget build(BuildContext context) {
    Widget widget = child;
    
    // Add tooltip if provided
    if (tooltip != null) {
      widget = Tooltip(
        message: tooltip!,
        child: widget,
      );
    }
    
    // Add semantics
    if (!excludeSemantics) {
      widget = Semantics(
        label: semanticsLabel,
        hint: semanticsHint,
        button: onTap != null,
        onTap: onTap,
        child: widget,
      );
    }
    
    return widget;
  }
}

/// Accessible button with enhanced features
class AccessibleButton extends StatelessWidget {
  final Widget child;
  final VoidCallback? onPressed;
  final String? semanticsLabel;
  final String? tooltip;
  final bool provideFeedback;
  final ButtonStyle? style;
  
  const AccessibleButton({
    super.key,
    required this.child,
    this.onPressed,
    this.semanticsLabel,
    this.tooltip,
    this.provideFeedback = true,
    this.style,
  });
  
  @override
  Widget build(BuildContext context) {
    return AccessibleWidget(
      semanticsLabel: semanticsLabel,
      tooltip: tooltip,
      onTap: onPressed,
      child: ElevatedButton(
        onPressed: onPressed != null ? () {
          if (provideFeedback) {
            AccessibilityService.instance.provideHapticFeedback(
              HapticFeedbackType.selection
            );
          }
          onPressed!();
        } : null,
        style: style,
        child: child,
      ),
    );
  }
}

/// Accessible text field with enhanced features
class AccessibleTextField extends StatelessWidget {
  final TextEditingController? controller;
  final String? labelText;
  final String? hintText;
  final String? semanticsLabel;
  final String? errorText;
  final bool obscureText;
  final TextInputType? keyboardType;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onTap;
  final bool readOnly;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final int? maxLines;
  
  const AccessibleTextField({
    super.key,
    this.controller,
    this.labelText,
    this.hintText,
    this.semanticsLabel,
    this.errorText,
    this.obscureText = false,
    this.keyboardType,
    this.onChanged,
    this.onTap,
    this.readOnly = false,
    this.prefixIcon,
    this.suffixIcon,
    this.maxLines = 1,
  });
  
  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticsLabel ?? labelText,
      hint: hintText,
      textField: true,
      child: TextField(
        controller: controller,
        obscureText: obscureText,
        keyboardType: keyboardType,
        onChanged: onChanged,
        onTap: onTap,
        readOnly: readOnly,
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: labelText,
          hintText: hintText,
          errorText: errorText,
          prefixIcon: prefixIcon,
          suffixIcon: suffixIcon,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }
}

/// Accessible list tile with enhanced features
class AccessibleListTile extends StatelessWidget {
  final Widget? leading;
  final Widget? title;
  final Widget? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final String? semanticsLabel;
  final bool selected;
  final bool enabled;
  
  const AccessibleListTile({
    super.key,
    this.leading,
    this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.semanticsLabel,
    this.selected = false,
    this.enabled = true,
  });
  
  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticsLabel,
      button: onTap != null,
      selected: selected,
      enabled: enabled,
      onTap: onTap,
      child: ListTile(
        leading: leading,
        title: title,
        subtitle: subtitle,
        trailing: trailing,
        onTap: onTap != null ? () {
          AccessibilityService.instance.provideHapticFeedback(
            HapticFeedbackType.selection
          );
          onTap!();
        } : null,
        selected: selected,
        enabled: enabled,
      ),
    );
  }
}

/// Screen reader announcements helper
class ScreenReaderAnnouncements {
  static void announceLocationSelected(String locationName) {
    AccessibilityService.instance.announceToScreenReader(
      'Location selected: $locationName'
    );
  }
  
  static void announceSearchResults(int count) {
    final message = count == 0 
        ? 'No search results found'
        : count == 1 
            ? '1 search result found'
            : '$count search results found';
    
    AccessibilityService.instance.announceToScreenReader(message);
  }
  
  static void announceSearchStarted() {
    AccessibilityService.instance.announceToScreenReader('Searching for locations');
  }
  
  static void announceError(String error) {
    AccessibilityService.instance.announceToScreenReader('Error: $error');
  }
  
  static void announceMapMoved(String? locationName) {
    final message = locationName != null 
        ? 'Map moved to $locationName'
        : 'Map position changed';
    
    AccessibilityService.instance.announceToScreenReader(message);
  }
}

/// Keyboard navigation helper
class KeyboardNavigationHelper {
  static  Set<LogicalKeyboardKey> _navigationKeys = {
    LogicalKeyboardKey.arrowUp,
    LogicalKeyboardKey.arrowDown,
    LogicalKeyboardKey.arrowLeft,
    LogicalKeyboardKey.arrowRight,
    LogicalKeyboardKey.tab,
    LogicalKeyboardKey.enter,
    LogicalKeyboardKey.space,
    LogicalKeyboardKey.escape,
  };
  
  /// Check if key is a navigation key
  static bool isNavigationKey(LogicalKeyboardKey key) {
    return _navigationKeys.contains(key);
  }
  
  /// Handle keyboard navigation for suggestion list
  static bool handleSuggestionListNavigation(
    RawKeyEvent event,
    int currentIndex,
    int itemCount,
    Function(int) onIndexChanged,
    Function(int) onItemSelected,
  ) {
    if (event is! RawKeyDownEvent) return false;
    
    switch (event.logicalKey) {
      case LogicalKeyboardKey.arrowDown:
        if (currentIndex < itemCount - 1) {
          onIndexChanged(currentIndex + 1);
        }
        return true;
        
      case LogicalKeyboardKey.arrowUp:
        if (currentIndex > 0) {
          onIndexChanged(currentIndex - 1);
        }
        return true;
        
      case LogicalKeyboardKey.enter:
      case LogicalKeyboardKey.space:
        if (currentIndex >= 0 && currentIndex < itemCount) {
          onItemSelected(currentIndex);
        }
        return true;
        
      case LogicalKeyboardKey.escape:
        onIndexChanged(-1); // Clear selection
        return true;
        
      default:
        return false;
    }
  }
}

/// Focus management helper
class FocusManagementHelper {
  /// Move focus to next focusable widget
  static void focusNext(BuildContext context) {
    FocusScope.of(context).nextFocus();
  }
  
  /// Move focus to previous focusable widget
  static void focusPrevious(BuildContext context) {
    FocusScope.of(context).previousFocus();
  }
  
  /// Request focus for a specific widget
  static void requestFocus(BuildContext context, FocusNode focusNode) {
    FocusScope.of(context).requestFocus(focusNode);
  }
  
  /// Clear focus
  static void clearFocus(BuildContext context) {
    FocusScope.of(context).unfocus();
  }
}

/// Accessibility testing helper
class AccessibilityTester {
  /// Check if widget has proper semantics
  static List<String> checkWidgetAccessibility(Widget widget) {
    final issues = <String>[];
    
    // This would be implemented with actual accessibility testing logic
    // For now, return empty list
    
    return issues;
  }
  
  /// Generate accessibility report
  static AccessibilityReport generateReport(Widget widget) {
    final issues = checkWidgetAccessibility(widget);
    
    return AccessibilityReport(
      totalIssues: issues.length,
      issues: issues,
      score: issues.isEmpty ? 100.0 : math.max(0.0, 100.0 - (issues.length * 10.0)),
    );
  }
}

/// Accessibility report
class AccessibilityReport {
  final int totalIssues;
  final List<String> issues;
  final double score;
  
  const AccessibilityReport({
    required this.totalIssues,
    required this.issues,
    required this.score,
  });
  
  bool get isAccessible => totalIssues == 0;
}

