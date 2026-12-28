import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/shared/model/post_model.dart';
import '../../../../core/shared/widgets/post_card/main_post_widget.dart';
import '../bloc/post_bloc.dart';
import '../widgets/post_layout.dart';
import '../widgets/sticky_reply_bar.dart';

class PostScreen extends StatefulWidget {
  final PostModel postModel;
  const PostScreen({super.key, required this.postModel});

  @override
  State<PostScreen> createState() => _PostScreenState();
}

class _PostScreenState extends State<PostScreen> {
  @override
  void initState() {
    super.initState();
    context.read<PostBloc>().add(
      PostRepliesFetchRequestedEvent(postId: widget.postModel.post_id),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Post", style: Theme.of(context).textTheme.headlineMedium),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(8.0),
          children: [
            PostLayout(postModel: widget.postModel),
            BlocBuilder<PostBloc, PostState>(
              builder: (context, state) {
                if (state is PostReplyFetchState) {
                  if (state.isPostsLoading) {
                    return const Center(child: CircularProgressIndicator());
                  } else if (state.posts.isEmpty) {
                    return const Center(child: Text("No replies found."));
                  } else {
                    return ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: state.posts.length,
                      itemBuilder: (context, index) {
                        final reply = state.posts[index];
                        return PostWidget(
                          postModel: reply,
                          onClick: (postModel) =>
                              context.push(Routes.post, extra: postModel),
                        );
                      },
                    );
                  }
                }
                return const SizedBox.shrink();
              },
            ),
          ],
        ),
      ),
      resizeToAvoidBottomInset: true,
      bottomNavigationBar: StickyPostReplyBar(
        postModel: widget.postModel,
        onSendReply: (text, imageFile) {},
      ),
    );
  }
}
