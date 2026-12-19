import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../config.dart';
import '../modelos.dart';

/// Inicio de sesión con el número de celular (código por SMS).
abstract class ServicioAuth {
  /// Usuario con sesión abierta, o null.
  Future<Usuario?> usuarioActual();

  /// Envía el código por SMS al número (9 dígitos, sin +51).
  Future<void> enviarCodigo(String celular);

  /// Verifica el código. Devuelve el usuario; su nombre puede venir vacío
  /// si es la primera vez.
  Future<Usuario> verificarCodigo(String codigo);

  Future<Usuario> guardarNombre(String nombre);

  Future<void> cerrarSesion();

  factory ServicioAuth.crear() =>
      Config.usarFirebase ? ServicioAuthFirebase() : ServicioAuthDemo();
}

/// Modo demo: guarda la sesión en el teléfono. El código es 123456.
class ServicioAuthDemo implements ServicioAuth {
  String _celular = '';

  @override
  Future<Usuario?> usuarioActual() async {
    final p = await SharedPreferences.getInstance();
    final cel = p.getString('celular');
    if (cel == null) return null;
    return Usuario('demo-$cel', p.getString('nombre') ?? '', cel);
  }

  @override
  Future<void> enviarCodigo(String celular) async {
    _celular = celular;
    await Future<void>.delayed(const Duration(milliseconds: 700));
  }

  @override
  Future<Usuario> verificarCodigo(String codigo) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    if (codigo != Config.codigoDemo) {
      throw const FormatException('El código no es correcto.');
    }
    final p = await SharedPreferences.getInstance();
    await p.setString('celular', _celular);
    return Usuario('demo-$_celular', p.getString('nombre') ?? '', _celular);
  }

  @override
  Future<Usuario> guardarNombre(String nombre) async {
    final p = await SharedPreferences.getInstance();
    await p.setString('nombre', nombre);
    final cel = p.getString('celular') ?? _celular;
    return Usuario('demo-$cel', nombre, cel);
  }

  @override
  Future<void> cerrarSesion() async {
    final p = await SharedPreferences.getInstance();
    await p.remove('celular');
  }
}

/// Firebase Authentication con SMS. El perfil se guarda en usuarios/{uid}.
class ServicioAuthFirebase implements ServicioAuth {
  final _auth = FirebaseAuth.instance;
  final _db = FirebaseFirestore.instance;
  String? _verificacionId;
  ConfirmationResult? _confirmacionWeb;

  Future<Usuario> _perfil(User u) async {
    final doc = await _db.collection('usuarios').doc(u.uid).get();
    final datos = doc.data() ?? const <String, dynamic>{};
    return Usuario(
      u.uid,
      datos['nombre'] as String? ?? '',
      u.phoneNumber ?? '',
    );
  }

  @override
  Future<Usuario?> usuarioActual() async {
    final u = _auth.currentUser;
    return u == null ? null : _perfil(u);
  }

  @override
  Future<void> enviarCodigo(String celular) async {
    final numero = '+51$celular';
    final listo = Completer<void>();
    try {
      // En la web Firebase usa otro método.
      _confirmacionWeb = await _auth.signInWithPhoneNumber(numero);
      return;
    } on UnimplementedError {
      // En Android e iOS seguimos abajo.
    } on UnsupportedError {
      // Igual.
    }
    await _auth.verifyPhoneNumber(
      phoneNumber: numero,
      verificationCompleted: (cred) async {
        await _auth.signInWithCredential(cred);
        if (!listo.isCompleted) listo.complete();
      },
      verificationFailed: (e) {
        if (!listo.isCompleted) {
          listo.completeError(
            FormatException(e.message ?? 'No se pudo enviar el código.'),
          );
        }
      },
      codeSent: (id, _) {
        _verificacionId = id;
        if (!listo.isCompleted) listo.complete();
      },
      codeAutoRetrievalTimeout: (id) => _verificacionId = id,
    );
    return listo.future;
  }

  @override
  Future<Usuario> verificarCodigo(String codigo) async {
    UserCredential cred;
    if (_confirmacionWeb != null) {
      cred = await _confirmacionWeb!.confirm(codigo);
    } else {
      final c = PhoneAuthProvider.credential(
        verificationId: _verificacionId ?? '',
        smsCode: codigo,
      );
      cred = await _auth.signInWithCredential(c);
    }
    return _perfil(cred.user!);
  }

  @override
  Future<Usuario> guardarNombre(String nombre) async {
    final u = _auth.currentUser!;
    await _db.collection('usuarios').doc(u.uid).set({
      'nombre': nombre,
      'telefono': u.phoneNumber,
      'rol': 'pasajero',
      'creadoEn': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
    return Usuario(u.uid, nombre, u.phoneNumber ?? '');
  }

  @override
  Future<void> cerrarSesion() => _auth.signOut();
}
