import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:io';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

// 1. LLAVE MAESTRA
final GlobalKey<NavigatorState> llaveNav = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  if (Platform.isWindows || Platform.isLinux) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }
  runApp(const MiAppInstalaciones());
}

// --- BASE DE DATOS ACTUALIZADA (v8) ---
class AccesoBD {
  static final AccesoBD instancia = AccesoBD._init();
  static Database? _bd;
  AccesoBD._init();

  Future<Database> get baseDatos async {
    if (_bd != null) return _bd!;
    _bd = await _conectar('obra_v8.db');
    return _bd!;
  }

  Future<Database> _conectar(String nombre) async {
    final ruta = join(await getDatabasesPath(), nombre);
    return await openDatabase(ruta, version: 1, onCreate: (db, v) async {
      await db.execute(
        '''CREATE TABLE contratos(
          id INTEGER PRIMARY KEY AUTOINCREMENT, 
          servicio TEXT, 
          nombre TEXT, 
          apellidos TEXT, 
          edad TEXT, 
          cedula TEXT, 
          email TEXT, 
          tel TEXT, 
          detalle TEXT, 
          precio TEXT,
          fecha TEXT
        )'''
      );
      await db.execute(
        '''CREATE TABLE agenda(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          contrato_id INTEGER,
          fecha_instalacion TEXT,
          cliente TEXT,
          servicio TEXT
        )'''
      );
    });
  }
}

class MiAppInstalaciones extends StatelessWidget {
  const MiAppInstalaciones({super.key});
  @override
  Widget build(BuildContext buildCtx) {
    return MaterialApp(
      navigatorKey: llaveNav,
      debugShowCheckedModeBanner: false,
      title: 'Servicios de Instalación',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF005082)),
      ),
      home: const PantallaBienvenida(),
    );
  }
}

// --- NAVEGACIÓN ---
void navegarA(Widget destino) => llaveNav.currentState?.push(MaterialPageRoute(builder: (_) => destino));
void irAlInicio() => llaveNav.currentState?.pushReplacement(MaterialPageRoute(builder: (_) => const PantallaPrincipal()));

// --- MENÚ SUPERIOR ---
List<Widget> botonesMenu() {
  return [
    _itemMenu('Inicio', const PantallaPrincipal()),
    _itemMenu('Instalaciones', const PantallaTipos()),
    _itemMenu('Contrato', const PantallaContratos()), 
    _itemMenu('Agenda', const PantallaAgenda()), 
    _itemMenu('Nosotros', const PantallaNosotros()),
    _itemMenu('Registro', const PantallaRegistro()),
    const SizedBox(width: 20),
  ];
}

Widget _itemMenu(String texto, Widget pantalla) {
  return TextButton(
    onPressed: () => navegarA(pantalla),
    child: Text(texto, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500)),
  );
}

// --- 0. PANTALLA DE BIENVENIDA ---
class PantallaBienvenida extends StatefulWidget {
  const PantallaBienvenida({super.key});
  @override
  State<PantallaBienvenida> createState() => _PantallaBienvenidaState();
}

class _PantallaBienvenidaState extends State<PantallaBienvenida> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(duration: const Duration(seconds: 1), vsync: this)..repeat(reverse: true);
    _animation = Tween<double>(begin: 0, end: 30).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
    Timer(const Duration(seconds: 3), () => irAlInicio());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext buildCtx) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF005082), Color(0xFF00B4FF)]),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedBuilder(
              animation: _animation,
              builder: (ctx, child) => Transform.translate(offset: Offset(0, -_animation.value), child: child),
              child: const Icon(Icons.construction, size: 120, color: Colors.white),
            ),
            const SizedBox(height: 30),
            const Text('Servicios de Instalación', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 1.2)),
            const SizedBox(height: 20),
            const CircularProgressIndicator(color: Colors.orangeAccent),
          ],
        ),
      ),
    );
  }
}

// --- 1. PANTALLA PRINCIPAL ---
class PantallaPrincipal extends StatefulWidget {
  const PantallaPrincipal({super.key});
  @override
  State<PantallaPrincipal> createState() => _PantallaPrincipalState();
}

