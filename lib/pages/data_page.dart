import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'plot_page.dart';
import '../globals.dart';
import '../models/voltage_file.dart';

class DataPage extends StatefulWidget {

  @override
  _DataPageState createState() => _DataPageState();
}

class _DataPageState extends State<DataPage> {

  late Future<List<VoltageFile>> voltageFiles;
  String idSeleccionado = "0";
  bool _cargado = false;

  Future<List<VoltageFile>> listarFilenamesFromId() async {
    final resp = await http.get(Uri.parse('$baseUrl/filenames/$idSeleccionado'));
    if (resp.statusCode == 200) {
      final decoded = jsonDecode(resp.body);
      final List<dynamic> listaData = decoded['data'];

      return listaData.map((item) => VoltageFile.fromJson(item)).toList();
    } else {
      return [];
    }
  }

  getDataFromFile(String filename) async {

    filename = filename.replaceAll('/', '-'); // esto evita que el endpoint falle
    final resp = await http.get(Uri.parse('$baseUrl/datos/archivo/$filename'));
    if (resp.statusCode == 200) {
      final decoded = jsonDecode(resp.body);
      final dynamic dataField = decoded['data'];
      final List<dynamic> listaData = dataField is List ? dataField : [dataField];
      final List<int> valores = listaData
        .where((item) => item['valores'] != null) // solo si hay valores
        .expand((item) => List<int>.from(item['valores']))
        .toList();
      return valores;
      
    } else {
      return <int>[];
    }
  }

  String formatearFechaDesdeArchivo(String archivo) {
    // archivo = "ID5/20250813_131428_190259.bin"
    final partes = archivo.split('/');
    if (partes.length < 2) return archivo; // si no coincide el formato

    final nombre = partes[1].replaceAll('.bin', ''); 
    // nombre = "20250813_131428_190259"

    final fechaPartes = nombre.split('_');
    if (fechaPartes.length < 3) return archivo;

    final fechaStr = fechaPartes[0]; // "20250813"
    final horaStr = fechaPartes[1]; // "131428"

    final anio = int.parse(fechaStr.substring(0, 4));
    final mes = int.parse(fechaStr.substring(4, 6));
    final dia = int.parse(fechaStr.substring(6, 8));

    final hora = int.parse(horaStr.substring(0, 2));
    final minuto = int.parse(horaStr.substring(2, 4));
    final segundo = int.parse(horaStr.substring(4, 6));

    final fecha = DateTime(anio, mes, dia, hora, minuto, segundo);
    return "${fecha.day.toString().padLeft(2, '0')}/"
          "${fecha.month.toString().padLeft(2, '0')}/"
          "${fecha.year} ${fecha.hour.toString().padLeft(2, '0')}:"
          "${fecha.minute.toString().padLeft(2, '0')}:"
          "${fecha.second.toString().padLeft(2, '0')}";
  }

  
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_cargado) {
      final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
      idSeleccionado = args['id'];

      voltageFiles = listarFilenamesFromId();

      _cargado = true;
    }
  }

  @override
  void initState() {
    super.initState();
  }

  Future<void> _refresh() async {
    setState(() {
      voltageFiles = listarFilenamesFromId();
    });
    await voltageFiles;
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title: Text("Datos ID: $idSeleccionado"),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      backgroundColor: Color(0xFFE3F2FD),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: FutureBuilder<List<VoltageFile>>(
          future: voltageFiles,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Center(child: CircularProgressIndicator());
            } else if (snapshot.hasError) {
              return Center(child: Text("Error al cargar ids"));
            } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return Center(child: Text("No hay ids disponibles"));
            } else {
              final voltageDataList = snapshot.data!;
              return ListView.builder(
                itemCount: voltageDataList.length,
                itemBuilder: (context, index) {
                  final archivo = voltageDataList[index];
                  return Card(
                    margin: EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                    child: ListTile(
                      title: Text("Archivo: ${archivo.archivo}"),
                      subtitle: Text("Fecha: ${archivo.fechaFormateada()}"),
                      trailing: Icon(Icons.arrow_forward_ios),
                      onTap: () async { 
                        final listaDeValores = await getDataFromFile(archivo.archivo);

                        archivo.valores = listaDeValores;
                        if (context.mounted) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => PlotPage(archivo: archivo),
                            ),
                          );
                        }
                      },
                    ),
                  );
                },
              );
            }
          },
        ),
      )
    );
  }
}