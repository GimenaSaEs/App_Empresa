import 'package:flutter/material.dart';
import 'reserva_model.dart';
import 'reserva_service.dart';
import 'confirmacion_reserva_screen.dart';

class SeleccionFechaHoraScreen extends StatefulWidget {
  final Mesa mesa;
  final int numeroPersonas;
  final String usuarioId;

  const SeleccionFechaHoraScreen({
    super.key,
    required this.mesa,
    required this.numeroPersonas,
    required this.usuarioId,
  });

  @override
  State<SeleccionFechaHoraScreen> createState() => _SeleccionFechaHoraScreenState();
}

class _SeleccionFechaHoraScreenState extends State<SeleccionFechaHoraScreen> {
  final ReservaService _reservaService = ReservaService();
  DateTime _fechaSeleccionada = DateTime.now();
  String? _horaSeleccionada;
  bool _cargando = false;

  List<String> get _horasDisponibles {
    List<String> horas = [];
    for (int i = 12; i <= 22; i++) {
      horas.add('${i.toString().padLeft(2, '0')}:00');
    }
    return horas;
  }

  Future<void> _seleccionarFecha() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _fechaSeleccionada,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(Duration(days: 30)),
    );
    if (picked != null && picked != _fechaSeleccionada) {
      setState(() {
        _fechaSeleccionada = picked;
        _horaSeleccionada = null;
      });
    }
  }

  Future<bool> _verificarDisponibilidad() async {
    if (_horaSeleccionada == null) return false;
    
    final partesHora = _horaSeleccionada!.split(':');
    final hora = int.parse(partesHora[0]);
    final minuto = int.parse(partesHora[1]);
    
    final fechaHora = DateTime(
      _fechaSeleccionada.year,
      _fechaSeleccionada.month,
      _fechaSeleccionada.day,
      hora,
      minuto,
    );

    return await _reservaService.verificarDisponibilidad(widget.mesa.id, fechaHora);
  }

  void _continuarADatosPersonales() async {
    if (_horaSeleccionada == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Por favor selecciona una hora')),
      );
      return;
    }

    setState(() {
      _cargando = true;
    });

    try {
      final disponible = await _verificarDisponibilidad();
      if (!mounted) return;
      
      if (!disponible) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('La mesa no está disponible en este horario')),
        );
        setState(() {
          _cargando = false;
        });
        return;
      }

      final partesHora = _horaSeleccionada!.split(':');
      final hora = int.parse(partesHora[0]);
      final minuto = int.parse(partesHora[1]);
      
      final fechaHora = DateTime(
        _fechaSeleccionada.year,
        _fechaSeleccionada.month,
        _fechaSeleccionada.day,
        hora,
        minuto,
      );

      if (!mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ConfirmacionReservaScreen(
            mesa: widget.mesa,
            numeroPersonas: widget.numeroPersonas,
            fechaHora: fechaHora,
            usuarioId: widget.usuarioId,
          ),
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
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
      appBar: AppBar(
        title: Text('Seleccionar Fecha y Hora'),
        backgroundColor: Colors.deepOrange,
      ),
      body: _cargando
          ? Center(child: CircularProgressIndicator())
          : Padding(
              padding: EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Card(
                    child: Padding(
                      padding: EdgeInsets.all(16.0),
                      child: Row(
                        children: [
                          Icon(Icons.table_restaurant, color: Colors.deepOrange),
                          SizedBox(width: 10),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.mesa.nombre,
                                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                              ),
                              Text('${widget.numeroPersonas} personas'),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  
                  SizedBox(height: 20),
                  
                  Card(
                    child: Padding(
                      padding: EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Seleccionar Fecha',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                          SizedBox(height: 10),
                          ElevatedButton.icon(
                            icon: Icon(Icons.calendar_today),
                            label: Text(
                              '${_fechaSeleccionada.day}/${_fechaSeleccionada.month}/${_fechaSeleccionada.year}',
                            ),
                            onPressed: _seleccionarFecha,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.grey[200],
                              foregroundColor: Colors.black87,
                              minimumSize: Size(double.infinity, 50),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  
                  SizedBox(height: 20),
                  
                  Card(
                    child: Padding(
                      padding: EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Seleccionar Hora',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                          SizedBox(height: 10),
                          DropdownButtonFormField<String>(
                            initialValue: _horaSeleccionada,
                            decoration: InputDecoration(
                              border: OutlineInputBorder(),
                              labelText: 'Selecciona una hora',
                              prefixIcon: Icon(Icons.access_time),
                            ),
                            items: _horasDisponibles.map((String hora) {
                              return DropdownMenuItem<String>(
                                value: hora,
                                child: Text(hora),
                              );
                            }).toList(),
                            onChanged: (String? newValue) {
                              setState(() {
                                _horaSeleccionada = newValue;
                              });
                            },
                          ),
                          SizedBox(height: 10),
                          Text(
                            'Horario disponible: 12:00 - 22:00',
                            style: TextStyle(fontSize: 12, color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                  ),
                  
                  Spacer(),
                  
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _continuarADatosPersonales,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.deepOrange,
                        padding: EdgeInsets.symmetric(vertical: 15),
                      ),
                      child: Text(
                        'CONTINUAR A DATOS PERSONALES',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
