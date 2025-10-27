import 'package:flutter/material.dart';
import '../models/nota.dart';
import '../db/ayudante_base_datos.dart';
import 'package:intl/intl.dart';

class FormularioNota extends StatefulWidget {
  final Nota? notaExistente;

  const FormularioNota({Key? key, this.notaExistente}) : super(key: key);

  @override
  State<FormularioNota> createState() => _FormularioNotaState();
}

class _FormularioNotaState extends State<FormularioNota> {
  final TextEditingController _tituloController = TextEditingController();
  final TextEditingController _contenidoController = TextEditingController();
  bool _guardando = false;

  @override
  void initState() {
    super.initState();
    if (widget.notaExistente != null) {
      _tituloController.text = widget.notaExistente!.titulo;
      _contenidoController.text = widget.notaExistente!.contenido;
    }
  }

  Future<void> _guardarNota() async {
    setState(() => _guardando = true);

    final String titulo = _tituloController.text.trim();
    final String contenido = _contenidoController.text.trim();

    if (titulo.isEmpty && contenido.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("No puedes guardar una nota vacía")),
      );
      setState(() => _guardando = false);
      return;
    }

    final fechaActual =
        DateFormat("dd/MMM/yyyy hh:mm a").format(DateTime.now());

    try {
      if (widget.notaExistente == null) {
        // Crear nueva nota
        final nuevaNota = Nota(
          titulo: titulo,
          contenido: contenido,
          fecha: fechaActual,
        );
        await AyudanteBaseDatos.instancia.insertarNota(nuevaNota);
      } else {
        // Actualizar nota existente
        final notaEditada = Nota(
          id: widget.notaExistente!.id,
          titulo: titulo,
          contenido: contenido,
          fecha: fechaActual,
        );
        await AyudanteBaseDatos.instancia.actualizarNota(notaEditada);
      }

      setState(() => _guardando = false);
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      setState(() => _guardando = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error al guardar la nota: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    String horaGuardado =
        DateFormat("hh:mm a").format(DateTime.now());

    return Scaffold(
      backgroundColor: const Color(0xFF1E1E1E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF2C2C2C),
        title: const Text(
          'My Notas',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, color: Colors.white),
            itemBuilder: (context) => [
              const PopupMenuItem(value: "borrar", child: Text("Eliminar nota")),
            ],
            onSelected: (value) async {
              if (value == "borrar" && widget.notaExistente != null) {
                await AyudanteBaseDatos.instancia
                    .eliminarNota(widget.notaExistente!.id!);
                if (mounted) Navigator.pop(context, true);
              }
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _tituloController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: "Título...",
                hintStyle: const TextStyle(color: Colors.grey),
                enabledBorder: OutlineInputBorder(
                  borderSide: const BorderSide(color: Colors.blueAccent),
                  borderRadius: BorderRadius.circular(10),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: const BorderSide(color: Colors.blueAccent, width: 2),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: TextField(
                controller: _contenidoController,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: "Escribe tu nota aquí...",
                  hintStyle: const TextStyle(color: Colors.grey),
                  enabledBorder: OutlineInputBorder(
                    borderSide: const BorderSide(color: Colors.blueAccent),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: const BorderSide(color: Colors.blueAccent, width: 2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                maxLines: null,
                keyboardType: TextInputType.multiline,
              ),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "Guardado automáticamente: $horaGuardado",
                style: const TextStyle(color: Colors.grey, fontSize: 13),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.lightBlueAccent,
        child: _guardando
            ? const CircularProgressIndicator(color: Colors.white)
            : const Icon(Icons.check, color: Colors.white),
        onPressed: _guardarNota,
      ),
    );
  }
}
