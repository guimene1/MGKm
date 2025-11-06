import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class VerClientesPage extends StatelessWidget {
  const VerClientesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final FirebaseFirestore firestore = FirebaseFirestore.instance;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          'Lista de Clientes',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: Colors.green,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: firestore.collection('clientes').orderBy('nome').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("Nenhum cliente cadastrado."));
          }

          final docs = snapshot.data!.docs;

          // Agrupar clientes por tipoCliente
          final Map<String, List<Map<String, dynamic>>> clientesPorTipo = {};
          for (var doc in docs) {
            final data = doc.data() as Map<String, dynamic>;
            final tipo = data['tipoCliente'] ?? 'Sem categoria';
            clientesPorTipo.putIfAbsent(tipo, () => []).add(data);
          }

          return ListView(
            padding: const EdgeInsets.all(10),
            children: clientesPorTipo.entries.map((entry) {
              final tipo = entry.key;
              final clientes = entry.value;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Cabeçalho da categoria
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 5),
                    child: Text(
                      tipo.toUpperCase(),
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.green[900],
                      ),
                    ),
                  ),
                  // Lista de clientes da categoria
                  ...clientes.map((cliente) {
                    return Card(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      color: Colors.green[50],
                      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 5),
                      child: ListTile(
                        leading: Icon(Icons.person, color: Colors.green[800], size: 35),
                        title: Text(
                          cliente['nome'] ?? 'Sem nome',
                          style: TextStyle(
                            color: Colors.green[900],
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        subtitle: Text(cliente['email'] ?? ''),
                      ),
                    );
                  }),
                ],
              );
            }).toList(),
          );
        },
      ),
    );
  }
}
