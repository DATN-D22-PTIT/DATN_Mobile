import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';

import '../../auth/login_screen.dart';
import '../../auth/widgets/auth_background.dart';
import '../../auth/widgets/auth_primary_button.dart';
import '../../weather/weather_screen.dart';
import '../model/splash_session_model.dart';
import '../repository/splash_repositories.dart';

class BodySplashWidget extends StatefulWidget {
  const BodySplashWidget({super.key});

  @override
  State<BodySplashWidget> createState() => _BodySplashWidgetState();
}

class _BodySplashWidgetState extends State<BodySplashWidget> {
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<SplashRepositories>().checkSession();
    });
  }

  @override
  Widget build(BuildContext context) {
    PersonalPreferences.watch(context);
    return SelectorBase<SplashRepositories>(
      selector: (ctx, p) => p.statusSession,
      contextParrent: context,
      onRepositoryLoading: (repo) => _buildContent(),
      onRepositorySuccess: (repo) {
        _scheduleNavigation(repo as SplashRepositories);
        return _buildContent();
      },
      onRepositoryError: (repo) =>
          _buildContent(error: (repo as SplashRepositories).error),
      onRepository: (repo) => _buildContent(),
    );
  }

  Widget _buildContent({String? error}) {
    return AuthBackground(
      child: SafeArea(
        child: Center(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 88,
                  height: 88,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: ColorApp.authGlass,
                  ),
                  child: AppSvgIcon(AppSvgs.cloud,
                      size: 36, color: ColorApp.white),
                ),
                SizedBox(height: 18),
                Text(LocaleKeys.authBrand, style: OneUiText.authBrand),
                SizedBox(height: 4),
                Text(LocaleKeys.authBrandSub, style: OneUiText.authBrandSub),
                SizedBox(height: 40),
                if (error == null)
                  ..._buildLoading()
                else
                  ..._buildError(error),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildLoading() {
    return [
      SizedBox(
        width: 28,
        height: 28,
        child:
            CircularProgressIndicator(strokeWidth: 2.5, color: ColorApp.white),
      ),
      SizedBox(height: 14),
      Text(LocaleKeys.splashChecking, style: OneUiText.splashMessage),
    ];
  }

  List<Widget> _buildError(String error) {
    return [
      Text(error, style: OneUiText.splashMessage, textAlign: TextAlign.center),
      SizedBox(height: 20),
      SizedBox(
        width: 200,
        child: AuthPrimaryButton(
          label: LocaleKeys.retry,
          compact: true,
          onTap: () => context.read<SplashRepositories>().checkSession(),
        ),
      ),
    ];
  }

  void _scheduleNavigation(SplashRepositories repo) {
    if (_navigated) return;
    _navigated = true;
    final SplashDestination destination = repo.destination;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (_) => destination == SplashDestination.forecast
              ? WeatherScreen()
              : LoginScreen(),
        ),
        (_) => false,
      );
    });
  }
}
