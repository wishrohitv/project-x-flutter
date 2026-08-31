import 'package:flutter/material.dart';
import '../../data/models/domain/trending_hashtag_model.dart';

class TrendingHashtagWidget extends StatelessWidget {
  final TrendingHashtagModel model;
  const TrendingHashtagWidget({super.key, required this.model});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: () {},
      leading: Icon(Icons.tag),
      title: Text(model.word),
      subtitle: Text("${model.occur.toString()} posts"),
    );
  }
}
