import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

// Modelo de Reserva
class Reservation {
  final String name;
  final String type;
  final DateTime date;

  Reservation({required this.name, required this.type, required this.date});
}

// Provider de Reservas
class ReservationProvider with ChangeNotifier {
  final List<Reservation> _reservations = [];

  List<Reservation> get reservations => _reservations;

  void addReservation(Reservation reservation) {
    _reservations.add(reservation);
    notifyListeners();
  }
}

// Función para simular API
Future<List<Reservation>> fetchReservations() async {
  await Future.delayed(const Duration(seconds: 1));
  final data = [
    {"name": "Juan Pérez", "type": "Hotel", "date": "2025-10-01"},
    {"name": "Ana López", "type": "Restaurante", "date": "2025-10-02"},
  ];
  return data
      .map(
        (json) => Reservation(
          name: json['name']!,
          type: json['type']!,
          date: DateTime.parse(json['date']!),
        ),
      )
      .toList();
}

// Main
void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => ReservationProvider(),
      child: const MyApp(),
    ),
  );
}

// Aplicación
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'App de Reservas Flutter',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const HomeScreen(),
    );
  }
}

// Pantalla Principal
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController nameController = TextEditingController();
  String selectedOption = 'Hotel';
  DateTime? selectedDate;

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => selectedDate = picked);
  }

  void _confirmReservation(BuildContext context) {
    if (nameController.text.isEmpty ||
        selectedOption.isEmpty ||
        selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Completa todos los campos')),
      );
      return;
    }
    final reservation = Reservation(
      name: nameController.text,
      type: selectedOption,
      date: selectedDate!,
    );
    Provider.of<ReservationProvider>(
      context,
      listen: false,
    ).addReservation(reservation);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Reserva confirmada!')));
    nameController.clear();
    setState(() {
      selectedOption = 'Hotel';
      selectedDate = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Reservas')),
      bottomNavigationBar: BottomNavigationBar(
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(
            icon: Icon(Icons.list),
            label: 'Mis Reservas',
          ),
        ],
        onTap: (index) {
          if (index == 1) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ReservationListScreen()),
            );
          }
        },
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'Nombre'),
            ),
            const SizedBox(height: 16),
            DropdownButton<String>(
              value: selectedOption,
              isExpanded: true,
              items: ['Hotel', 'Restaurante']
                  .map(
                    (e) => DropdownMenuItem<String>(value: e, child: Text(e)),
                  )
                  .toList(),
              onChanged: (value) => setState(() => selectedOption = value!),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Text(
                  selectedDate == null
                      ? 'Selecciona una fecha'
                      : 'Fecha: ${selectedDate!.toLocal()}'.split(' ')[0],
                ),
                const Spacer(),
                ElevatedButton(
                  onPressed: () => _selectDate(context),
                  child: const Text('Elegir Fecha'),
                ),
              ],
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () => _confirmReservation(context),
              child: const Text('Confirmar Reserva'),
            ),
          ],
        ),
      ),
    );
  }
}

// Pantalla de Lista de Reservas
class ReservationListScreen extends StatelessWidget {
  const ReservationListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ReservationProvider>(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Mis Reservas')),
      body: provider.reservations.isEmpty
          ? const Center(child: Text('No tienes reservas'))
          : ListView.builder(
              itemCount: provider.reservations.length,
              itemBuilder: (context, index) {
                final res = provider.reservations[index];
                return Card(
                  margin: const EdgeInsets.all(8),
                  child: ListTile(
                    title: Text('${res.name} - ${res.type}'),
                    subtitle: Text(
                      'Fecha: ${res.date.toLocal()}'.split(' ')[0],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
