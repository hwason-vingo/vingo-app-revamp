/// 3D object, photo and avatar assets exported from Figma (`assets/images`).
library;

enum Object3d { phone, laptop, watch, controller, camera, headphones, sneaker, guitar }

enum Photo { phone, watch, camera, laptop, console, headphones, sneakers, guitar }

enum Avatar { priya, arjun, meera, kabir }

extension Object3dAsset on Object3d {
  String get asset => 'assets/images/3d-$name.png';
}

extension PhotoAsset on Photo {
  String get asset => 'assets/images/photo-$name.png';
}

extension AvatarAsset on Avatar {
  String get asset => 'assets/images/avatar-$name.png';
}

/// Every bundled image (precached at launch so screens never pop in).
List<String> get allImageAssets => [
      for (final o in Object3d.values) o.asset,
      for (final p in Photo.values) p.asset,
      for (final a in Avatar.values) a.asset,
      'assets/images/onboarding-area-radius.png',
      'assets/images/onboarding-area-ring.png',
    ];
