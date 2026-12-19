import type { ImageSourcePropType } from 'react-native';

export const objects3d = {
  phone: require('../../assets/images/3d-phone.png'),
  laptop: require('../../assets/images/3d-laptop.png'),
  watch: require('../../assets/images/3d-watch.png'),
  controller: require('../../assets/images/3d-controller.png'),
  camera: require('../../assets/images/3d-camera.png'),
  headphones: require('../../assets/images/3d-headphones.png'),
  sneaker: require('../../assets/images/3d-sneaker.png'),
  guitar: require('../../assets/images/3d-guitar.png'),
} as const satisfies Record<string, ImageSourcePropType>;

export const photos = {
  phone: require('../../assets/images/photo-phone.png'),
  watch: require('../../assets/images/photo-watch.png'),
  camera: require('../../assets/images/photo-camera.png'),
  laptop: require('../../assets/images/photo-laptop.png'),
  console: require('../../assets/images/photo-console.png'),
  headphones: require('../../assets/images/photo-headphones.png'),
  sneakers: require('../../assets/images/photo-sneakers.png'),
  guitar: require('../../assets/images/photo-guitar.png'),
} as const satisfies Record<string, ImageSourcePropType>;

export const avatars = {
  priya: require('../../assets/images/avatar-priya.png'),
  arjun: require('../../assets/images/avatar-arjun.png'),
  meera: require('../../assets/images/avatar-meera.png'),
  kabir: require('../../assets/images/avatar-kabir.png'),
} as const satisfies Record<string, ImageSourcePropType>;

export type Object3dName = keyof typeof objects3d;
export type PhotoName = keyof typeof photos;
export type AvatarName = keyof typeof avatars;

/** Reaction emojis (Noto Color Emoji, Apache 2.0), 144 px. */
export const emoji = {
  fire: require('../../assets/images/emoji/fire.png'),
  heartEyes: require('../../assets/images/emoji/heart-eyes.png'),
  wow: require('../../assets/images/emoji/wow.png'),
  clap: require('../../assets/images/emoji/clap.png'),
  money: require('../../assets/images/emoji/money.png'),
} as const satisfies Record<string, ImageSourcePropType>;

export type EmojiName = keyof typeof emoji;
