// Raster assets exported from the Figma "Assets" page.
export const IMG = {
  '3d-phone': require('../../assets/img/3d-phone.png'),
  '3d-laptop': require('../../assets/img/3d-laptop.png'),
  '3d-watch': require('../../assets/img/3d-watch.png'),
  '3d-controller': require('../../assets/img/3d-controller.png'),
  '3d-camera': require('../../assets/img/3d-camera.png'),
  '3d-headphones': require('../../assets/img/3d-headphones.png'),
  '3d-sneaker': require('../../assets/img/3d-sneaker.png'),
  '3d-guitar': require('../../assets/img/3d-guitar.png'),
  phone: require('../../assets/img/photo-phone.jpg'),
  watch: require('../../assets/img/photo-watch.jpg'),
  camera: require('../../assets/img/photo-camera.jpg'),
  laptop: require('../../assets/img/photo-laptop.jpg'),
  console: require('../../assets/img/photo-console.jpg'),
  headphones: require('../../assets/img/photo-headphones.jpg'),
  sneakers: require('../../assets/img/photo-sneakers.jpg'),
  guitar: require('../../assets/img/photo-guitar.jpg'),
  priya: require('../../assets/img/avatar-priya.jpg'),
  arjun: require('../../assets/img/avatar-arjun.jpg'),
  meera: require('../../assets/img/avatar-meera.jpg'),
  kabir: require('../../assets/img/avatar-kabir.jpg'),
} as const;
export type ImgKey = keyof typeof IMG;
