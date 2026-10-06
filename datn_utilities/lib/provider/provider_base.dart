import 'package:flutter/material.dart';
import 'package:flutter_progress_hud/flutter_progress_hud.dart';
import 'package:provider/provider.dart';
import '../network/repositories/base.dart';

class ConsumerBase<T> extends StatelessWidget {
  final Function(dynamic repository)? onRepository;
  final Function(dynamic repository)? onRepositorySuccess;
  final Function(dynamic repository)? onRepositoryError;
  final Function(dynamic repository)? onRepositoryNoData;
  final Function(dynamic repository)? onRepositoryLoading;
  final BuildContext? contextParrent;
  final String loaddingContent;

  const ConsumerBase({
    super.key,
    this.onRepositorySuccess,
    this.onRepository,
    this.onRepositoryError,
    this.onRepositoryNoData,
    this.onRepositoryLoading,
    this.contextParrent,
    this.loaddingContent = "",
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<T>(
      builder: (builderContext, T repository, child) {
        final rep = repository as BaseRepository;
        if (rep.isLoaded) {
          if (onRepositoryLoading == null) {
            ProgressLoad.dismissProgress(contextParrent ?? builderContext);
          }
          if (onRepositorySuccess != null) {
            return onRepositorySuccess!(repository) ?? const SizedBox.shrink();
          }
        } else if (rep.loadingFailed) {
          if (onRepositoryLoading == null) {
            ProgressLoad.dismissProgress(contextParrent ?? builderContext);
          }
          if (onRepositoryError != null) {
            return onRepositoryError!(repository) ?? const SizedBox.shrink();
          } else {
            return buildNotificationError(rep.error ?? "");
          }
        } else if (rep.isLoading) {
          if (onRepositoryLoading != null) {
            return onRepositoryLoading!(repository) ?? const SizedBox.shrink();
          } else {
            ProgressLoad.showProgress(contextParrent ?? builderContext,
                content: loaddingContent);
          }
        } else if (rep.noData) {
          if (onRepositoryLoading == null) {
            ProgressLoad.dismissProgress(contextParrent ?? builderContext);
          }
          if (onRepositoryNoData != null) {
            return onRepositoryNoData!(repository) ?? const SizedBox.shrink();
          } else {
            return buildNotificationError("Không có dữ liệu");
          }
        }
        if (onRepository != null) {
          return onRepository!(repository) ?? const SizedBox.shrink();
        } else {
          return const SizedBox.shrink();
        }
      },
    );
  }
}

class SelectorBase<A> extends StatelessWidget {
  final Function(dynamic repository)? onRepository;
  final Function(dynamic repository)? onRepositorySuccess;
  final Function(dynamic repository)? onRepositoryError;
  final Function(dynamic repository)? onRepositoryNoData;
  final BuildContext? contextParrent;
  final Function(dynamic repository)? onRepositoryLoading;
  final Status Function(BuildContext, A) selector;
  final String loaddingContent;

  const SelectorBase({
    super.key,
    required this.selector,
    this.onRepositorySuccess,
    this.onRepositoryError,
    this.onRepositoryNoData,
    this.onRepository,
    this.onRepositoryLoading,
    this.contextParrent,
    this.loaddingContent = "",
  });

  @override
  Widget build(BuildContext context) {
    return Selector<A, Status>(
      builder: (builderContext, status, child) {
        final repository = context.read<A>() as BaseRepository;
        if (status == Status.loaded) {
          if (onRepositoryLoading == null) {
            ProgressLoad.dismissProgress(contextParrent ?? builderContext);
          }
          if (onRepositorySuccess != null) {
            return onRepositorySuccess!(repository) ?? const SizedBox.shrink();
          }
        } else if (status == Status.error) {
          if (onRepositoryLoading == null) {
            ProgressLoad.dismissProgress(contextParrent ?? builderContext);
          }
          if (onRepositoryError != null) {
            return onRepositoryError!(repository) ?? const SizedBox.shrink();
          } else {
            if (onRepository == null) {
              return buildNotificationError(repository.error ?? "");
            }
          }
        } else if (status == Status.loading) {
          if (onRepositoryLoading != null) {
            return onRepositoryLoading!(repository) ?? const SizedBox.shrink();
          } else {
            ProgressLoad.showProgress(contextParrent ?? builderContext,
                content: loaddingContent);
          }
        } else if (status == Status.noData) {
          if (onRepositoryLoading == null) {
            ProgressLoad.dismissProgress(contextParrent ?? builderContext);
          }
          if (onRepositoryNoData != null) {
            return onRepositoryNoData!(repository) ?? const SizedBox.shrink();
          } else {
            return buildNotificationError("Không có dữ liệu");
          }
        }
        if (onRepository != null) {
          return onRepository!(repository) ?? const SizedBox.shrink();
        } else {
          return const SizedBox.shrink();
        }
      },
      selector: selector,
    );
  }
}

class ProgressLoad {
  static showProgress(BuildContext context, {String? content}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final progress = ProgressHUD.of(context);
      if (progress != null) {
        progress.showWithText(content ?? "Đang tải...");
      }
    });
  }

  static dismissProgress(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final progress = ProgressHUD.of(context);
      if (progress != null) {
        progress.dismiss();
      }
    });
  }
}

Widget buildNotificationError(String textError) {
  return Container(
    alignment: Alignment.center,
    padding: const EdgeInsets.all(16),
    color: Colors.transparent,
    child: Center(
      child: Text(
        textError,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontSize: 16,
          color: Colors.redAccent,
        ),
      ),
    ),
  );
}
