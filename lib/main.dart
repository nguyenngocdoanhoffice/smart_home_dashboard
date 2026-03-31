import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

void main() {
  runApp(const MyApp());
}

// ================= APP =================
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: HomePage(),
    );
  }
}

// ================= MODEL THIẾT BỊ =================
class Device {
  String name;
  IconData icon;
  bool isOn;

  Device({required this.name, required this.icon, this.isOn = false});
}

// ================= HOME PAGE =================
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // Danh sách thiết bị
  List<Device> devices = [
    Device(name: "Living Room Light", icon: Icons.lightbulb),
    Device(name: "Bedroom AC", icon: Icons.ac_unit),
    Device(name: "Home Wi-Fi", icon: Icons.wifi),
    Device(name: "Smart Fridge", icon: Icons.kitchen),
  ];

  // ================= BIẾN THỜI TIẾT =================
  double temp = 0;
  int humidity = 0;
  bool isLoading = true;

// ================= LẤY API =================
  Future<void> fetchWeather() async {
    final url = Uri.parse(
        "https://api.weatherapi.com/v1/current.json?key=5fcf9a02d6c646b2ba612307263103&q=Hanoi");

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        setState(() {
          temp = data["current"]["temp_c"];
          humidity = data["current"]["humidity"];
          isLoading = false;
        });
      } else {
        // fallback nếu API lỗi
        setState(() {
          temp = 28;
          humidity = 70;
          isLoading = false;
        });
      }
    } catch (e) {
      // fallback nếu mất mạng
      setState(() {
        temp = 28;
        humidity = 70;
        isLoading = false;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    fetchWeather();
  }

  // Đếm số thiết bị đang bật
  int get activeDevices => devices.where((d) => d.isOn).length;

  @override
  Widget build(BuildContext context) {
    // Responsive: đổi số cột theo hướng màn hình
    int crossAxisCount =
    MediaQuery.of(context).orientation == Orientation.portrait
        ? 2
        : 4;

    return Scaffold(
      backgroundColor: Colors.grey[100],

      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // ================= HEADER =================
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Good Morning, Doanh!",
                      style:
                      TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    Text("${DateTime.now()}"),
                  ],
                ),
                const CircleAvatar(
                  radius: 25,
                  backgroundImage:
                  NetworkImage("https://i.pravatar.cc/150"),
                )
              ],
            ),

            const SizedBox(height: 20),

            // ================= WEATHER CARD =================
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: const LinearGradient(
                  colors: [Color(0xFF4facfe), Color(0xFF6a11cb)],
                ),
              ),
              child: isLoading
                  ? const Center(
                  child: CircularProgressIndicator(color: Colors.white))
                  : Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text("Hanoi",
                          style: TextStyle(color: Colors.white)),
                      SizedBox(height: 10),
                      Icon(Icons.wb_sunny,
                          color: Colors.white, size: 40),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text("${temp.toStringAsFixed(1)}°C",
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 28,
                              fontWeight: FontWeight.bold)),
                      Text("Humidity: $humidity%",
                          style: const TextStyle(color: Colors.white)),
                    ],
                  )
                ],
              ),
            ),

            const SizedBox(height: 20),

            // ================= TIÊU ĐỀ =================
            const Align(
              alignment: Alignment.centerLeft,
              child: Text("Smart Devices",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ),

            const SizedBox(height: 10),

            // ================= GRID VIEW =================
            Expanded(
              child: GridView.builder(
                itemCount: devices.length,
                gridDelegate:
                SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: crossAxisCount,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                ),
                itemBuilder: (context, index) {
                  final device = devices[index];

                  return GestureDetector(
                    onTap: () {
                      // Chuyển sang màn chi tiết
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => DetailScreen(device: device),
                        ),
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        // Đổi màu theo trạng thái
                        color: device.isOn
                            ? Colors.blue[100]
                            : Colors.grey[300],
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Column(
                        mainAxisAlignment:
                        MainAxisAlignment.spaceBetween,
                        children: [
                          // HERO ANIMATION
                          Hero(
                            tag: device.name,
                            child: Icon(device.icon, size: 35),
                          ),

                          Text(device.name),

                          // SWITCH ON/OFF
                          Switch(
                            value: device.isOn,
                            onChanged: (value) {
                              setState(() {
                                device.isOn = value;
                              });
                            },
                          )
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            // ================= ĐẾM THIẾT BỊ =================
            Text("$activeDevices devices are running")
          ],
        ),
      ),

      // ================= BOTTOM NAV =================
      bottomNavigationBar: BottomNavigationBar(
        items: [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
          BottomNavigationBarItem(
              icon: Icon(Icons.bar_chart), label: "Statistics"),
          BottomNavigationBarItem(
              icon: Icon(Icons.settings), label: "Settings"),
        ],
      ),
    );
  }
}

// ================= DETAIL SCREEN =================
class DetailScreen extends StatefulWidget {
  final Device device;

  const DetailScreen({super.key, required this.device});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  double power = 50;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.device.name)),

      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // HERO ANIMATION
            Hero(
              tag: widget.device.name,
              child: Icon(widget.device.icon, size: 100),
            ),

            const SizedBox(height: 30),

            Text("Power: ${power.toInt()}%"),

            Slider(
              value: power,
              min: 0,
              max: 100,
              onChanged: (value) {
                setState(() {
                  power = value;
                });
              },
            )
          ],
        ),
      ),
    );
  }
}