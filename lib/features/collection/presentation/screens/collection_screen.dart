import 'package:flutter/material.dart';

import '../../../../core/shared/widgets/app_drawer_profile.dart';

class CollectionScreen extends StatelessWidget {
  const CollectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: Text(
          "Collections",
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        automaticallyImplyLeading: false,
        leading: AppDrawerProfile(),
      ),
      body: Center(child: Text("Collection Screen")),
    );
  }
}
