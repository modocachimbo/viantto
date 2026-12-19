import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'config.dart';
import 'estado/pedido.dart';
import 'firebase_options.dart';
import 'pantallas/carga.dart';
import 'servicios/servicio_auth.dart';
import 'servicios/servicio_viajes.dart';
import 'tema.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (Config.usarFirebase) {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  }
  runApp(const AppViantto());
}

class AppViantto extends StatelessWidget {
  const AppViantto({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<ServicioAuth>(create: (_) => ServicioAuth.crear()),
        ChangeNotifierProvider(create: (_) => Sesion()),
        ChangeNotifierProvider(create: (_) => Pedido(ServicioViajes.crear())),
      ],
      child: MaterialApp(
        title: 'Viantto',
        debugShowCheckedModeBanner: false,
        theme: temaViantto(),
        locale: const Locale('es', 'PE'),
        home: const PantallaCarga(),
      ),
    );
  }
}
