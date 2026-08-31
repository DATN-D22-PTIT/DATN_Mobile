import 'package:flutter/material.dart';
import 'package:datn_utilities/index.dart';
import '../model/weather_model.dart';
import '../repository/weather_repository.dart';

class BodyWeatherWidget extends StatefulWidget {
  const BodyWeatherWidget({super.key});

  @override
  State<BodyWeatherWidget> createState() => _BodyWeatherWidgetState();
}

class _BodyWeatherWidgetState extends State<BodyWeatherWidget> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<WeatherRepository>().fetchWeather("Hà Nội");
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearch() {
    final query = _searchController.text.trim();
    if (query.isNotEmpty) {
      context.read<WeatherRepository>().fetchWeather(query);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildSearchBar(),
        Expanded(
          child: SelectorBase<WeatherRepository>(
            selector: (ctx, p) => p.statusWeather,
            contextParrent: context,
            onRepositorySuccess: (repo) {
              final p = repo as WeatherRepository;
              if (p.weather == null) {
                return const EmptyListIndicator(
                  title: "Không có dữ liệu thời tiết",
                );
              }
              return _buildWeatherContent(p.weather!);
            },
            onRepositoryNoData: (repo) => const EmptyListIndicator(
              title: "Không tìm thấy dữ liệu",
              message: "Vui lòng kiểm tra lại tên thành phố.",
            ),
            onRepositoryError: (repo) => ErrorIndicator(
              error: repo.error,
              onTryAgain: () {
                final currentCity = context.read<WeatherRepository>().currentCity;
                context.read<WeatherRepository>().fetchWeather(currentCity);
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: "Nhập tên thành phố (vd: Hà Nội, Đà Nẵng...)",
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16),
              ),
              onSubmitted: (_) => _onSearch(),
            ),
          ),
          const SizedBox(width: 8),
          CircleAvatar(
            backgroundColor: Colors.blueAccent,
            child: IconButton(
              icon: const Icon(Icons.arrow_forward, color: Colors.white),
              onPressed: _onSearch,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeatherContent(WeatherModel data) {
    IconData weatherIcon;
    Color themeColor;

    switch (data.condition.toLowerCase()) {
      case 'rain':
        weatherIcon = Icons.umbrella;
        themeColor = Colors.blueGrey;
        break;
      case 'clouds':
        weatherIcon = Icons.cloud;
        themeColor = Colors.lightBlue.shade300;
        break;
      case 'clear':
      default:
        weatherIcon = Icons.wb_sunny;
        themeColor = Colors.orangeAccent;
        break;
    }

    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
        child: Column(
          children: [
            Text(
              data.cityName,
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              data.description.toUpperCase(),
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: Colors.grey.shade600,
              ),
            ),
            const SizedBox(height: 24),
            Icon(
              weatherIcon,
              size: 100,
              color: themeColor,
            ),
            const SizedBox(height: 24),
            Text(
              "${data.temperature.toStringAsFixed(1)}°C",
              style: const TextStyle(
                fontSize: 64,
                fontWeight: FontWeight.w200,
              ),
            ),
            const SizedBox(height: 32),
            Container(
              padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildWeatherDetail(
                    icon: Icons.water_drop,
                    title: "Độ ẩm",
                    value: "${data.humidity.toStringAsFixed(0)}%",
                  ),
                  Container(height: 40, width: 1, color: Colors.grey.shade300),
                  _buildWeatherDetail(
                    icon: Icons.air,
                    title: "Tốc độ gió",
                    value: "${data.windSpeed.toStringAsFixed(1)} m/s",
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWeatherDetail({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Column(
      children: [
        Icon(icon, color: Colors.blueAccent, size: 28),
        const SizedBox(height: 8),
        Text(
          title,
          style: const TextStyle(fontSize: 12, color: Colors.grey),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}
