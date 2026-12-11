import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';

import '../../account/service/account_settings_service.dart';

/// Uses the signed-in account's saved commute windows, as the web map does.
class MapCommuteOutlookWidget extends StatelessWidget {
  final String regionCode;
  const MapCommuteOutlookWidget({super.key, required this.regionCode});
  @override
  Widget build(BuildContext context) {
    PersonalPreferences.watch(context);
    return TextButton.icon(
      icon: const Icon(Icons.schedule),
      label: Text(PersonalPreferences.instance
          .text('Mưa giờ đi làm · 48 giờ tới', 'Commute rain · next 48 hours')),
      onPressed: () => showModalBottomSheet<void>(
          context: context,
          isScrollControlled: true,
          builder: (_) => _CommuteSheet(regionCode: regionCode)),
    );
  }
}

class _CommuteSheet extends StatefulWidget {
  final String regionCode;
  const _CommuteSheet({required this.regionCode});
  @override
  State<_CommuteSheet> createState() => _CommuteSheetState();
}

class _CommuteSheetState extends State<_CommuteSheet> {
  final dio = DioClient.createDio();
  late Future<Map<String, dynamic>> data = fetch();
  Future<Map<String, dynamic>> fetch() => AccountSettingsService(dio)
      .request('/map/advisories/${Uri.encodeComponent(widget.regionCode)}');
  @override
  void dispose() {
    dio.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    PersonalPreferences.watch(context);
    return SafeArea(
        child: SizedBox(
            height: MediaQuery.sizeOf(context).height * .6,
            child: FutureBuilder<Map<String, dynamic>>(
                future: data,
                builder: (context, snapshot) {
                  if (snapshot.connectionState != ConnectionState.done)
                    return const Center(child: CircularProgressIndicator());
                  if (snapshot.hasError)
                    return Center(
                        child: TextButton(
                            onPressed: () => setState(() => data = fetch()),
                            child: Text(LocaleKeys.retry)));
                  final windows = snapshot.data?['commute'] as List? ?? [];
                  return ListView(padding: const EdgeInsets.all(20), children: [
                    Text(LocaleKeys.mapAlertHorizon,
                        style: OneUiText.accountTitle),
                    if (windows.isEmpty)
                      Padding(
                          padding: const EdgeInsets.all(20),
                          child: Text(LocaleKeys.noData)),
                    for (final w in windows)
                      ListTile(
                          // Backend không còn trả verdict: có lượng mưa trong khung giờ thì hiện ô.
                          leading: Icon(
                              ((w['precipitationSum'] as num?) ?? 0) > 0
                                  ? Icons.umbrella
                                  : Icons.schedule),
                          title:
                              Text('${w['date']} · ${w['start']}–${w['end']}'),
                          subtitle: Text(w['message'] as String? ?? '')),
                  ]);
                })));
  }
}
