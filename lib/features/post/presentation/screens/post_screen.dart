import 'package:flutter/material.dart';
import '../../../../core/shared/model/post_model.dart';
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
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Post", style: Theme.of(context).textTheme.headlineMedium),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(8.0),
          children: [PostLayout(postModel: widget.postModel)],
        ),
      ),
      bottomNavigationBar: StickyPostReplyBar(
        postModel: widget.postModel,
        onSendReply: (text, imageFile) {},
      ),
    );
  }
}
