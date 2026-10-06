import 'package:flutter/material.dart';
import 'package:flutter_progress_hud/flutter_progress_hud.dart';

class BaseScreen extends StatelessWidget {
  final String title;
  final Widget body;
  final Widget? bottomNavigationBar;
  final List<Widget>? actions;
  final Color backgroundColorBody;
  final bool showAppBar;

  const BaseScreen({
    super.key,
    required this.title,
    required this.body,
    this.bottomNavigationBar,
    this.actions,
    this.backgroundColorBody = Colors.white,
    this.showAppBar = true,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: showAppBar
          ? AppBar(
              title: Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
              actions: actions,
              elevation: 0,
            )
          : null,
      backgroundColor: backgroundColorBody,
      bottomNavigationBar: bottomNavigationBar,
      body: ProgressHUD(
        barrierEnabled: true,
        barrierColor: Colors.black54,
        child: body,
      ),
    );
  }
}
