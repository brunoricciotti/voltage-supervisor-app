import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../models/voltage_file.dart';

class PlotPage extends StatelessWidget {
  final VoltageFile archivo;

  const PlotPage({super.key, required this.archivo});

  double adcToVoltage(int adcValue) {
    const double m = 0.1954;
    const double b = -399.8;
    return m * adcValue + b;
  }

  @override
  Widget build(BuildContext context) {
    final spots = (archivo.valores?.asMap().entries.map(
      (e) => FlSpot(
        e.key * 0.05,           // índice como X
        adcToVoltage(e.value),        // valor como Y
      ),
    ).toList()) ?? <FlSpot>[];

        return Scaffold(
      appBar: AppBar(
        title: Text("Señal: ${archivo.fechaFormateada()}"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: LineChart(
          LineChartData(
            minY: -500,
            maxY: 500,
            titlesData: FlTitlesData(
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 40,
                  interval: 20, // cada 5 ms
                  getTitlesWidget: (value, meta) => Text("${value.toStringAsFixed(0)} ms"),
                ),
              ),
              topTitles: AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              rightTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 60,
                  interval: 100, // cada 100 V
                  getTitlesWidget: (value, meta) =>
                      Text("${value.toInt()} V"),
                ),
              ),
              leftTitles: AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
            ),
            lineBarsData: [
              LineChartBarData(
                spots: spots,
                isCurved: false,
                dotData: FlDotData(show: false),
                color: Colors.blue,
                barWidth: 2,
              ),
            ],
          ),
        ),
      ),
    );
  }
}