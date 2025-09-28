import 'package:flutter/material.dart';

final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();

void main() {
  runApp(const CalendarioApp());
}

class CalendarioApp extends StatelessWidget {
  const CalendarioApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: _navigatorKey,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: DefaultTabController(
        length: 4,
        child: Scaffold(
          floatingActionButton: FloatingActionButton(
            onPressed: () {
              // Mostrar diálogo para añadir tarea
              showDialog(
                context: _navigatorKey.currentContext!,
                builder: (context) => AlertDialog(
                  title: const Text('Añadir tarea'),
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextField(
                        decoration: const InputDecoration(
                          labelText: 'Título',
                          hintText: 'Introduce el título de la tarea',
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        decoration: const InputDecoration(
                          labelText: 'Ubicación',
                          hintText: 'Introduce la ubicación',
                        ),
                      ),
                    ],
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Cancelar'),
                    ),
                    TextButton(
                      onPressed: () {
                        // Aquí iría la lógica para guardar la tarea
                        Navigator.pop(context);
                      },
                      child: const Text('Guardar'),
                    ),
                  ],
                ),
              );
            },
            child: const Icon(Icons.add),
          ),
          appBar: AppBar(
            title: const Text('Calendario'),
            bottom: const TabBar(
              tabs: [
                Tab(icon: Icon(Icons.calendar_month), text: 'Mes'),
                Tab(icon: Icon(Icons.calendar_view_week), text: 'Semana'),
                Tab(icon: Icon(Icons.calendar_view_day), text: 'Día'),
                Tab(icon: Icon(Icons.event_note), text: 'Agenda'),
              ],
            ),
          ),
          body: const TabBarView(
            children: [
              CalendarioMes(),
              CalendarioSemanal(),
              CalendarioDia(),
              CalendarioAgenda(),
            ],
          ),
        ),
      ),
    );
  }
}

class CalendarioMes extends StatefulWidget {
  const CalendarioMes({super.key});

  @override
  State<CalendarioMes> createState() => _CalendarioMesState();
}

class _CalendarioMesState extends State<CalendarioMes> {
  int? diaSeleccionado;
  late int mesActual;
  late int anioActual;

  @override
  void initState() {
    super.initState();
    final ahora = DateTime.now();
    mesActual = ahora.month;
    anioActual = ahora.year;
  }

  void cambiarMes(int nuevoMes) {
    setState(() {
      mesActual = nuevoMes;
      diaSeleccionado = null; // Resetear el día seleccionado al cambiar de mes
    });
  }

  int obtenerDiasEnMes() {
    return DateTime(anioActual, mesActual + 1, 0).day;
  }

  int obtenerDiasEnMesAnterior() {
    final mesAnterior = mesActual > 1 ? mesActual - 1 : 12;
    final anioMesAnterior = mesActual > 1 ? anioActual : anioActual - 1;
    return DateTime(anioMesAnterior, mesAnterior + 1, 0).day;
  }

  int obtenerPrimerDiaSemana() {
    // Obtener el primer día del mes (0 = Domingo, 1 = Lunes, ..., 6 = Sábado)
    final primerDia = DateTime(anioActual, mesActual, 1).weekday;
    // Convertir a nuestro formato donde 0 = Lunes, ..., 6 = Domingo
    return primerDia - 1;
  }

  String obtenerNombreMes() {
    final meses = [
      'Enero', 'Febrero', 'Marzo', 'Abril',
      'Mayo', 'Junio', 'Julio', 'Agosto',
      'Septiembre', 'Octubre', 'Noviembre', 'Diciembre'
    ];
    return meses[mesActual - 1];
  }

