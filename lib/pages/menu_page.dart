import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../globals.dart';

class MenuPage extends StatefulWidget {
  @override
  _MenuPageState createState() => _MenuPageState();
}

class _MenuPageState extends State<MenuPage> {

  late Future<List<String>> ids;

  Future<List<String>> listarIds() async {
    List<String> m_ids = [];
    final resp = await http.get(Uri.parse('$baseUrl/ids'));
    if (resp.statusCode == 200) {
      final data = jsonDecode(resp.body);
      print("Ids disponibles: ${data['ids']}");
      m_ids = List<String>.from(data["ids"]);
    } else {
      print("Error: ${resp.statusCode}");
      m_ids = [];
    }
    return m_ids;

  }

  @override
  void initState() {
    super.initState();
    ids = listarIds(); // Llamada inicial
  }

    Future<void> _refresh() async {
      setState(() {
        ids = listarIds(); // vuelve a cargar la lista
      });
      await ids;
    }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('ID'),
      ),
      backgroundColor: Color(0xFFE3F2FD),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child:FutureBuilder<List<String>>(
          future: ids,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Center(child: CircularProgressIndicator());
            } else if (snapshot.hasError) {
              return Center(child: Text("Error al cargar ids"));
            } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return Center(child: Text("No hay ids disponibles"));
            } else {
              final idList = snapshot.data!;
              return ListView.builder(
                itemCount: idList.length,
                itemBuilder: (context, index) {
                  return Card(
                    margin: EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                    child: ListTile(
                      title: Text(
                        'ID: ${idList[index]}',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      trailing: Icon(Icons.arrow_forward_ios),
                      onTap: () {
                        Navigator.pushNamed(context, '/data', arguments: {'id': idList[index]});
                      },
                    ),
                  );
                },
              );
            }
          },
        ),
      ),
    );
  }
}