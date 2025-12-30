import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/posts_bloc.dart';
import '../bloc/posts_event.dart';
import '../bloc/posts_state.dart';
import '../../../core/utils/debouncer.dart';
import 'widgets/post_card.dart';
import 'widgets/loading_view.dart';
import 'widgets/error_view.dart';
import 'widgets/empty_view.dart';

/// Main posts page
/// Displays search bar, posts list, and load more button
class PostsPage extends StatefulWidget {
  const PostsPage({super.key});
  
  @override
  State<PostsPage> createState() => _PostsPageState();
}

class _PostsPageState extends State<PostsPage> {
  final TextEditingController _searchController = TextEditingController();
  final Debouncer _debouncer = Debouncer(delay: const Duration(milliseconds: 500));
  
  @override
  void initState() {
    super.initState();
    // Dispatch load event on initialization
    context.read<PostsBloc>().add(const PostsLoadRequested());
  }
  
  @override
  void dispose() {
    _searchController.dispose();
    _debouncer.dispose();
    super.dispose();
  }
  
  void _onSearchChanged(String query) {
    // Debounce search to avoid too many API calls
    _debouncer.call(() {
      context.read<PostsBloc>().add(PostsSearchRequested(query));
    });
  }
  
  void _onLoadMore() {
    context.read<PostsBloc>().add(const PostsLoadMoreRequested());
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search posts...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: ValueListenableBuilder<TextEditingValue>(
                  valueListenable: _searchController,
                  builder: (context, value, child) {
                    return value.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              context.read<PostsBloc>().add(const PostsLoadRequested());
                            },
                          )
                        : const SizedBox.shrink();
                  },
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Colors.grey[100],
              ),
              onChanged: _onSearchChanged,
            ),
          ),
          // Posts list
          Expanded(
            child: BlocConsumer<PostsBloc, PostsState>(
              listener: (context, state) {
                // Show snackbar for loadMore errors
                if (state is PostsSuccess && state.loadMoreError != null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Failed to load more posts: ${state.loadMoreError}'),
                      action: SnackBarAction(
                        label: 'Retry',
                        onPressed: () {
                          context.read<PostsBloc>().add(const PostsLoadMoreRequested());
                        },
                      ),
                    ),
                  );
                  // Clear the error by emitting state without error
                  context.read<PostsBloc>().add(const PostsClearLoadMoreError());
                }
              },
              builder: (context, state) {
                if (state is PostsLoading) {
                  return const LoadingView();
                }
                
                if (state is PostsError) {
                  return ErrorView(
                    message: state.message,
                    onRetry: () => context.read<PostsBloc>().add(const PostsRetryRequested()),
                  );
                }
                
                if (state is PostsEmpty) {
                  return EmptyView(searchQuery: state.searchQuery);
                }
                
                if (state is PostsSuccess) {
                  if (state.posts.isEmpty) {
                    return EmptyView(searchQuery: state.currentSearchQuery);
                  }
                  
                  return Column(
                    children: [
                      // Posts list
                      Expanded(
                        child: RefreshIndicator(
                          onRefresh: () async {
                            final bloc = context.read<PostsBloc>();
                            if (state.currentSearchQuery != null) {
                              bloc.add(PostsSearchRequested(state.currentSearchQuery!));
                            } else {
                              bloc.add(const PostsLoadRequested());
                            }
                          },
                          child: ListView.builder(
                            itemCount: state.posts.length,
                            itemBuilder: (context, index) {
                              return PostCard(post: state.posts[index]);
                            },
                          ),
                        ),
                      ),
                      // Load more button
                      if (state.hasMore)
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: state.isLoadingMore ? null : _onLoadMore,
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: state.isLoadingMore
                                  ? const SizedBox(
                                      height: 20,
                                      width: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                      ),
                                    )
                                  : const Text('Load More'),
                            ),
                          ),
                        ),
                    ],
                  );
                }
                
                // Initial state
                return const LoadingView();
              },
            ),
          ),
        ],
      ),
    );
  }
}

