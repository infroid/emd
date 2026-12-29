/// The parts one can take out and look at. The names are those of the map in the patient app.
enum BodyPart {
  heart(['heart'], size: .150),
  lungs(['lungs', 'windpipe'], size: .270),
  brain(['brain'], size: .150),
  larynx(['larynx'], size: .075),
  liver(['liver'], size: .180),
  stomach(['stomach'], size: .130),
  kidneys(['kidneys'], size: .300),
  digestion(['digestion'], size: .330);

  const BodyPart(this.meshes, {required this.size});

  /// What belongs to it in the model.
  final List<String> meshes;

  /// Its height in the body, in metres. A small part is brought closer than a large one.
  final double size;
}

/// The two figures of the first version. Which one to show is the choice of the person, never a guess.
enum BodyFigure {
  one('assets/body_f.glb', tall: 1.765),
  two('assets/body_m.glb', tall: 1.853);

  const BodyFigure(this.asset, {required this.tall});
  final String asset;

  /// Metres, from the floor to the crown.
  final double tall;
}

/// Whose models these are. Their licence (CC BY 4.0) asks every app that shows the body to show this line too.
const bodyCredit =
    'Organs: Human Reference Atlas (HuBMAP, NIH) and BodyParts3D (DBCLS), CC BY 4.0, changed. '
    'Brain: Allen Human Reference Atlas 3D, CC BY 4.0, changed. Figure: Anny (Naver Labs).';
