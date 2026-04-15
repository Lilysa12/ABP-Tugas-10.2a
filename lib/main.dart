import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(ModNetworking());
}

class ModNetworking extends StatefulWidget {
  ModNetworking({Key? key}) : super(key: key);

  @override
  _ModNetworkingState createState() => _ModNetworkingState();
}

class _ModNetworkingState extends State<ModNetworking> {
  List<Map> data = [];

  @override
  void initState() {
    super.initState();
    getData(); // Menarik data API saat aplikasi pertama kali dibuka
  }

  // Fungsi untuk menarik data dari API Gempa USGS
  // Fungsi untuk menarik data dari API Gempa USGS
  Future<void> getData() async {
    try {
      var res = await http.get(Uri.parse(
          'https://earthquake.usgs.gov/fdsnws/event/1/query?format=geojson&starttime=2025-03-15&endtime=2025-03-16&limit=20'));
      
      // Kita print dulu hasil dari internet ke layar bawah (Debug Console)
      print("Status Code: ${res.statusCode}");
      print("Isi Body: ${res.body}");

      // Cek apakah server membalas dengan sukses (Kode 200 = OK)
      if (res.statusCode == 200) {
        List<Map> tmp = [];
        var d = jsonDecode(res.body); 
        
        for (int i = 0; i < d['features'].length; i++) {
          tmp.add({
            'desc': d['features'][i]['properties']['title'],
            'type': d['features'][i]['properties']['type']
          });
        }
        
        setState(() {
          data = tmp;
        });
      } else {
        print("Gagal mengambil data. Server membalas dengan kode: ${res.statusCode}");
      }
    } catch (e) {
      // Menangkap error jika internet putus
      print("Terjadi kesalahan koneksi: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Data Gempa',
      theme: ThemeData(
        primarySwatch: Colors.green,
      ),
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        appBar: AppBar(
          title: const Text('Data Gempa'), 
          backgroundColor: Colors.blue,
        ),
        backgroundColor: Colors.white,
        body: SafeArea(
          child: ListView.builder(
            itemCount: data.length,
            itemBuilder: (context, index) {
              return Card(
                color: Colors.green,
                child: Container(
                  padding: const EdgeInsets.only(bottom: 25, top: 20, left: 10, right: 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Membungkus teks deskripsi agar tidak error overflow saat judul gempa terlalu panjang
                      Expanded(
                        child: Text(
                          data[index]["desc"], 
                          style: const TextStyle(color: Colors.black87, fontSize: 18)
                        ),
                      ),
                      const SizedBox(width: 10),
                      Container(
                        width: 100,
                        child: Text(
                          data[index]["type"], 
                          style: const TextStyle(color: Colors.black45, fontSize: 18),
                          textAlign: TextAlign.right,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}