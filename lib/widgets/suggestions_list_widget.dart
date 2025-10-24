import 'package:flutter/material.dart';
import '../models/search_suggestion.dart';
import '../managers/location_search_manager.dart';

/// Widget that displays search suggestions in a dropdown list
class SuggestionsListWidget extends StatelessWidget {
  /// Location search manager to get suggestions from
  final LocationSearchManager searchManager;
  
  /// Callback when a suggestion is selected
  final Function(SearchSuggestion) onSuggestionSelected;
  
  /// Custom styling for the suggestions container
  final BoxDecoration? decoration;
  
  /// Custom styling for suggestion items
  final TextStyle? suggestionTextStyle;
  
  /// Custom styling for subtitle text
  final TextStyle? subtitleTextStyle;
  
  /// Whether to show loading indicator
  final bool showLoadingIndicator;
  
  /// Whether to show error messages
  final bool showErrorMessages;
  
  /// Custom error widget builder
  final Widget Function(String errorMessage)? errorBuilder;
  
  /// Custom loading widget builder
  final Widget Function()? loadingBuilder;
  
  /// Custom empty state widget builder
  final Widget Function()? emptyBuilder;

  const SuggestionsListWidget({
    super.key,
    required this.searchManager,
    required this.onSuggestionSelected,
    this.decoration,
    this.suggestionTextStyle,
    this.subtitleTextStyle,
    this.showLoadingIndicator = true,
    this.showErrorMessages = true,
    this.errorBuilder,
    this.loadingBuilder,
    this.emptyBuilder,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: searchManager,
      builder: (context, child) {
        return Card(
          elevation: 6,
          margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
          child: Container(
            decoration: decoration,
            child: _buildContent(context),
          ),
        );
      },
    );
  }

  Widget _buildContent(BuildContext context) {
    final state = searchManager.state;
    
    if (state.isLoading && showLoadingIndicator) {
      return _buildLoadingWidget();
    }
    
    if (state.isError && showErrorMessages) {
      return _buildErrorWidget(state.errorMessage ?? 'Unknown error');
    }
    
    if (state.suggestions.isEmpty) {
      return _buildEmptyWidget();
    }
    
    return _buildSuggestionsList(context, state.suggestions);
  }

  Widget _buildLoadingWidget() {
    if (loadingBuilder != null) {
      return loadingBuilder!();
    }
    
    return const Padding(
      padding: EdgeInsets.all(16.0),
      child: Row(
        children: [
          SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          SizedBox(width: 12),
          Text('Searching...'),
        ],
      ),
    );
  }

  Widget _buildErrorWidget(String errorMessage) {
    if (errorBuilder != null) {
      return errorBuilder!(errorMessage);
    }
    
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        children: [
          Icon(
            Icons.error_outline,
            color: Colors.red[600],
            size: 16,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              errorMessage,
              style: TextStyle(
                color: Colors.red[600],
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyWidget() {
    if (emptyBuilder != null) {
      return emptyBuilder!();
    }
    
    return const Padding(
      padding: EdgeInsets.all(16.0),
      child: Text(
        'No results found',
        style: TextStyle(
          color: Colors.grey,
          fontSize: 14,
        ),
      ),
    );
  }

  Widget _buildSuggestionsList(BuildContext context, List<SearchSuggestion> suggestions) {
    return ListView.builder(
      shrinkWrap: true,
      physics: const ClampingScrollPhysics(),
      itemCount: suggestions.length,
      itemBuilder: (context, index) {
        final suggestion = suggestions[index];
        return _buildSuggestionItem(context, suggestion);
      },
    );
  }

  Widget _buildSuggestionItem(BuildContext context, SearchSuggestion suggestion) {
    return InkWell(
      onTap: () => onSuggestionSelected(suggestion),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              suggestion.displayName,
              style: suggestionTextStyle ?? const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            if (suggestion.city != null || suggestion.country != null)
              const SizedBox(height: 4),
            if (suggestion.city != null || suggestion.country != null)
              Text(
                _buildSubtitle(suggestion),
                style: subtitleTextStyle ?? TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
          ],
        ),
      ),
    );
  }

  String _buildSubtitle(SearchSuggestion suggestion) {
    final parts = <String>[];
    
    if (suggestion.city != null) {
      parts.add(suggestion.city!);
    }
    
    if (suggestion.country != null) {
      parts.add(suggestion.country!);
    }
    
    return parts.join(', ');
  }
}

/// Compact version of suggestions list for smaller spaces
class CompactSuggestionsListWidget extends StatelessWidget {
  final LocationSearchManager searchManager;
  final Function(SearchSuggestion) onSuggestionSelected;

  const CompactSuggestionsListWidget({
    super.key,
    required this.searchManager,
    required this.onSuggestionSelected,
  });

  @override
  Widget build(BuildContext context) {
    return SuggestionsListWidget(
      searchManager: searchManager,
      onSuggestionSelected: onSuggestionSelected,
      suggestionTextStyle: const TextStyle(fontSize: 14),
      subtitleTextStyle: TextStyle(
        fontSize: 12,
        color: Colors.grey[600],
      ),
      loadingBuilder: () => const Padding(
        padding: EdgeInsets.all(12.0),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 12,
              height: 12,
              child: CircularProgressIndicator(strokeWidth: 1.5),
            ),
            SizedBox(width: 8),
            Text('Searching...', style: TextStyle(fontSize: 12)),
          ],
        ),
      ),
      errorBuilder: (error) => Padding(
        padding: const EdgeInsets.all(12.0),
        child: Text(
          error,
          style: TextStyle(
            color: Colors.red[600],
            fontSize: 12,
          ),
        ),
      ),
    );
  }
}

/// Suggestions list with custom item builder
class CustomSuggestionsListWidget extends StatelessWidget {
  final LocationSearchManager searchManager;
  final Function(SearchSuggestion) onSuggestionSelected;
  final Widget Function(BuildContext, SearchSuggestion, VoidCallback) itemBuilder;

  const CustomSuggestionsListWidget({
    super.key,
    required this.searchManager,
    required this.onSuggestionSelected,
    required this.itemBuilder,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: searchManager,
      builder: (context, child) {
        final suggestions = searchManager.suggestions;
        
        if (suggestions.isEmpty) {
          return const SizedBox.shrink();
        }
        
        return Card(
          elevation: 6,
          margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
          child: ListView.builder(
            shrinkWrap: true,
            physics: const ClampingScrollPhysics(),
            itemCount: suggestions.length,
            itemBuilder: (context, index) {
              final suggestion = suggestions[index];
              return itemBuilder(
                context,
                suggestion,
                () => onSuggestionSelected(suggestion),
              );
            },
          ),
        );
      },
    );
  }
}