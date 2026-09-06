import 'package:cached_network_image_ce/cached_network_image.dart';
import 'package:flutter/material.dart';

class ProfileMockup extends StatefulWidget {
  final String username;
  final String? profile_img_url;
  final String? name;
  const ProfileMockup({
    super.key,
    required this.username,
    this.name,
    this.profile_img_url,
  });

  @override
  State<ProfileMockup> createState() => _ProfileMockupState();
}

class _ProfileMockupState extends State<ProfileMockup>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      primary: true,
      appBar: PreferredSize(
        preferredSize: Size(double.infinity, 260.0),
        child: Stack(
          children: [
            Column(
              children: [
                Container(
                  height: 80.0,
                  width: double.infinity,
                  color: Colors.grey,
                ),
                SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.only(left: 130.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            "badges ",
                            style: Theme.of(context).textTheme.labelMedium,
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          Text(
                            "badges ",
                            style: Theme.of(context).textTheme.labelMedium,
                          ),

                          Spacer(),
                          OutlinedButton(
                            onPressed: () {},
                            child: Text("Loading"),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Username
                Row(
                  children: [
                    SizedBox(width: 24.0),
                    Text(
                      "@${widget.username}",
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ],
                ),
                // Name
                if (widget.name != null)
                  Row(
                    children: [
                      SizedBox(width: 24.0),
                      Text(
                        widget.name ?? "",
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                    ],
                  ),
                // Follower and following
                Row(
                  spacing: 6.0,
                  children: [
                    SizedBox(width: 24.0),
                    Text(
                      "0 Follower",
                      style: Theme.of(context).textTheme.labelLarge,
                    ),

                    Text(
                      "0 Following",
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                  ],
                ),
                SizedBox(height: 4),
                TabBar(
                  controller: _tabController,
                  tabs: [Text("Posts"), Text("Replies"), Text("Templates")],
                ),
              ],
            ),
            Positioned(
              top: 60,
              left: 14,
              child: SizedBox(
                height: 70,
                width: 70,
                child: CircleAvatar(
                  backgroundImage: widget.profile_img_url != null
                      ? CachedNetworkImageProvider(widget.profile_img_url!)
                      : null,
                ),
              ),
            ),
            Positioned(child: BackButton()),
          ],
        ),
      ),
    );
  }
}