  @override
  Widget build(BuildContext context) {
    final diasSemana = ['Lun', 'Mar', 'Mié', 'Jue', 'Vie', 'Sáb', 'Dom'];

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          // Navegación del mes
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.chevron_left),
                onPressed: () {
                  setState(() {
                    if (mesActual > 1) {
                      mesActual--;
                    } else {
                      mesActual = 12;
                      anioActual--;
                    }
                    diaSeleccionado = null;
                  });
                },
              ),
              const SizedBox(width: 16),
              Text(
                '${obtenerNombreMes()} $anioActual',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(width: 16),
              IconButton(
                icon: const Icon(Icons.chevron_right),
                onPressed: () {
                  setState(() {
                    if (mesActual < 12) {
                      mesActual++;
                    } else {
                      mesActual = 1;
                      anioActual++;
                    }
                    diaSeleccionado = null;
                  });
                },
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Cabecera con los días de la semana
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: diasSemana
                .map((dia) => Expanded(
                      child: Center(
                        child: Text(
                          dia,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ))
                .toList(),
          ),
          const SizedBox(height: 8),
          // Cuadrícula de días
          Expanded(
            child: GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                mainAxisSpacing: 4,
                crossAxisSpacing: 4,
              ),
              itemCount: 42, // 6 semanas * 7 días
              itemBuilder: (context, index) {
                final primerDiaSemana = obtenerPrimerDiaSemana();
                final diasMesAnterior = obtenerDiasEnMesAnterior();
                final totalDiasActual = obtenerDiasEnMes();
                
                // Días del mes anterior
                if (index < primerDiaSemana) {
                  final dia = diasMesAnterior - primerDiaSemana + index + 1;
                  return Card(
                    elevation: 0,
                    color: Colors.grey.withOpacity(0.1),
                    child: Center(
                      child: Text(
                        '$dia',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey.withOpacity(0.5),
                        ),
                      ),
                    ),
                  );
                }
                
                // Días del mes actual
                if (index < primerDiaSemana + totalDiasActual) {
                  final diaActual = index - primerDiaSemana + 1;
                  final estaSeleccionado = diaSeleccionado == diaActual;
                  return InkWell(
                    onTap: () {
                      setState(() {
                        diaSeleccionado = diaActual;
                      });
                    },
                    child: Card(
                      elevation: estaSeleccionado ? 4 : 2,
                      color: estaSeleccionado ? Theme.of(context).colorScheme.primaryContainer : null,
                      child: Center(
                        child: Text(
                          '$diaActual',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: estaSeleccionado ? FontWeight.bold : FontWeight.normal,
                            color: estaSeleccionado ? Theme.of(context).colorScheme.onPrimaryContainer : null,
                          ),
                        ),
                      ),
                    ),
                  );
                }
                
                // Días del mes siguiente
                final diaSiguiente = index - primerDiaSemana - totalDiasActual + 1;
                return Card(
                  elevation: 0,
                  color: Colors.grey.withOpacity(0.1),
                  child: Center(
                    child: Text(
                      '$diaSiguiente',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey.withOpacity(0.5),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class CalendarioSemanal extends StatelessWidget {
  const CalendarioSemanal({super.key});

  @override
  Widget build(BuildContext context) {
    final dias = ['Lun', 'Mar', 'Mié', 'Jue', 'Vie', 'Sáb', 'Dom'];
    final horas = [
      '8:00', '9:00', '10:00', '11:00', '12:00',
      '13:00', '14:00', '15:00', '16:00', '17:00'
    ];
    
    // Ejemplo de eventos: Map<dia, Map<hora, Evento>>
    final eventos = {
      0: {1: const Evento('Reunión', Colors.blue)},
      1: {2: const Evento('Clase', Colors.green)},
      2: {3: const Evento('Examen', Colors.red)},
      3: {4: const Evento('Tarea', Colors.orange)},
      4: {5: const Evento('Proyecto', Colors.purple)},
    };

    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Column(
        children: [
          // Cabecera con los días
          Row(
            children: [
              const SizedBox(width: 50), // Espacio para las horas
              ...dias.map((dia) => Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      alignment: Alignment.center,
                      child: Text(
                        dia,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  )),
            ],
          ),
          // Grilla de eventos
          Expanded(
            child: ListView.builder(
              itemCount: horas.length,
              itemBuilder: (context, horaIdx) {
                return Row(
                  children: [
                    // Columna de horas
                    SizedBox(
                      width: 50,
                      child: Text(
                        horas[horaIdx],
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                    // Celdas de eventos
                    ...List.generate(
                      dias.length,
                      (diaIdx) {
                        final evento = eventos[diaIdx]?[horaIdx];
                        return Expanded(
                          child: Container(
                            height: 60,
                            margin: const EdgeInsets.all(2),
                            decoration: BoxDecoration(
                              color: evento?.color.withOpacity(0.2) ?? Colors.grey[200],
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: evento?.color ?? Colors.grey[300]!,
                                width: 1,
                              ),
                            ),
                            child: evento != null
                                ? Tooltip(
                                    message: evento.titulo,
                                    child: Center(
                                      child: Text(
                                        evento.titulo,
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          color: evento.color,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ),
                                  )
                                : null,
                          ),
                        );
                      },
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class CalendarioDia extends StatelessWidget {
  const CalendarioDia({super.key});

  @override
  Widget build(BuildContext context) {
    final horas = [
      '8:00', '9:00', '10:00', '11:00', '12:00',
      '13:00', '14:00', '15:00', '16:00', '17:00'
    ];

    final eventos = {
      1: const Evento('Reunión de equipo', Colors.blue),
      3: const Evento('Presentación', Colors.red),
      5: const Evento('Almuerzo', Colors.green),
      7: const Evento('Entrega de proyecto', Colors.purple),
    };

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: horas.length,
      itemBuilder: (context, idx) {
        final evento = eventos[idx];
        return Card(
          elevation: evento != null ? 2 : 0,
          margin: const EdgeInsets.symmetric(vertical: 4),
          color: evento?.color.withOpacity(0.1),
          child: ListTile(
            leading: Text(
              horas[idx],
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
            title: evento != null
                ? Text(
                    evento.titulo,
                    style: TextStyle(
                      color: evento.color,
                      fontWeight: FontWeight.bold,
                    ),
                  )
                : null,
          ),
        );
      },
    );
  }
}

class CalendarioAgenda extends StatelessWidget {
  const CalendarioAgenda({super.key});

  @override
  Widget build(BuildContext context) {
    final eventos = [
      const EventoAgenda('9:00', 'Reunión de equipo', 'Sala de conferencias', Colors.blue),
      const EventoAgenda('11:00', 'Presentación', 'Auditorio', Colors.red),
      const EventoAgenda('13:00', 'Almuerzo', 'Cafetería', Colors.green),
      const EventoAgenda('15:00', 'Entrega de proyecto', 'Oficina', Colors.purple),
    ];

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: eventos.length,
      itemBuilder: (context, idx) {
        final evento = eventos[idx];
        return Card(
          elevation: 2,
          margin: const EdgeInsets.symmetric(vertical: 8),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: evento.color.withOpacity(0.2),
              child: Text(
                evento.hora.substring(0, 2),
                style: TextStyle(
                  color: evento.color,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            title: Text(
              evento.titulo,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(evento.ubicacion),
            trailing: Icon(Icons.circle, color: evento.color, size: 12),
          ),
        );
      },
    );
  }
}

class Evento {
  final String titulo;
  final Color color;

  const Evento(this.titulo, this.color);
}

class EventoAgenda extends Evento {
  final String hora;
  final String ubicacion;

  const EventoAgenda(this.hora, String titulo, this.ubicacion, Color color)
      : super(titulo, color);
}
