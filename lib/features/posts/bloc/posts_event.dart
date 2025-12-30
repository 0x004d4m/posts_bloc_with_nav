import 'package:equatable/equatable.dart';

/// Base event class for posts
/// All events extend this for type safety
abstract class PostsEvent extends Equatable {
  const PostsEvent();
  
  @override
  List<Object?> get props => [];
}

/// Event to load initial posts (page 1)
/// Resets pagination and search
class PostsLoadRequested extends PostsEvent {
  const PostsLoadRequested();
}

/// Event to search posts with query
/// Resets to page 1 and replaces current list
class PostsSearchRequested extends PostsEvent {
  final String query;
  
  const PostsSearchRequested(this.query);
  
  @override
  List<Object?> get props => [query];
}

/// Event to load more posts (next page)
/// Appends to existing list
class PostsLoadMoreRequested extends PostsEvent {
  const PostsLoadMoreRequested();
}

/// Event to retry loading after error
/// Reloads current page with current search query
class PostsRetryRequested extends PostsEvent {
  const PostsRetryRequested();
}

/// Event to clear loadMore error
/// Used internally to clear error state after showing snackbar
class PostsClearLoadMoreError extends PostsEvent {
  const PostsClearLoadMoreError();
}

