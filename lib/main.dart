import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

// ─────────────────────────────────────────────
// APP ROOT
// ─────────────────────────────────────────────
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Widgets Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF4F46E5),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      home: const ProfileFormPage(),
    );
  }
}

// ─────────────────────────────────────────────
// PAGE — FORMULARIO
// ─────────────────────────────────────────────
class ProfileFormPage extends StatefulWidget {
  const ProfileFormPage({super.key});

  @override
  State<ProfileFormPage> createState() => _ProfileFormPageState();
}

class _ProfileFormPageState extends State<ProfileFormPage> {
  // 1️⃣ GlobalKey<FormState>
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  // Controladores
  final TextEditingController _nameController     = TextEditingController();
  final TextEditingController _emailController    = TextEditingController();
  final TextEditingController _phoneController    = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _messageController  = TextEditingController();

  bool   _obscurePassword = true;
  String _avatarInitials  = 'U';

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  // ── Iniciales del CircleAvatar en tiempo real ──
  void _onNameChanged(String value) {
    final parts    = value.trim().split(' ');
    final initials = parts
        .where((p) => p.isNotEmpty)
        .take(2)
        .map((p) => p[0].toUpperCase())
        .join();
    setState(() => _avatarInitials = initials.isEmpty ? 'U' : initials);
  }

  // ── Limpiar formulario ──
  void _resetForm() {
    _formKey.currentState?.reset();
    _nameController.clear();
    _emailController.clear();
    _phoneController.clear();
    _passwordController.clear();
    _messageController.clear();
    setState(() => _avatarInitials = 'U');
  }

  // ── SnackBar reutilizable ──
  void _showSnackBar({
    required String   message,
    required IconData icon,
    required Color    color,
  }) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior:        SnackBarBehavior.floating,
          backgroundColor: color,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          content: Row(
            children: [
              Icon(icon, color: Colors.white),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  message,
                  style: const TextStyle(
                    color:      Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          duration: const Duration(seconds: 3),
        ),
      );
  }