class _PantallaPrincipalState extends State<PantallaPrincipal> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(duration: const Duration(seconds: 2), vsync: this)..repeat(reverse: true);
    _animation = Tween<double>(begin: 0, end: 15).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext buildCtx) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF003D63),
        elevation: 10,
        title: const Text('Servicios de Instalación', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        actions: botonesMenu(),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF00B4FF), Color(0xFF0078FF)]),
              ),
              padding: const EdgeInsets.symmetric(vertical: 60, horizontal: 20),
              child: Column(
                children: [
                  AnimatedBuilder(
                    animation: _animation,
                    builder: (ctx, child) => Transform.translate(offset: Offset(0, -_animation.value), child: child),
                    child: const Icon(Icons.construction, size: 100, color: Colors.white),
                  ),
                  const SizedBox(height: 20),
                  const Text('¡Bienvenido a su Socio de Confianza!', textAlign: TextAlign.center, style: TextStyle(fontSize: 22, color: Colors.white70, letterSpacing: 1.2)),
                  const Text('Servicios de Instalación Profesional', textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 42, fontWeight: FontWeight.bold, color: Colors.white, shadows: [Shadow(blurRadius: 15, color: Colors.black26, offset: Offset(3, 3))]),
                  ),
                  const SizedBox(height: 40),
                  ElevatedButton(
                    onPressed: () => navegarA(const PantallaTipos()),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orangeAccent, foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 25),
                      textStyle: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                      elevation: 12, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                    ),
                    child: const Text('¡Solicita tu Presupuesto!'),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(40.0),
              child: Column(
                children: [
                  const Text('Nuestros Pilares de Calidad', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF005082))),
                  const SizedBox(height: 30),
                  Wrap(
                    spacing: 25, runSpacing: 25, alignment: WrapAlignment.center,
                    children: [
                      _cardBeneficio(Icons.high_quality, 'Calidad Superior', 'Materiales premium en cada obra.'),
                      _cardBeneficio(Icons.timer, 'Entrega a Tiempo', 'Cumplimos cronogramas estrictos.'),
                      _cardBeneficio(Icons.person_pin, 'Personal Experto', 'Técnicos certificados y capacitados.'),
                      _cardBeneficio(Icons.payments, 'Presupuestos Claros', 'Sin cargos ocultos ni sorpresas.'),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _cardBeneficio(IconData icono, String titulo, String desc) {
    return Container(
      width: 280, padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15), boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 15, offset: Offset(0, 8))]),
      child: Column(
        children: [
          Icon(icono, size: 50, color: const Color(0xFF00B4FF)),
          const SizedBox(height: 15),
          Text(titulo, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          Text(desc, textAlign: TextAlign.center, style: const TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }
}

// --- 2. PANTALLA TIPOS ---
class PantallaTipos extends StatelessWidget {
  const PantallaTipos({super.key});

  @override
  Widget build(BuildContext buildCtx) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tipos de Instalación'), backgroundColor: Colors.blueGrey, foregroundColor: Colors.white, actions: botonesMenu()),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text('Servicios Disponibles:', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          _itemServicio('Instalación de Gypsum', Icons.grid_on),
          _itemServicio('Fontanería Completa', Icons.water_drop),
          _itemServicio('Remodelación de Interiores', Icons.home_repair_service),
          _itemServicio('Sistema Eléctrico', Icons.bolt),
        ],
      ),
    );
  }

  Widget _itemServicio(String nombre, IconData icono) {
    return Card(
      elevation: 4, margin: const EdgeInsets.symmetric(vertical: 10),
      child: ListTile(
        leading: Icon(icono, color: Colors.blue, size: 30),
        title: Text(nombre, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
        trailing: const Icon(Icons.arrow_forward_ios),
        onTap: () => navegarA(PantallaContacto(servicioInicial: nombre)), 
      ),
    );
  }
}

// --- 3. PANTALLA REGISTRO (CORREGIDA) ---
class PantallaRegistro extends StatelessWidget {
  const PantallaRegistro({super.key});

