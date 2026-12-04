import 'dart:io';

import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

enum ResultadoFoto { capturada, cancelada, negada, indisponivel }

class FotoResultado {
  const FotoResultado(this.tipo, [this.caminho]);
  final ResultadoFoto tipo;
  final String? caminho;
}

class ImagemService {
  ImagemService({ImagePicker? picker}) : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  Future<FotoResultado> tirarFoto() async {
    try {
      final foto = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1024,
        imageQuality: 80,
      );
      if (foto == null) return const FotoResultado(ResultadoFoto.cancelada);

      // Guarda só a cópia associada ao livro, na área privada do app
      final dir = await getApplicationDocumentsDirectory();
      final destino =
          '${dir.path}/capa_${DateTime.now().millisecondsSinceEpoch}.jpg';
      await File(foto.path).copy(destino);
      return FotoResultado(ResultadoFoto.capturada, destino);
    } on PlatformException catch (e) {
      if (e.code == 'camera_access_denied' ||
          e.code == 'photo_access_denied') {
        return const FotoResultado(ResultadoFoto.negada);
      }
      return const FotoResultado(ResultadoFoto.indisponivel);
    } on Exception {
      return const FotoResultado(ResultadoFoto.indisponivel);
    }
  }

  Future<void> remover(String? caminho) async {
    if (caminho == null) return;
    try {
      final arquivo = File(caminho);
      if (await arquivo.exists()) await arquivo.delete();
    } on FileSystemException {
      // arquivo já removido ou inacessível: nada a fazer
    }
  }
}