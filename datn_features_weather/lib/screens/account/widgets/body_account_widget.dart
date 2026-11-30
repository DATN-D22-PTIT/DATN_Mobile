import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';

import '../repository/account_repositories.dart';
import 'account_content_widget.dart';

class BodyAccountWidget extends StatefulWidget {
  const BodyAccountWidget({super.key});

  @override
  State<BodyAccountWidget> createState() => _BodyAccountWidgetState();
}

class _BodyAccountWidgetState extends State<BodyAccountWidget> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<AccountRepositories>().loadAccount();
    });
  }

  @override
  Widget build(BuildContext context) {
    PersonalPreferences.watch(context);
    return SelectorBase<AccountRepositories>(
      selector: (ctx, p) => p.statusAccount,
      contextParrent: context,
      onRepositorySuccess: (repo) => const AccountContentWidget(),
      onRepositoryError: (repo) => _buildError(repo as AccountRepositories),
      onRepository: (repo) => const SizedBox.shrink(),
    );
  }

  Widget _buildError(AccountRepositories repo) {
    return ErrorIndicator(
      error: repo.error ?? LocaleKeys.accountLoadError,
      onTryAgain: repo.loadAccount,
    );
  }
}
