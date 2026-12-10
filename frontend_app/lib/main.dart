import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(
    const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: FormularioSeniorSafe(),
    ),
  );
}

class FormularioSeniorSafe extends StatefulWidget {
  const FormularioSeniorSafe({super.key});

  @override
  State<FormularioSeniorSafe> createState() => _FormularioSeniorSafeState();
}

class _FormularioSeniorSafeState extends State<FormularioSeniorSafe> {
  final _nombreController = TextEditingController();
  final _edadController = TextEditingController();
  final _faseController = TextEditingController();
  final _nivelController = TextEditingController();
  final _sensorController = TextEditingController();

  String _resultadoIA = "Ingresa los datos y presiona Evaluar";
  Color _colorCaja = Colors.grey.shade200;
  bool _cargando = false;

  @override
  void dispose() {
    _nombreController.dispose();
    _edadController.dispose();
    _faseController.dispose();
    _nivelController.dispose();
    _sensorController.dispose();
    super.dispose();
  }

  Future<void> evaluarSensor() async {
    if (_nombreController.text.trim().isEmpty ||
        _edadController.text.trim().isEmpty ||
        _faseController.text.trim().isEmpty ||
        _nivelController.text.trim().isEmpty ||
        _sensorController.text.trim().isEmpty) {
      setState(() {
        _resultadoIA = "Complete todos los campos antes de evaluar";
        _colorCaja = Colors.orange;
      });
      return;
    }

    final edad = int.tryParse(_edadController.text.trim());
    if (edad == null) {
      setState(() {
        _resultadoIA = "Ingrese una edad válida en números.";
        _colorCaja = Colors.orange;
      });
      return;
    }
    if (edad < 55) {
      setState(() {
        _resultadoIA = "La edad ingresada no corresponde a un adulto mayor (debe ser 55 o más).";
        _colorCaja = Colors.orange;
      });
      return;
    }
    final nivelRiesgo = int.tryParse(_nivelController.text.trim());
    if (nivelRiesgo == null || nivelRiesgo < 0 || nivelRiesgo > 1) {
      setState(() {
        _resultadoIA = "Nivel de riesgo no válido.";
        _colorCaja = Colors.orange;
      });
      return;
    }
    final sensorEstado = _sensorController.text.trim().toLowerCase();
    if (sensorEstado != 'normal' && sensorEstado != 'sin_movimiento') {
      setState(() {
        _resultadoIA =
            "Sensor de movimiento INVALIDO: usa normal o sin_movimiento.";
        _colorCaja = Colors.orange;
      });
      return;
    }

    setState(() {
      _cargando = true;
    });

    final url = Uri.parse('http://127.0.0.1:8000/evaluar_sensor');

    try {
      final respuesta = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'nombre_paciente': _nombreController.text.trim(),
          'edad': edad,
          'fase_etapa': _faseController.text.trim(),
          'nivel_riesgo': nivelRiesgo,
          'sensor_movimiento': _sensorController.text.trim(),
        }),
      );

      if (respuesta.statusCode == 200) {
        final datos = jsonDecode(respuesta.body);
        setState(() {
          _resultadoIA = "${datos['estado']} - ${datos['accion']}";
          if (datos['estado'].toString().contains('CRÍTICO')) {
            _colorCaja = Colors.red;
          } else {
            _colorCaja = Colors.lightGreen.shade400;
          }
        });
      } else {
        setState(() {
          _resultadoIA =
              "Error en la respuesta del servidor (${respuesta.statusCode})";
          _colorCaja = Colors.red;
        });
      }
    } catch (e) {
      setState(() {
        _resultadoIA = "Error de conexión con el servidor";
        _colorCaja = Colors.red;
      });
    } finally {
      if (mounted) {
        setState(() {
          _cargando = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE0F2FE),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0284C7),
        foregroundColor: Colors.white,
        centerTitle: true,
        title: const Text(''),
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset('assets/images/fondo.jpg', fit: BoxFit.cover),
          ),
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 550),
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.7),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: const Color(0xFF0284C7),
                      width: 1.5,
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'Senior Safe',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF0284C7),
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _nombreController,
                        decoration: InputDecoration(
                          labelText: 'Nombre del paciente',
                          prefixIcon: const Icon(
                            Icons.person,
                            color: Color(0xFF0284C7),
                          ),
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _edadController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: 'Edad',
                          prefixIcon: const Icon(
                            Icons.cake,
                            color: Color(0xFF0284C7),
                          ),
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _faseController,
                        decoration: InputDecoration(
                          labelText: 'Fase / Etapa',
                          prefixIcon: const Icon(
                            Icons.psychology,
                            color: Color(0xFF0284C7),
                          ),
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _nivelController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: 'Nivel de riesgo',
                          prefixIcon: const Icon(
                            Icons.speed,
                            color: Color(0xFF0284C7),
                          ),
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _sensorController,
                        decoration: InputDecoration(
                          labelText: 'Sensor de movimiento',
                          prefixIcon: const Icon(
                            Icons.sensors,
                            color: Color(0xFF0284C7),
                          ),
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton(
                        onPressed: _cargando ? null : evaluarSensor,
                        child: Text(_cargando ? 'Evaluando...' : 'Evaluar'),
                      ),
                      const SizedBox(height: 20),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: _colorCaja,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          _resultadoIA,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
