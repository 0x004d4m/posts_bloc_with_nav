import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/config/app_config.dart';
import '../services/posts_api_service.dart';
import 'posts_event.dart';
import 'posts_state.dart';

/// Posts BLoC - manages posts state and business logic using events
/// 
/// Responsibilities:
/// - Load initial posts
/// - Handle search with query
/// - Load more posts (pagination)
/// - Handle errors and retry
class PostsBloc extends Bloc<PostsEvent, PostsState> {
  final PostsApiService _apiService;
  int _currentPage = 1;
  String? _currentSearchQuery;
  
  PostsBloc({PostsApiService? apiService})
      : _apiService = apiService ?? PostsApiService(),
        super(const PostsInitial()) {
    // Register event handlers
    on<PostsLoadRequested>(_onLoadRequested);
    on<PostsSearchRequested>(_onSearchRequested);
    on<PostsLoadMoreRequested>(_onLoadMoreRequested);
    on<PostsRetryRequested>(_onRetryRequested);
    on<PostsClearLoadMoreError>(_onClearLoadMoreError);
  }
  
  /// Handle load initial posts event
  /// Resets pagination and search
  Future<void> _onLoadRequested(
    PostsLoadRequested event,
    Emitter<PostsState> emit,
  ) async {
    emit(const PostsLoading());
    _currentPage = 1;
    _currentSearchQuery = null;
    
    try {
      final response = await _apiService.getPosts(
        page: _currentPage,
        perPage: AppConfig.defaultPerPage,
      );
      
      if (response.posts.isEmpty) {
        emit(const PostsEmpty());
      } else {
        emit(PostsSuccess(
          posts: response.posts,
          hasMore: response.hasMore,
        ));
      }
    } catch (e) {
      emit(PostsError(e.toString()));
    }
  }
  
  /// Handle search posts event
  /// Resets to page 1 and replaces current list
  Future<void> _onSearchRequested(
    PostsSearchRequested event,
    Emitter<PostsState> emit,
  ) async {
    // If query is empty, just load normally
    if (event.query.trim().isEmpty) {
      add(const PostsLoadRequested());
      return;
    }
    
    emit(const PostsLoading());
    _currentPage = 1;
    _currentSearchQuery = event.query.trim();
    
    try {
      final response = await _apiService.getPosts(
        page: _currentPage,
        perPage: AppConfig.defaultPerPage,
        search: _currentSearchQuery,
      );
      
      if (response.posts.isEmpty) {
        emit(PostsEmpty(_currentSearchQuery));
      } else {
        emit(PostsSuccess(
          posts: response.posts,
          hasMore: response.hasMore,
          currentSearchQuery: _currentSearchQuery,
        ));
      }
    } catch (e) {
      emit(PostsError(e.toString()));
    }
  }
  
  /// Handle load more posts event
  /// Appends to existing list
  /// Does nothing if already loading or no more pages
  Future<void> _onLoadMoreRequested(
    PostsLoadMoreRequested event,
    Emitter<PostsState> emit,
  ) async {
    final currentState = state;
    
    // Only load more if we're in success state
    if (currentState is! PostsSuccess) return;
    
    // Don't load if already loading more or no more pages
    if (currentState.isLoadingMore || !currentState.hasMore) return;
    
    // Emit loading more state and clear any previous error
    emit(currentState.copyWith(isLoadingMore: true, loadMoreError: null));
    
    try {
      _currentPage++;
      final response = await _apiService.getPosts(
        page: _currentPage,
        perPage: AppConfig.defaultPerPage,
        search: _currentSearchQuery,
      );
      
      // Append new posts to existing list
      final updatedPosts = [...currentState.posts, ...response.posts];
      
      emit(PostsSuccess(
        posts: updatedPosts,
        hasMore: response.hasMore,
        isLoadingMore: false,
        currentSearchQuery: _currentSearchQuery,
      ));
    } catch (e) {
      // On error, revert to previous state (keep existing posts)
      // Set loadMoreError to allow UI to show snackbar
      emit(currentState.copyWith(
        isLoadingMore: false,
        loadMoreError: e.toString(),
      ));
    }
  }
  
  /// Handle retry event
  /// Reloads current page with current search query
  Future<void> _onRetryRequested(
    PostsRetryRequested event,
    Emitter<PostsState> emit,
  ) async {
    if (_currentSearchQuery != null) {
      add(PostsSearchRequested(_currentSearchQuery!));
    } else {
      add(const PostsLoadRequested());
    }
  }
  
  /// Handle clear loadMore error event
  /// Clears the loadMoreError field from state
  void _onClearLoadMoreError(
    PostsClearLoadMoreError event,
    Emitter<PostsState> emit,
  ) {
    final currentState = state;
    if (currentState is PostsSuccess) {
      emit(currentState.copyWith(loadMoreError: null));
    }
  }
}

