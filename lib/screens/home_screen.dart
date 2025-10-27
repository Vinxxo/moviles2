import 'package:flutter/material.dart';
import '../models/nota.dart';
import '../widgets/nota_card.dart';
import '../db/ayudante_base_datos.dart';
import 'package:intl/intl.dart';
import '../pages/formulario_nota.dart';

class HomeScreen extends StatefulWidget {
  HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Nota> notes = [];

  @override
  void initState() {
    super.initState();
    _cargarNotas();
  }

  Future<void> _cargarNotas() async {
    final notasCargadas = await AyudanteBaseDatos.instancia.obtenerNotas();
    setState(() {
      notes = notasCargadas;
    });
  }

  @override
  Widget build(BuildContext context) {
    // Formatear la fecha actual
    String currentDate =
        DateFormat("dd/MMM/yyyy hh:mm a").format(DateTime.now());

    return Scaffold(
      backgroundColor: const Color(0xFF1E1E1E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF2C2C2C),
        title: const Text(
          'My Notas',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: Colors.white),
            onPressed: () {},
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, color: Colors.white),
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: "config",
                child: Text("Configuración"),
              ),
              const PopupMenuItem(
                value: "about",
                child: Text("Acerca de"),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: notes.length,
              itemBuilder: (context, index) {
                return NoteCard(
                  note: notes[index],
                  onDelete: _cargarNotas,
                  onEdit: _cargarNotas,
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Text(
              currentDate,
              style: const TextStyle(color: Colors.grey, fontSize: 14),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.tealAccent[700],
        child: const Icon(Icons.add, color: Colors.white),
        onPressed: () async {
          final resultado = await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const FormularioNota()),
          );
          if (resultado == true) {
            _cargarNotas();
          }
        },
      ),
    );
  }
}
