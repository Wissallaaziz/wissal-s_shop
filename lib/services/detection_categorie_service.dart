import 'dart:async';
import 'dart:ui' as ui;
import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:flutter/services.dart';
import 'package:flutter_litert/flutter_litert.dart';

class DetectionCategorieService {
  Interpreter? _interpreteur;
  List<String> _etiquettes = [];

  bool get estPret => _interpreteur != null;

  List<String> get etiquettes => _etiquettes;

  Future<void> initialiser() async {
    if (_interpreteur != null) return;

    try {
      await initializeWeb();

      _interpreteur = await Interpreter.fromAsset(
        'assets/model/model.tflite',
      );

      final contenuEtiquettes = await rootBundle.loadString(
        'assets/model/labels.txt',
      );

      _etiquettes = contenuEtiquettes
          .split('\n')
          .map((ligne) {
            final elements = ligne.trim().split(RegExp(r'\s+'));

            if (elements.length > 1) {
              return elements.sublist(1).join(' ').trim();
            }

            return ligne.trim();
          })
          .where((etiquette) => etiquette.isNotEmpty)
          .toList();

      final entree = _interpreteur!.getInputTensor(0);
      final sortie = _interpreteur!.getOutputTensor(0);

      debugPrint('Dimensions entrée : ${entree.shape}');
      debugPrint('Type entrée : ${entree.type}');
      debugPrint('Dimensions sortie : ${sortie.shape}');
      debugPrint('Type sortie : ${sortie.type}');
      debugPrint('Catégories : $_etiquettes');
    } catch (erreur) {
      _interpreteur?.close();
      _interpreteur = null;
      debugPrint('Erreur de chargement du modèle : $erreur');
      rethrow;
    }
  }

  Future<String> predireCategorieDepuisUrl(String url) async {
    if (!estPret) {
      throw Exception('Le modèle IA n’est pas initialisé.');
    }

    if (_etiquettes.isEmpty) {
      throw Exception('Les catégories du modèle sont introuvables.');
    }

    ui.Image? image;

    try {
      image = await _chargerImage(url);

      final entreeTensor = _interpreteur!.getInputTensor(0);
      final sortieTensor = _interpreteur!.getOutputTensor(0);

      final dimensions = entreeTensor.shape;

      if (dimensions.length != 4) {
        throw Exception('Dimensions d’entrée non prises en charge.');
      }

      final hauteur = dimensions[1];
      final largeur = dimensions[2];
      final canaux = dimensions[3];

      if (hauteur <= 0 || largeur <= 0 || canaux < 3) {
        throw Exception('Dimensions de l’image invalides.');
      }

      final pixels = await _redimensionnerImage(
        image,
        largeur,
        hauteur,
      );

      final valeurs = _preparerPixels(
        pixels,
        entreeTensor.type,
        canaux,
      );

      final entree = _construireBuffer(
        dimensions,
        valeurs,
      );

      final sortie = _creerBuffer(
        sortieTensor.shape,
        sortieTensor.type,
      );

      _interpreteur!.run(entree, sortie);

      final scores = _aplatir(sortie);

      if (scores.isEmpty) {
        throw Exception('Aucun résultat obtenu.');
      }

      var meilleurIndice = 0;

      for (var i = 1; i < scores.length; i++) {
        if (scores[i] > scores[meilleurIndice]) {
          meilleurIndice = i;
        }
      }

      if (meilleurIndice >= _etiquettes.length) {
        throw Exception(
          'Résultats incompatibles avec les catégories.',
        );
      }

      final categorie = _etiquettes[meilleurIndice];

      debugPrint('Scores du modèle : $scores');
      debugPrint('Catégorie prédite : $categorie');

      return categorie;
    } catch (erreur) {
      debugPrint('Erreur pendant la prédiction : $erreur');
      rethrow;
    } finally {
      image?.dispose();
    }
  }

  Future<ui.Image> _chargerImage(String url) async {
    final completer = Completer<ui.Image>();
    final flux = NetworkImage(url).resolve(
      const ImageConfiguration(),
    );

    late ImageStreamListener ecouteur;

    ecouteur = ImageStreamListener(
      (information, synchronouslyLoaded) {
        if (!completer.isCompleted) {
          completer.complete(information.image);
        }

        flux.removeListener(ecouteur);
      },
      onError: (erreur, trace) {
        if (!completer.isCompleted) {
          completer.completeError(
            Exception(
              'Impossible de charger l’image. Vérifie son URL.',
            ),
            trace,
          );
        }

        flux.removeListener(ecouteur);
      },
    );

    flux.addListener(ecouteur);

    return completer.future;
  }