  @override
  Widget build(BuildContext buildCtx) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Registro de Usuarios'),
        backgroundColor: const Color(0xFF003D63),
        foregroundColor: Colors.white,
        actions: botonesMenu(),
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: AccesoBD.instancia.baseDatos.then((db) => db.query('contratos', orderBy: 'id DESC')),
        builder: (ctx, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          
          final lista = snapshot.data ?? [];
          
          if (lista.isEmpty) {
            return const Center(
              child: Text('No hay usuarios registrados aún.', 
              style: TextStyle(fontSize: 16, color: Colors.grey))
            );
          }
          
          return ListView.builder(
            padding: const EdgeInsets.all(15),
            itemCount: lista.length, // DINÁMICO: Evita RangeError
            itemBuilder: (ctx, i) {
              final usuario = lista[i];
              String nombreCompleto = usuario['nombre'] ?? "Usuario";
              String inicial = nombreCompleto.isNotEmpty ? nombreCompleto.substring(0, 1).toUpperCase() : "U";

              return Card(
                elevation: 4,
                margin: const EdgeInsets.only(bottom: 15),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  leading: CircleAvatar(
                    backgroundColor: const Color(0xFF00B4FF),
                    child: Text(inicial, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                  title: Text(
                    '${usuario['nombre']} ${usuario['apellidos']}',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
                  ),
                  subtitle: Text('Servicio: ${usuario['servicio']}'),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 18, color: Color(0xFF005082)),
                  onTap: () => navegarA(PantallaDetalleUsuario(datos: usuario)),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

// --- 4. PANTALLA DE DETALLE ---
class PantallaDetalleUsuario extends StatelessWidget {
  final Map<String, dynamic> datos;
  const PantallaDetalleUsuario({super.key, required this.datos});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalle del Cliente'),
        backgroundColor: const Color(0xFF005082),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Column(
                children: [
                  const CircleAvatar(
                    radius: 40,
                    backgroundColor: Color(0xFF00B4FF),
                    child: Icon(Icons.person, size: 50, color: Colors.white),
                  ),
                  const SizedBox(height: 15),
                  Text(
                    '${datos['nombre']} ${datos['apellidos']}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  Text('ID Registro: #${datos['id']}', style: const TextStyle(color: Colors.grey)),
                ],
              ),
            ),
            const SizedBox(height: 30),
            _seccionTitulo('Información del Contrato'),
            _itemDetalle(Icons.construction, 'Servicio', datos['servicio']),
            _itemDetalle(Icons.payments, 'Precio Estimado', '\$${datos['precio']}', color: Colors.green),
            _itemDetalle(Icons.calendar_month, 'Fecha Registro', datos['fecha']),
            const Divider(height: 40),
            _seccionTitulo('Datos de Contacto'),
            _itemDetalle(Icons.badge, 'Cédula', datos['cedula']),
            _itemDetalle(Icons.email, 'Correo', datos['email']),
            _itemDetalle(Icons.phone, 'Teléfono', datos['tel']),
            _itemDetalle(Icons.cake, 'Edad', '${datos['edad']} años'),
            const Divider(height: 40),
            _seccionTitulo('Notas del Proyecto'),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                datos['detalle'] ?? 'Sin detalles adicionales.',
                style: const TextStyle(fontSize: 15, fontStyle: FontStyle.italic),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _seccionTitulo(String titulo) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        titulo.toUpperCase(),
        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF005082), letterSpacing: 1.1),
      ),
    );
  }

  Widget _itemDetalle(IconData icono, String etiqueta, String? valor, {Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Icon(icono, size: 22, color: color ?? Colors.blueGrey),
          const SizedBox(width: 15),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(etiqueta, style: const TextStyle(fontSize: 12, color: Colors.grey)),
              Text(
                valor ?? 'No registrado',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: color),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// --- PANTALLA CONTRATOS ---
class PantallaContratos extends StatelessWidget {
  const PantallaContratos({super.key});
  @override
  Widget build(BuildContext buildCtx) {
    return Scaffold(
      appBar: AppBar(title: const Text('Historial de Contratos'), actions: botonesMenu()),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: AccesoBD.instancia.baseDatos.then((db) => db.query('contratos', orderBy: 'id DESC')),
        builder: (ctx, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          final lista = snapshot.data!;
          if (lista.isEmpty) return const Center(child: Text('Aún no hay contratos registrados.'));
          return ListView.builder(
            itemCount: lista.length,
            itemBuilder: (ctx, i) => Card(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              elevation: 4,
              child: ListTile(
                leading: const Icon(Icons.description, color: Colors.blue, size: 35),
                title: Text(lista[i]['servicio'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text('Cliente: ${lista[i]['nombre']}\nPrecio: \$${lista[i]['precio']}\nFecha: ${lista[i]['fecha']}'),
                isThreeLine: true,
                trailing: const Icon(Icons.check_circle, color: Colors.green),
              ),
            ),
          );
        },
      ),
    );
  }
}

// --- PANTALLA AGENDA ---
class PantallaAgenda extends StatefulWidget {
  const PantallaAgenda({super.key});
  @override
  State<PantallaAgenda> createState() => _PantallaAgendaState();
}

class _PantallaAgendaState extends State<PantallaAgenda> {
  DateTime _diaSeleccionado = DateTime.now();
  List<Map<String, dynamic>> _instalaciones = [];

  @override
  void initState() {
    super.initState();
    _cargarInstalaciones();
  }

  String _formatearBD(DateTime fecha) {
    return "${fecha.year}-${fecha.month.toString().padLeft(2, '0')}-${fecha.day.toString().padLeft(2, '0')}";
  }

  Future<void> _cargarInstalaciones() async {
    final db = await AccesoBD.instancia.baseDatos;
    final fechaFiltro = _formatearBD(_diaSeleccionado);
    final data = await db.query('agenda', where: 'fecha_instalacion = ?', whereArgs: [fechaFiltro]);
    
    if (mounted) {
      setState(() {
        _instalaciones = data;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Agenda de Instalaciones'), actions: botonesMenu()),
      body: Column(
        children: [
          CalendarDatePicker(
            initialDate: _diaSeleccionado,
            firstDate: DateTime(2024),
            lastDate: DateTime(2030),
            onDateChanged: (fecha) {
              setState(() {
                _diaSeleccionado = fecha;
              });
              _cargarInstalaciones(); 
            },
          ),
          const Divider(thickness: 2),
          Container(
            padding: const EdgeInsets.all(10),
            color: Colors.blue.shade50,
            width: double.infinity,
            child: Text(
              "Mostrando día: ${_diaSeleccionado.day}/${_diaSeleccionado.month}/${_diaSeleccionado.year}",
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF005082)),
            ),
          ),
          Expanded(
            child: _instalaciones.isEmpty 
              ? const Center(child: Text('No hay nada agendado para este día.'))
              : ListView.builder(
                  itemCount: _instalaciones.length,
                  itemBuilder: (ctx, i) => Card(
                    elevation: 3,
                    margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
                    child: ListTile(
                      leading: const Icon(Icons.build, color: Colors.orange),
                      title: Text(_instalaciones[i]['cliente'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text('Servicio: ${_instalaciones[i]['servicio']}'),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () async {
                           final db = await AccesoBD.instancia.baseDatos;
                           await db.delete('agenda', where: 'id = ?', whereArgs: [_instalaciones[i]['id']]);
                           _cargarInstalaciones();
                        },
                      ),
                    ),
                  ),
                ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _mostrarMenuAgendar(context),
        backgroundColor: const Color(0xFF005082),
        icon: const Icon(Icons.add_task, color: Colors.white),
        label: const Text('AGENDAR ESTE DÍA', style: TextStyle(color: Colors.white)),
      ),
    );
  }

  void _mostrarMenuAgendar(BuildContext context) async {
    final db = await AccesoBD.instancia.baseDatos;
    final contratos = await db.query('contratos');
    final DateTime fechaSeleccionadaAlAbrir = _diaSeleccionado;

    if (contratos.isEmpty) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Crea un contrato primero.')));
      return;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (bCtx) => Container(
        height: 400,
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Text('Agendar contrato para ${_formatearBD(fechaSeleccionadaAlAbrir)}', 
                   style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const Divider(),
            Expanded(
              child: ListView.builder(
                itemCount: contratos.length,
                itemBuilder: (c, i) => Card(
                  child: ListTile(
                    leading: const Icon(Icons.person_add, color: Colors.blue),
                    title: Text('${contratos[i]['nombre']} ${contratos[i]['apellidos']}'),
                    subtitle: Text('Servicio: ${contratos[i]['servicio']}'),
                    onTap: () async {
                      await db.insert('agenda', {
                        'contrato_id': contratos[i]['id'],
                        'fecha_instalacion': _formatearBD(fechaSeleccionadaAlAbrir),
                        'cliente': '${contratos[i]['nombre']} ${contratos[i]['apellidos']}',
                        'servicio': contratos[i]['servicio']
                      });
                      Navigator.pop(bCtx); 
                      _cargarInstalaciones(); 
                      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Agendado con éxito'), backgroundColor: Colors.green));
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// --- PANTALLA CONTACTO ---
class PantallaContacto extends StatefulWidget {
  final String? servicioInicial;
  const PantallaContacto({super.key, this.servicioInicial});
  @override
  State<PantallaContacto> createState() => _PantallaContactoState();
}

class _PantallaContactoState extends State<PantallaContacto> {
  final cNom = TextEditingController();
  final cApe = TextEditingController();
  final cEda = TextEditingController();
  final cCed = TextEditingController();
  final cEma = TextEditingController();
  final cTel = TextEditingController();
  final cDet = TextEditingController();
  final cPre = TextEditingController();
  late TextEditingController cSer;

  @override
  void initState() {
    super.initState();
    cSer = TextEditingController(text: widget.servicioInicial ?? "");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nuevo Contrato'), actions: botonesMenu()),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Text('Formulario de Instalación', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF005082))),
            const SizedBox(height: 20),
            TextField(controller: cSer, decoration: const InputDecoration(labelText: 'Tipo de Servicio', border: OutlineInputBorder())),
            const SizedBox(height: 10),
            TextField(controller: cNom, decoration: const InputDecoration(labelText: 'Nombre Cliente', border: OutlineInputBorder())),
            const SizedBox(height: 10),
            TextField(controller: cApe, decoration: const InputDecoration(labelText: 'Apellidos', border: OutlineInputBorder())),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(child: TextField(controller: cEda, decoration: const InputDecoration(labelText: 'Edad', border: OutlineInputBorder()), keyboardType: TextInputType.number)),
                const SizedBox(width: 10),
                Expanded(child: TextField(controller: cCed, decoration: const InputDecoration(labelText: 'Cédula', border: OutlineInputBorder()))),
              ],
            ),
            const SizedBox(height: 10),
            TextField(controller: cEma, decoration: const InputDecoration(labelText: 'Gmail / Email', border: OutlineInputBorder())),
            const SizedBox(height: 10),
            TextField(controller: cTel, decoration: const InputDecoration(labelText: 'Teléfono', border: OutlineInputBorder())),
            const SizedBox(height: 10),
            TextField(controller: cDet, maxLines: 2, decoration: const InputDecoration(labelText: 'Detalles del proyecto', border: OutlineInputBorder())),
            const SizedBox(height: 10),
            TextField(
              controller: cPre, 
              decoration: const InputDecoration(
                labelText: 'PRECIO TOTAL (\$)', 
                border: OutlineInputBorder(),
                filled: true,
                fillColor: Color(0xFFE8F5E9),
                prefixIcon: Icon(Icons.attach_money, color: Colors.green)
              ), 
              keyboardType: TextInputType.number,
              style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  try {
                    final db = await AccesoBD.instancia.baseDatos;
                    await db.insert('contratos', {
                      'servicio': cSer.text,
                      'nombre': cNom.text,
                      'apellidos': cApe.text,
                      'edad': cEda.text,
                      'cedula': cCed.text,
                      'email': cEma.text,
                      'tel': cTel.text,
                      'detalle': cDet.text,
                      'precio': cPre.text,
                      'fecha': DateTime.now().toString().substring(0, 16)
                    });
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('¡Contrato Guardado con éxito!'), backgroundColor: Colors.green));
                      navegarA(const PantallaContratos());
                    }
                  } catch (e) {
                    debugPrint("Error al guardar: $e");
                  }
                },
                style: ElevatedButton.styleFrom(backgroundColor: Colors.orangeAccent, padding: const EdgeInsets.all(15)),
                child: const Text('FINALIZAR Y REGISTRAR', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// --- PANTALLA NOSOTROS ---
class PantallaNosotros extends StatelessWidget {
  const PantallaNosotros({super.key});
  @override
  Widget build(BuildContext buildCtx) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nuestro Equipo'), backgroundColor: const Color(0xFF003D63), foregroundColor: Colors.white, actions: botonesMenu()),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              color: const Color(0xFF005082),
              padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
              child: const Column(
                children: [
                  Icon(Icons.groups, size: 80, color: Colors.white),
                  SizedBox(height: 15),
                  Text('¿Quiénes Somos?', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white)),
                  SizedBox(height: 10),
                  Text('Empresa líder en instalaciones desde 2024. Calidad y compromiso en cada proyecto.', textAlign: TextAlign.center, style: TextStyle(fontSize: 16, color: Colors.white70)),
                ],
              ),
            ),
            const SizedBox(height: 30),
            const Text('Integrantes del Proyecto', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF005082))),
            const Divider(indent: 50, endIndent: 50, thickness: 2),
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Wrap(
                spacing: 20, runSpacing: 20, alignment: WrapAlignment.center,
                children: [
                  _cardIntegrante('Aaron Delgado', 'Líder de Proyecto', Icons.engineering),
                  _cardIntegrante('Kevin Morales', 'Especialista Técnico', Icons.build),
                  _cardIntegrante('Steven Gonzales', 'Diseño de Sistemas', Icons.architecture),
                  _cardIntegrante('Halmart Fierro', 'Control de Calidad', Icons.verified_user),
                ],
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _cardIntegrante(String nombre, String rol, IconData icono) {
    return Container(
      width: 250, padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15), boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 10)]),
      child: Column(
        children: [
          Icon(icono, size: 40, color: Colors.blue),
          const SizedBox(height: 10),
          Text(nombre, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          Text(rol, style: const TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }
}