import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:gtfs_realtime_inspector/feeds_input/models/feeds_input.dart';
import 'package:gtfs_realtime_inspector/utils.dart';

class FeedsInputPage extends StatefulWidget {
  final String? initialGtfsUrl;
  final List<String> initialGtfsRealtimeUrls;

  const FeedsInputPage({
    super.key,
    required this.initialGtfsUrl,
    required this.initialGtfsRealtimeUrls,
  });

  @override
  State<FeedsInputPage> createState() => _FeedsInputPageState();
}

class _FeedsInputPageState extends State<FeedsInputPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _gtfsUrl;
  late final TextEditingController _realtime1;
  late final TextEditingController _realtime2;
  late final TextEditingController _realtime3;

  static final _exampleFeeds = {
    'Vilnius, Lithuania': FeedsInput(
      gtfsUrl: 'https://stops.lt/vilnius/vilnius/gtfs.zip',
      gtfsRealtimeUrls: [
        'https://www.stops.lt/vilnius/trip_updates.pb',
        'https://www.stops.lt/vilnius/vehicle_positions.pb',
        'https://www.stops.lt/vilnius/service_alerts.pb',
      ],
    ),
    'Kaunas, Lithuania': FeedsInput(
      gtfsUrl: 'https://stops.lt/kaunas/kaunas/gtfs.zip',
      gtfsRealtimeUrls: [
        'https://www.stops.lt/kaunas/trip_updates.pb',
        'https://www.stops.lt/kaunas/vehicle_positions.pb',
        'https://www.stops.lt/kaunas/service_alerts.pb',
      ],
    ),
    'Klaipėda, Lithuania': FeedsInput(
      gtfsUrl: 'https://www.stops.lt/klaipeda/klaipeda/gtfs.zip',
      gtfsRealtimeUrls: [
        'https://www.stops.lt/klaipeda/trip_updates.pb',
        'https://www.stops.lt/klaipeda/gtfs_realtime.pb',
        'https://www.stops.lt/klaipeda/service_alerts.pb',
      ],
    ),
    'Panevėžys, Lithuania': FeedsInput(
      gtfsUrl: 'https://www.stops.lt/panevezys/panevezys/gtfs.zip',
      gtfsRealtimeUrls: [
        'https://www.stops.lt/panevezys/gtfs_realtime.pb',
      ],
    ),
    'Netherlands': FeedsInput(
      gtfsUrl: null,
      gtfsRealtimeUrls: [
        'https://gtfs.ovapi.nl/nl/tripUpdates.pb',
        'https://gtfs.ovapi.nl/nl/vehiclePositions.pb',
        'https://gtfs.ovapi.nl/nl/alerts.pb',
      ],
    ),
    'Norway': FeedsInput(
      gtfsUrl: 'https://storage.googleapis.com/marduk-production/outbound/gtfs/rb_norway-aggregated-gtfs-basic.zip',
      gtfsRealtimeUrls: [
        'https://api.entur.io/realtime/v1/gtfs-rt/trip-updates',
        'https://api.entur.io/realtime/v1/gtfs-rt/vehicle-positions',
        'https://api.entur.io/realtime/v1/gtfs-rt/alerts',
      ],
    ),
  };

  @override
  void initState() {
    super.initState();
    _gtfsUrl = TextEditingController(text: widget.initialGtfsUrl ?? '');
    _realtime1 = TextEditingController(text: widget.initialGtfsRealtimeUrls.elementAtOrNull(0) ?? '');
    _realtime2 = TextEditingController(text: widget.initialGtfsRealtimeUrls.elementAtOrNull(1) ?? '');
    _realtime3 = TextEditingController(text: widget.initialGtfsRealtimeUrls.elementAtOrNull(2) ?? '');
  }

  @override
  void dispose() {
    _gtfsUrl.dispose();
    _realtime1.dispose();
    _realtime2.dispose();
    _realtime3.dispose();
    super.dispose();
  }

  void _applyExample(FeedsInput feed) {
    setState(() {
      _gtfsUrl.text = feed.gtfsUrl ?? '';
      _realtime1.text = feed.gtfsRealtimeUrls.elementAtOrNull(0) ?? '';
      _realtime2.text = feed.gtfsRealtimeUrls.elementAtOrNull(1) ?? '';
      _realtime3.text = feed.gtfsRealtimeUrls.elementAtOrNull(2) ?? '';
    });
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final realtime = [_realtime1.text, _realtime2.text, _realtime3.text].map((u) => u.trim()).where((u) => u.isNotEmpty).toList();
    if (realtime.isEmpty) return;
    final gtfs = _gtfsUrl.text.trim();
    final query = feedQuery(gtfs.isEmpty ? null : gtfs, realtime);
    context.push('/inspect?$query');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('GTFS Realtime inspector'),
      ),
      body: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                _UrlField(
                  controller: _gtfsUrl,
                  labelText: 'GTFS URL',
                  hintText: 'https://example.com/gtfs.zip',
                  helperText: 'If GTFS provided, additional information will be shown',
                ),
                _UrlField(
                  controller: _realtime1,
                  labelText: 'GTFS REALTIME URL',
                  hintText: 'https://example.com/trip_updates.pb',
                  helperText: 'At least one GTFS Realtime feed must be provided',
                  required: true,
                ),
                _UrlField(
                  controller: _realtime2,
                  labelText: 'GTFS REALTIME URL',
                  hintText: 'https://example.com/vehicle_positions.pb',
                ),
                _UrlField(
                  controller: _realtime3,
                  labelText: 'GTFS REALTIME URL',
                  hintText: 'https://example.com/service_alerts.pb',
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: ElevatedButton(
                    onPressed: _submit,
                    child: const Padding(
                      padding: EdgeInsets.all(16),
                      child: Text('Inspect'),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 32),
                  child: Wrap(
                    alignment: WrapAlignment.center,
                    children: [
                      for (final feed in _exampleFeeds.entries)
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: 6,
                            horizontal: 4,
                          ),
                          child: ActionChip(
                            label: Text(feed.key),
                            onPressed: () => _applyExample(feed.value),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _UrlField extends StatelessWidget {
  final TextEditingController controller;
  final String labelText;
  final String hintText;
  final String? helperText;
  final bool required;

  const _UrlField({
    required this.controller,
    required this.labelText,
    required this.hintText,
    this.helperText,
    this.required = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        keyboardType: TextInputType.url,
        decoration: InputDecoration(
          labelText: labelText,
          hintText: hintText,
          helperText: helperText,
          helperMaxLines: 3,
        ),
        validator: (value) {
          final text = value?.trim() ?? '';
          if (required && text.isEmpty) return 'Please enter valid URL';
          return urlValidator(text);
        },
      ),
    );
  }
}