  // ── Guardar: construye Map<String, String> y navega ──
  void _submitForm() {
    final isValid = _formKey.currentState!.validate();

    if (!isValid) {
      // ❌ Validación falló → SnackBar rojo
      _showSnackBar(
        message: 'Corrige los errores antes de continuar.',
        icon:    Icons.error_outline,
        color:   const Color(0xFFDC2626),
      );
      return;
    }

    _formKey.currentState!.save();

    // ✅ Map<String, String> con todos los datos del formulario
    final Map<String, String> datosGuardados = {
      'nombre'    : _nameController.text.trim(),
      'correo'    : _emailController.text.trim(),
      'telefono'  : _phoneController.text.trim(),
      'contrasena': _passwordController.text,
      'mensaje'   : _messageController.text.trim(),
    };

    _showSnackBar(
      message: '¡Perfil guardado correctamente!',
      icon:    Icons.check_circle_outline,
      color:   const Color(0xFF16A34A),
    );

    // Navega a la pantalla que muestra el Map
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MapResultPage(
          datos:    datosGuardados,
          initials: _avatarInitials,
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────
  // BUILD
  // ─────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      appBar: AppBar(
        backgroundColor: scheme.primary,
        foregroundColor: Colors.white,
        title: const Text(
          'Mi Perfil',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            tooltip:   'Limpiar formulario',
            icon:      const Icon(Icons.refresh),
            onPressed: _resetForm,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [

            // ─── Card Avatar preview ───────────────────────
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                    vertical: 24, horizontal: 16),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius:          40,
                      backgroundColor: scheme.primary,
                      child: Text(
                        _avatarInitials,
                        style: const TextStyle(
                          fontSize:   26,
                          fontWeight: FontWeight.bold,
                          color:      Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _nameController.text.isEmpty
                                ? 'Tu nombre aquí'
                                : _nameController.text,
                            style: TextStyle(
                              fontSize:   18,
                              fontWeight: FontWeight.bold,
                              color:      scheme.primary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _emailController.text.isEmpty
                                ? 'correo@ejemplo.com'
                                : _emailController.text,
                            style: TextStyle(
                              color:    Colors.grey[600],
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip:   'Cambiar foto',
                      icon:      Icon(Icons.camera_alt, color: scheme.primary),
                      onPressed: () => _showSnackBar(
                        message: 'Función de cámara próximamente.',
                        icon:    Icons.info_outline,
                        color:   Colors.blueGrey,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // ─── Card Formulario ───────────────────────────
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      _sectionTitle('Información personal'),
                      const SizedBox(height: 16),

                      // Nombre
                      TextFormField(
                        controller:         _nameController,
                        textCapitalization: TextCapitalization.words,
                        onChanged:          _onNameChanged,
                        decoration: InputDecoration(
                          labelText:  'Nombre completo',
                          hintText:   'Ej: Juan Pérez',
                          prefixIcon: const Icon(Icons.person_outline),
                          suffixIcon: IconButton(
                            tooltip:   'Limpiar',
                            icon:      const Icon(Icons.close, size: 18),
                            onPressed: () {
                              _nameController.clear();
                              setState(() => _avatarInitials = 'U');
                            },
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          filled:    true,
                          fillColor: const Color(0xFFF8FAFC),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'El nombre es obligatorio';
                          }
                          if (value.trim().length < 3) {
                            return 'Mínimo 3 caracteres';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 16),

                      // Correo
                      TextFormField(
                        controller:   _emailController,
                        keyboardType: TextInputType.emailAddress,
                        onChanged:    (_) => setState(() {}),
                        decoration: InputDecoration(
                          labelText:  'Correo electrónico',
                          hintText:   'correo@ejemplo.com',
                          prefixIcon: const Icon(Icons.email_outlined),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          filled:    true,
                          fillColor: const Color(0xFFF8FAFC),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'El correo es obligatorio';
                          }
                          final emailRegex =
                              RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
                          if (!emailRegex.hasMatch(value.trim())) {
                            return 'Ingresa un correo válido';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 16),

                      // Teléfono
                      TextFormField(
                        controller:   _phoneController,
                        keyboardType: TextInputType.phone,
                        decoration: InputDecoration(
                          labelText:  'Teléfono',
                          hintText:   '+57 300 000 0000',
                          prefixIcon: const Icon(Icons.phone_outlined),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          filled:    true,
                          fillColor: const Color(0xFFF8FAFC),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'El teléfono es obligatorio';
                          }
                          if (value.trim().length < 7) {
                            return 'Número demasiado corto';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 24),
                      _sectionTitle('Contraseña'),
                      const SizedBox(height: 16),

                      // Contraseña
                      TextFormField(
                        controller:  _passwordController,
                        obscureText: _obscurePassword,
                        decoration: InputDecoration(
                          labelText:  'Contraseña',
                          hintText:   'Mínimo 6 caracteres',
                          prefixIcon: const Icon(Icons.lock_outline),
                          suffixIcon: IconButton(
                            tooltip: _obscurePassword
                                ? 'Mostrar contraseña'
                                : 'Ocultar contraseña',
                            icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                            ),
                            onPressed: () => setState(
                                () => _obscurePassword = !_obscurePassword),
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          filled:    true,
                          fillColor: const Color(0xFFF8FAFC),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'La contraseña es obligatoria';
                          }
                          if (value.length < 6) {
                            return 'Mínimo 6 caracteres';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 24),
                      _sectionTitle('Mensaje'),
                      const SizedBox(height: 16),

                      // Mensaje / bio
                      TextFormField(
                        controller: _messageController,
                        maxLines:   3,
                        maxLength:  150,
                        decoration: InputDecoration(
                          labelText:          'Cuéntanos sobre ti',
                          hintText:           'Escribe una breve descripción...',
                          alignLabelWithHint: true,
                          prefixIcon: const Padding(
                            padding: EdgeInsets.only(bottom: 48),
                            child:   Icon(Icons.chat_bubble_outline),
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          filled:    true,
                          fillColor: const Color(0xFFF8FAFC),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Escribe al menos algo sobre ti';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 28),

                      // Botones
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: _resetForm,
                              icon:  const Icon(Icons.cancel_outlined),
                              label: const Text('Cancelar'),
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                    vertical: 14),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            flex: 2,
                            child: FilledButton.icon(
                              onPressed: _submitForm,
                              icon:  const Icon(Icons.save_outlined),
                              label: const Text(
                                'Guardar perfil',
                                style:
                                    TextStyle(fontWeight: FontWeight.bold),
                              ),
                              style: FilledButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                    vertical: 14),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize:      14,
        fontWeight:    FontWeight.w700,
        color:         Theme.of(context).colorScheme.primary,
        letterSpacing: 0.5,
      ),
    );
  }
}

// ─────────────────────────────────────────────
// PAGE — RESULTADO DEL MAP
// ─────────────────────────────────────────────
class MapResultPage extends StatelessWidget {
  const MapResultPage({
    super.key,
    required this.datos,
    required this.initials,
  });

  /// Map<String, String> construido al presionar Guardar
  final Map<String, String> datos;
  final String              initials;

  static const Map<String, IconData> _icons = {
    'nombre'    : Icons.person_outline,
    'correo'    : Icons.email_outlined,
    'telefono'  : Icons.phone_outlined,
    'contrasena': Icons.lock_outline,
    'mensaje'   : Icons.chat_bubble_outline,
  };

  static const Map<String, String> _labels = {
    'nombre'    : 'Nombre',
    'correo'    : 'Correo',
    'telefono'  : 'Teléfono',
    'contrasena': 'Contraseña',
    'mensaje'   : 'Mensaje',
  };

  /// Genera la representación literal del Map
  String _buildMapLiteral() {
    final buffer = StringBuffer();
    buffer.writeln('Map<String, String> datosGuardados = {');
    datos.forEach((key, value) {
      final display =
          key == 'contrasena' ? '●' * value.length : value;
      buffer.writeln("  '$key': '$display',");
    });
    buffer.write('};');
    return buffer.toString();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      appBar: AppBar(
        backgroundColor: scheme.primary,
        foregroundColor: Colors.white,
        title: const Text(
          'Datos guardados',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // ── CircleAvatar centrado ──────────────────────
            Center(
              child: CircleAvatar(
                radius:          50,
                backgroundColor: scheme.primary,
                child: Text(
                  initials,
                  style: const TextStyle(
                    fontSize:   30,
                    fontWeight: FontWeight.bold,
                    color:      Colors.white,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Center(
              child: Text(
                datos['nombre'] ?? '',
                style: TextStyle(
                  fontSize:   20,
                  fontWeight: FontWeight.bold,
                  color:      scheme.primary,
                ),
              ),
            ),

            const SizedBox(height: 24),

            // ── Título tipo código ─────────────────────────
            Text(
              'Map<String, String>  datosGuardados',
              style: TextStyle(
                fontFamily: 'monospace',
                fontSize:   13,
                color:      Colors.grey[600],
              ),
            ),
            const SizedBox(height: 8),

            // ── Card con entradas del Map ──────────────────
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 8),
                child: Column(
                  children: datos.entries.map((entry) {
                    final isLast   = entry.key == datos.keys.last;
                    final icon     = _icons[entry.key]  ?? Icons.info_outline;
                    final label    = _labels[entry.key] ?? entry.key;
                    final display  = entry.key == 'contrasena'
                        ? '●' * entry.value.length
                        : entry.value;

                    return Column(
                      children: [
                        _MapEntryTile(
                          icon:    icon,
                          mapKey:  entry.key,
                          label:   label,
                          value:   display,
                          scheme:  scheme,
                        ),
                        if (!isLast) const Divider(height: 1),
                      ],
                    );
                  }).toList(),
                ),
              ),
            ),

            const SizedBox(height: 24),

            // ── Bloque de código oscuro ────────────────────
            Card(
              elevation: 3,
              color: const Color(0xFF1E293B),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.code,
                            color: Colors.greenAccent, size: 18),
                        const SizedBox(width: 8),
                        Text(
                          'Representación del Map',
                          style: TextStyle(
                            color:      Colors.grey[400],
                            fontSize:   12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _buildMapLiteral(),
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize:   12,
                        color:      Colors.greenAccent,
                        height:     1.6,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // ── Botón volver ───────────────────────────────
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () => Navigator.pop(context),
                icon:  const Icon(Icons.arrow_back),
                label: const Text(
                  'Volver al formulario',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// WIDGET — Una fila del Map (clave → valor)
// ─────────────────────────────────────────────
class _MapEntryTile extends StatelessWidget {
  const _MapEntryTile({
    required this.icon,
    required this.mapKey,
    required this.label,
    required this.value,
    required this.scheme,
  });

  final IconData    icon;
  final String      mapKey;
  final String      label;
  final String      value;
  final ColorScheme scheme;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Ícono circular
          CircleAvatar(
            radius:          20,
            backgroundColor: scheme.primary.withOpacity(0.1),
            child: Icon(icon, size: 18, color: scheme.primary),
          ),
          const SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Clave del Map + etiqueta legible
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: scheme.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        "'$mapKey'",
                        style: TextStyle(
                          fontFamily: 'monospace',
                          fontSize:   11,
                          color:      scheme.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      label,
                      style: TextStyle(
                        fontSize: 12,
                        color:    Colors.grey[500],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                // Valor del Map
                Text(
                  value,
                  style: const TextStyle(
                    fontSize:   15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}