  Future<Uint8List> _redimensionnerImage(
    ui.Image image,
    int largeur,
    int hauteur,
  ) async {
    final recorder = ui.PictureRecorder();
    final canvas = ui.Canvas(recorder);

    canvas.drawRect(
      ui.Rect.fromLTWH(
        0,
        0,
        largeur.toDouble(),
        hauteur.toDouble(),
      ),
      ui.Paint()..color = const ui.Color(0xFFFFFFFF),
    );

    canvas.drawImageRect(
      image,
      ui.Rect.fromLTWH(
        0,
        0,
        image.width.toDouble(),
        image.height.toDouble(),
      ),
      ui.Rect.fromLTWH(
        0,
        0,
        largeur.toDouble(),
        hauteur.toDouble(),
      ),
      ui.Paint()..filterQuality = ui.FilterQuality.high,
    );

    final picture = recorder.endRecording();

    final imageRedimensionnee = await picture.toImage(
      largeur,
      hauteur,
    );

    picture.dispose();

    final donnees = await imageRedimensionnee.toByteData(
      format: ui.ImageByteFormat.rawRgba,
    );

    imageRedimensionnee.dispose();

    if (donnees == null) {
      throw Exception('Lecture des pixels impossible.');
    }

    return donnees.buffer.asUint8List(
      donnees.offsetInBytes,
      donnees.lengthInBytes,
    );
  }

  List<num> _preparerPixels(
    Uint8List pixels,
    TensorType type,
    int canaux,
  ) {
    final resultat = <num>[];
    final nombrePixels = pixels.length ~/ 4;

    for (var i = 0; i < nombrePixels; i++) {
      final position = i * 4;

      final rouge = pixels[position];
      final vert = pixels[position + 1];
      final bleu = pixels[position + 2];

      if (type == TensorType.float32) {
        resultat
          ..add(rouge / 127.5 - 1.0)
          ..add(vert / 127.5 - 1.0)
          ..add(bleu / 127.5 - 1.0);
      } else if (type == TensorType.uint8) {
        resultat
          ..add(rouge)
          ..add(vert)
          ..add(bleu);
      } else if (type == TensorType.int8) {
        resultat
          ..add(rouge - 128)
          ..add(vert - 128)
          ..add(bleu - 128);
      } else if (type == TensorType.int32) {
        resultat
          ..add(rouge)
          ..add(vert)
          ..add(bleu);
      } else {
        throw Exception(
          'Type de modèle non pris en charge : $type',
        );
      }

      if (canaux == 4) {
        if (type == TensorType.float32) {
          resultat.add(1.0);
        } else if (type == TensorType.int8) {
          resultat.add(127);
        } else {
          resultat.add(255);
        }
      }
    }

    return resultat;
  }

  dynamic _construireBuffer(
    List<int> dimensions,
    List<num> valeurs,
  ) {
    var index = 0;

    dynamic construire(int niveau) {
      if (niveau == dimensions.length) {
        return valeurs[index++];
      }

      return List.generate(
        dimensions[niveau],
        (_) => construire(niveau + 1),
      );
    }

    return construire(0);
  }

  dynamic _creerBuffer(
    List<int> dimensions,
    TensorType type, [
    int niveau = 0,
  ]) {
    if (niveau == dimensions.length) {
      return type == TensorType.int32 ? 0 : 0.0;
    }

    return List.generate(
      dimensions[niveau],
      (_) => _creerBuffer(
        dimensions,
        type,
        niveau + 1,
      ),
    );
  }

  List<double> _aplatir(dynamic valeur) {
    final resultat = <double>[];

    void parcourir(dynamic element) {
      if (element is List) {
        for (final sousElement in element) {
          parcourir(sousElement);
        }
      } else if (element is num) {
        resultat.add(element.toDouble());
      }
    }

    parcourir(valeur);

    return resultat;
  }

  void fermer() {
    _interpreteur?.close();
    _interpreteur = null;
  }
}
