import 'package:datn_utilities/index.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../model/news_model.dart';
import 'news_state_widgets.dart';

@immutable
class _PageState {
  final Uri url;
  final bool canGoBack;
  final bool canGoForward;
  final bool failed;

  const _PageState({
    required this.url,
    this.canGoBack = false,
    this.canGoForward = false,
    this.failed = false,
  });

  _PageState copyWith(
          {Uri? url, bool? canGoBack, bool? canGoForward, bool? failed}) =>
      _PageState(
        url: url ?? this.url,
        canGoBack: canGoBack ?? this.canGoBack,
        canGoForward: canGoForward ?? this.canGoForward,
        failed: failed ?? this.failed,
      );

  @override
  bool operator ==(Object other) =>
      other is _PageState &&
      other.url == url &&
      other.canGoBack == canGoBack &&
      other.canGoForward == canGoForward &&
      other.failed == failed;

  @override
  int get hashCode => Object.hash(url, canGoBack, canGoForward, failed);
}

class BodyNewsReaderWidget extends StatefulWidget {
  final NewsArticleModel article;

  const BodyNewsReaderWidget({super.key, required this.article});

  @override
  State<BodyNewsReaderWidget> createState() => _BodyNewsReaderWidgetState();
}

class _BodyNewsReaderWidgetState extends State<BodyNewsReaderWidget> {
  late final WebViewController _controller;
  late final ValueNotifier<_PageState> _page =
      ValueNotifier(_PageState(url: widget.article.link));
  final ValueNotifier<int> _progress = ValueNotifier(0);

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(ColorApp.white)
      ..setNavigationDelegate(NavigationDelegate(
        onProgress: (p) => _progress.value = p.clamp(0, 100),
        onPageStarted: (url) => _onUrl(url, failed: false),
        onPageFinished: (_) => _syncHistory(),
        onUrlChange: (change) {
          if (change.url != null) _onUrl(change.url!);
        },
        onWebResourceError: (error) {
          // Lỗi ảnh / quảng cáo / iframe không làm hỏng bài: chỉ khung chính.
          if (error.isForMainFrame ?? true) {
            _progress.value = 100;
            _page.value = _page.value.copyWith(failed: true);
          }
        },
        onNavigationRequest: _onNavigationRequest,
      ))
      ..loadRequest(widget.article.link);
  }

  @override
  void dispose() {
    _page.dispose();
    _progress.dispose();
    super.dispose();
  }

  void _onUrl(String url, {bool? failed}) {
    final Uri? uri = Uri.tryParse(url);
    if (!mounted || uri == null || !uri.hasAuthority) return;
    _page.value = _page.value.copyWith(url: uri, failed: failed);
    _syncHistory();
  }

  Future<void> _syncHistory() async {
    final bool back = await _controller.canGoBack();
    final bool forward = await _controller.canGoForward();
    if (!mounted) return;
    _page.value = _page.value.copyWith(canGoBack: back, canGoForward: forward);
  }

  NavigationDecision _onNavigationRequest(NavigationRequest request) {
    final Uri? uri = Uri.tryParse(request.url);
    if (uri == null) return NavigationDecision.prevent;
    if (uri.scheme == 'http' ||
        uri.scheme == 'https' ||
        uri.scheme == 'about' ||
        uri.scheme == 'data' ||
        uri.scheme == 'blob') {
      return NavigationDecision.navigate;
    }
    if (request.isMainFrame) _launchExternal(uri, notifyOnFail: false);
    return NavigationDecision.prevent;
  }

  Future<void> _reload() async {
    _page.value = _page.value.copyWith(failed: false);
    _progress.value = 0;
    // Trang lỗi chưa vào lịch sử thì reload() không có gì để tải lại.
    await _controller.loadRequest(_page.value.url);
  }

  Future<void> _handleBack() async {
    if (await _controller.canGoBack()) {
      await _controller.goBack();
    } else if (mounted) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _launchExternal(Uri uri, {bool notifyOnFail = true}) async {
    bool ok = false;
    try {
      ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      ok = false;
    }
    if (!ok && notifyOnFail) _toast(LocaleKeys.newsOpenFailed);
  }

  Future<void> _copyLink() async {
    await Clipboard.setData(ClipboardData(text: _page.value.url.toString()));
    _toast(LocaleKeys.newsLinkCopied);
  }

  Future<void> _share(BuildContext anchor) async {
    final RenderBox? box = anchor.findRenderObject() as RenderBox?;
    await SharePlus.instance.share(ShareParams(
      text: '${widget.article.title}\n${_page.value.url}',
      subject: widget.article.title,
      // iPad cần vị trí neo cho bảng chia sẻ.
      sharePositionOrigin:
          box == null ? null : box.localToGlobal(Offset.zero) & box.size,
    ));
  }

  void _toast(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message, style: OneUiText.toast)));
  }

  Future<void> _openMenu() async {
    final _MenuAction? action = await showModalBottomSheet<_MenuAction>(
      context: context,
      backgroundColor: ColorApp.white,
      barrierColor: ColorApp.accountScrim,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) =>
          _ReaderMenuSheet(title: widget.article.title, url: _page.value.url),
    );
    if (!mounted || action == null) return;
    switch (action) {
      case _MenuAction.openBrowser:
        await _launchExternal(_page.value.url);
      case _MenuAction.copy:
        await _copyLink();
      case _MenuAction.share:
        await _share(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<_PageState>(
      valueListenable: _page,
      builder: (context, page, child) => PopScope(
        // Còn lịch sử trong trang thì Back / vuốt lùi đi lùi trong WebView.
        canPop: !page.canGoBack,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _handleBack();
        },
        child: Column(
          children: [
            _ReaderHeader(
              source: widget.article.source,
              url: page.url,
              onClose: () => Navigator.of(context).maybePop(),
              onMore: _openMenu,
            ),
            _ProgressBar(progress: _progress),
            Expanded(
              child: Stack(
                children: [
                  child!,
                  if (page.failed) _buildError(),
                ],
              ),
            ),
            _ReaderToolbar(
              page: page,
              onBack: _controller.goBack,
              onForward: _controller.goForward,
              onReload: _reload,
              onShare: _share,
              onOpenBrowser: () => _launchExternal(page.url),
            ),
          ],
        ),
      ),
      // WebView không build lại khi trạng thái trang đổi.
      child: WebViewWidget(controller: _controller),
    );
  }

  Widget _buildError() {
    return Positioned.fill(
      child: ColoredBox(
        color: ColorApp.white,
        child: Center(
          child: SingleChildScrollView(
            child: NewsStateView(
              icon: AppSvgs.wifiOff,
              tint: ColorApp.accountIconRed,
              tintBg: ColorApp.newsErrorBg,
              title: LocaleKeys.newsPageError,
              message: LocaleKeys.newsPageErrorHint,
              actions: [
                NewsOutlineButton(
                    icon: AppSvgs.refreshCw,
                    label: LocaleKeys.retry,
                    onTap: _reload),
                NewsOutlineButton(
                    icon: AppSvgs.externalLink,
                    label: LocaleKeys.newsOpenInBrowser,
                    onTap: () => _launchExternal(_page.value.url)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ReaderHeader extends StatelessWidget {
  final String source;
  final Uri url;
  final VoidCallback onClose;
  final VoidCallback onMore;

  const _ReaderHeader({
    required this.source,
    required this.url,
    required this.onClose,
    required this.onMore,
  });

  @override
  Widget build(BuildContext context) {
    final bool secure = url.scheme == 'https';
    final String host =
        url.host.startsWith('www.') ? url.host.substring(4) : url.host;
    return SafeArea(
      bottom: false,
      child: SizedBox(
        height: 58,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              _CircleButton(
                  icon: AppSvgs.close,
                  tooltip: LocaleKeys.newsClose,
                  onTap: onClose),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(source,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: OneUiText.newsReaderTitle),
                    const SizedBox(height: 2),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (secure) ...[
                          const AppSvgIcon(AppSvgs.lock,
                              size: 11, color: ColorApp.accountTextMuted),
                          const SizedBox(width: 4),
                        ],
                        Flexible(
                          child: Text(host,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: OneUiText.newsReaderDomain),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              _CircleButton(
                  icon: AppSvgs.moreVertical,
                  tooltip: LocaleKeys.newsMore,
                  onTap: onMore),
            ],
          ),
        ),
      ),
    );
  }
}

/// Thanh tiến trình 2px dưới header; ẩn khi tải xong.
class _ProgressBar extends StatelessWidget {
  final ValueListenable<int> progress;

  const _ProgressBar({required this.progress});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 2,
      child: Stack(
        children: [
          const Positioned.fill(
              child: ColoredBox(color: ColorApp.accountBorder)),
          ValueListenableBuilder<int>(
            valueListenable: progress,
            builder: (_, value, __) => value >= 100
                ? const SizedBox.shrink()
                : LinearProgressIndicator(
                    value: value == 0 ? null : value / 100,
                    minHeight: 2,
                    backgroundColor: ColorApp.accountBorder,
                    color: ColorApp.accountAccent,
                  ),
          ),
        ],
      ),
    );
  }
}

class _ReaderToolbar extends StatelessWidget {
  final _PageState page;
  final VoidCallback onBack;
  final VoidCallback onForward;
  final VoidCallback onReload;
  final void Function(BuildContext anchor) onShare;
  final VoidCallback onOpenBrowser;

  const _ReaderToolbar({
    required this.page,
    required this.onBack,
    required this.onForward,
    required this.onReload,
    required this.onShare,
    required this.onOpenBrowser,
  });

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: ColorApp.white,
        border: Border(top: BorderSide(color: ColorApp.accountBorder)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 56,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _ToolButton(
                    icon: AppSvgs.chevronLeft,
                    tooltip: LocaleKeys.newsBack,
                    onTap: page.canGoBack ? onBack : null),
                _ToolButton(
                    icon: AppSvgs.chevronRight,
                    tooltip: LocaleKeys.newsForward,
                    onTap: page.canGoForward ? onForward : null),
                _ToolButton(
                    icon: AppSvgs.refreshCw,
                    tooltip: LocaleKeys.newsReload,
                    size: 20,
                    onTap: onReload),
                Builder(
                  builder: (anchor) => _ToolButton(
                      icon: AppSvgs.share,
                      tooltip: LocaleKeys.newsShare,
                      size: 20,
                      onTap: () => onShare(anchor)),
                ),
                _ToolButton(
                    icon: AppSvgs.externalLink,
                    tooltip: LocaleKeys.newsOpenInBrowser,
                    size: 20,
                    onTap: onOpenBrowser),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ToolButton extends StatelessWidget {
  final String icon;
  final String tooltip;
  final double size;
  final VoidCallback? onTap;

  const _ToolButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.size = 22,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onTap,
      icon: AppSvgIcon(icon,
          size: size,
          color: onTap == null
              ? ColorApp.newsToolbarDisabled
              : ColorApp.accountTextStrong),
    );
  }
}

class _CircleButton extends StatelessWidget {
  final String icon;
  final String tooltip;
  final VoidCallback onTap;

  const _CircleButton(
      {required this.icon, required this.tooltip, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: ColorApp.white,
        shape:
            const CircleBorder(side: BorderSide(color: ColorApp.accountBorder)),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox.square(
            dimension: 38,
            child: Center(
              child:
                  AppSvgIcon(icon, size: 20, color: ColorApp.accountTextStrong),
            ),
          ),
        ),
      ),
    );
  }
}

enum _MenuAction { openBrowser, copy, share }

/// Bottom sheet menu ⋮ (Figma "Đọc bài – menu ⋮").
class _ReaderMenuSheet extends StatelessWidget {
  final String title;
  final Uri url;

  const _ReaderMenuSheet({required this.title, required this.url});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: ColorApp.accountBorder,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: OneUiText.newsSheetTitle),
            const SizedBox(height: 4),
            Text(url.toString(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: OneUiText.newsSheetUrl),
            const SizedBox(height: 8),
            _action(context, AppSvgs.externalLink, LocaleKeys.newsOpenInBrowser,
                _MenuAction.openBrowser),
            _action(context, AppSvgs.copy, LocaleKeys.newsCopyLink,
                _MenuAction.copy),
            _action(context, AppSvgs.share, LocaleKeys.newsShare,
                _MenuAction.share),
          ],
        ),
      ),
    );
  }

  Widget _action(
      BuildContext context, String icon, String label, _MenuAction action) {
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: () => Navigator.of(context).pop(action),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          children: [
            AppSvgIcon(icon, size: 20, color: ColorApp.accountTextStrong),
            const SizedBox(width: 14),
            Expanded(child: Text(label, style: OneUiText.newsSheetAction)),
          ],
        ),
      ),
    );
  }
}
