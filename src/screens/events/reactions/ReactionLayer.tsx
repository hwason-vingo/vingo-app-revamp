import React, { forwardRef, useCallback, useEffect, useImperativeHandle, useRef, useState } from 'react';
import { Animated, Easing, Platform, StyleSheet, View } from 'react-native';
import {
  REACTION, REACTIONS, floatOpacity, floatRotation, floatScale, floatX, floatY, randomParams, reactionImage, sample,
  SAMPLE_T, type FloatParams, type ReactionKind,
} from './motion';

const ND = Platform.OS !== 'web';

interface FloatItem { id: number; kind: ReactionKind; p: FloatParams; size: number; peak: number }

/** One emoji rising from the spawn point. Runs once, then calls onDone. */
const ReactionFloat = React.memo(function ReactionFloat({ item, onDone }: { item: FloatItem; onDone: (id: number) => void }) {
  const t = useRef(new Animated.Value(0)).current;
  const { p, size, peak } = item;
  const range = { inputRange: SAMPLE_T };
  const tx = useRef(t.interpolate({ ...range, outputRange: sample((v) => floatX(v, p) + p.jitter) })).current;
  const ty = useRef(t.interpolate({ ...range, outputRange: sample(floatY) })).current;
  const sc = useRef(t.interpolate({ ...range, outputRange: sample(floatScale) })).current;
  const op = useRef(t.interpolate({ ...range, outputRange: sample((v) => floatOpacity(v, peak)) })).current;
  const rot = useRef(t.interpolate({ ...range, outputRange: sample((v) => floatRotation(v, p)).map((d) => `${d}deg`) })).current;

  useEffect(() => {
    const a = Animated.timing(t, { toValue: 1, duration: REACTION.duration, easing: Easing.linear, useNativeDriver: ND });
    a.start(({ finished }) => finished && onDone(item.id));
    return () => a.stop();
  }, [t, item.id, onDone]);

  return (
    <Animated.Image
      source={reactionImage(item.kind)}
      style={{
        position: 'absolute', left: -size / 2, top: -size, width: size, height: size, opacity: op,
        transform: [{ translateX: tx }, { translateY: ty }, { rotate: rot }, { scale: sc }],
      }}
    />
  );
});

export interface ReactionLayerHandle {
  /** Your own tap: full size and opacity. */
  spawn: (kind: ReactionKind) => void;
  /** Someone else's reaction: a touch smaller and lighter. */
  spawnAmbient: (kind?: ReactionKind) => void;
}

/**
 * Floats rise from `origin` (the reaction button's top-centre, in the parent's coordinates).
 * The layer is touch-transparent and draws nothing outside the floats themselves.
 * `ambient`: also show other people's reactions at a natural, uneven pace.
 */
export const ReactionLayer = forwardRef<ReactionLayerHandle, { origin: { x: number; y: number }; ambient?: boolean }>(
  function ReactionLayer({ origin, ambient = false }, ref) {
    const [items, setItems] = useState<FloatItem[]>([]);
    const nextId = useRef(1);

    const add = useCallback((kind: ReactionKind, mine: boolean) => {
      const item: FloatItem = {
        id: nextId.current++, kind, p: randomParams(),
        size: mine ? REACTION.size : REACTION.ambientSize,
        peak: mine ? REACTION.peak : REACTION.peak * REACTION.ambientOpacity,
      };
      setItems((list) => [...list, item].slice(-REACTION.maxAlive));
    }, []);
    const done = useCallback((id: number) => setItems((list) => list.filter((i) => i.id !== id)), []);

    useImperativeHandle(ref, () => ({
      spawn: (kind) => add(kind, true),
      spawnAmbient: (kind) => add(kind ?? pickAmbient(), false),
    }), [add]);

    useEffect(() => {
      if (!ambient) return;
      let timer: ReturnType<typeof setTimeout>;
      const [lo, hi] = REACTION.ambientEvery;
      const tick = () => { add(pickAmbient(), false); timer = setTimeout(tick, lo + Math.random() * (hi - lo)); };
      timer = setTimeout(tick, 600);
      return () => clearTimeout(timer);
    }, [ambient, add]);

    return (
      <View pointerEvents="none" style={[StyleSheet.absoluteFill, { zIndex: 20 }]}>
        <View style={{ position: 'absolute', left: origin.x, top: origin.y - REACTION.spawnAbove }}>
          {items.map((i) => <ReactionFloat key={i.id} item={i} onDone={done} />)}
        </View>
      </View>
    );
  },
);

/** Other people react mostly with 🔥; the rest are spread out. */
function pickAmbient(): ReactionKind {
  const r = Math.random();
  if (r < 0.55) return 'fire';
  return REACTIONS[1 + Math.floor(Math.random() * (REACTIONS.length - 1))].kind;
}
