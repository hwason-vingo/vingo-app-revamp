// Figma "06 Practice auction" 13:280 — 30-second ghost auction. NOTE: the Figma frame is at 20%
// opacity (file leftover); built at full opacity.
// Mini simulation (no money moves): the rival (Bidder 2) leads at ₹2,600; the user sets a max bid
// with the stepper; Vingo's auto-bid answers with one increment (₹2,700) and keeps the lead
// "only as much as it takes", never above the max; the clock runs 0:24 -> 0:00; user wins and
// the result is handed to 07 You won via `flow.practice`.
import React, { useEffect, useRef, useState } from 'react';
import { Image, View } from 'react-native';
import { useNav } from '../../app/nav';
import { ScreenFrame } from '../../app/chrome';
import { Badge, BidStepper, Button, Text } from '../../components';
import { photos } from '../../assets/images';
import { Icon } from '../../icons/Icon';
import { radius, useTheme } from '../../theme';
import { PRACTICE, flow, inr } from './data';
import { BottomBlock, StepHeader, usePos } from './parts';

interface Row { who: string; amount: number; at: number; you: boolean }
const INITIAL_ROWS: Row[] = PRACTICE.history.map((h) => ({ who: h.who, amount: h.amount, at: -h.age, you: h.you }));
const AUTO_BID_AT = 1; // seconds after arming

export function PracticeScreen() {
  const nav = useNav();
  const { colors } = useTheme();
  const { y } = usePos();
  const [max, setMax] = useState(PRACTICE.defaultMax);
  const [running, setRunning] = useState(false);
  const [elapsed, setElapsed] = useState(0);
  const [rows, setRows] = useState<Row[]>(INITIAL_ROWS);
  const done = useRef(false);

  const lead = rows[0];
  const minMax = PRACTICE.rivalBid + PRACTICE.step; // next valid bid (₹2,700)
  const secondsLeft = Math.max(0, PRACTICE.startSeconds - elapsed);
  const finished = running && secondsLeft === 0;
  const youLead = lead.you;

  useEffect(() => {
    if (!running) return;
    const id = setInterval(() => setElapsed((e) => e + 1), 1000);
    return () => clearInterval(id);
  }, [running]);

  // auto-bid: answers the rival with the smallest bid that takes the lead, never above max
  useEffect(() => {
    if (!running || elapsed < AUTO_BID_AT) return;
    setRows((r) => {
      const top = r[0];
      const next = top.amount + PRACTICE.step;
      if (top.you || next > max) return r;
      return [{ who: 'You · auto-bid', amount: next, at: AUTO_BID_AT, you: true }, ...r];
    });
  }, [running, elapsed, max]);

  useEffect(() => {
    if (!finished || done.current) return;
    done.current = true;
    flow.practice = { max, paid: lead.amount };
    const id = setTimeout(() => nav.go('won-credit'), 900);
    return () => clearTimeout(id);
  }, [finished, max, lead.amount, nav]);

  const age = (r: Row) => {
    const s = Math.max(0, elapsed - r.at);
    return s < 1 ? 'just now' : `${s}s ago`;
  };
  const clock = `0:${String(secondsLeft).padStart(2, '0')}`;
  const status = finished ? 'You won' : youLead ? 'You lead' : `${lead.who} leads`;
  const statusColor = youLead ? 'textBrand' : 'textLive';

  return (
    <ScreenFrame statusBar="Dark">
      <StepHeader step={4} onBack={() => nav.go('area')} onSkip={() => nav.go('explore')} />

      <Badge type="Deal" label="Practice round · no money moves" style={{ position: 'absolute', left: 24, top: y(118) }} />
      <Text variant="titleXL" style={{ position: 'absolute', left: 24, right: 24, top: y(158) }}>Try a 30-second auction</Text>

      <View style={{ position: 'absolute', left: 24, right: 24, top: y(208), height: 176, borderRadius: radius.xl, overflow: 'hidden' }}>
        <Image source={photos.headphones} resizeMode="cover" style={{ width: '100%', height: '100%' }} />
        <Badge type="Live" label={`LIVE · ${clock}`} style={{ position: 'absolute', left: 12, top: 12 }} />
      </View>

      <View style={{ position: 'absolute', left: 24, right: 24, top: y(396), flexDirection: 'row', justifyContent: 'space-between', alignItems: 'center' }}>
        <View>
          <Text variant="bodyMediumStrong">{PRACTICE.item}</Text>
          <Text variant="captionRegular" color="textSecondary">{PRACTICE.condition}</Text>
        </View>
        <View style={{ alignItems: 'flex-end' }}>
          <Text variant="priceLarge">{inr(lead.amount)}</Text>
          <Text variant="captionStrong" color={statusColor}>{status}</Text>
        </View>
      </View>

      <View style={{ position: 'absolute', left: 24, right: 24, top: y(448), backgroundColor: colors.bgSecondary, borderRadius: radius.lg, paddingHorizontal: 16, paddingVertical: 14, gap: 10 }}>
        {rows.slice(0, 3).map((r, i) => (
          <View key={`${r.at}-${r.amount}-${i}`} style={{ flexDirection: 'row', justifyContent: 'space-between' }}>
            <Text variant={r.you ? 'bodySmallStrong' : 'bodySmall'} color={r.you ? 'textBrand' : 'textPrimary'}>{r.who}</Text>
            <Text variant="bodySmall" color="textSecondary">{`${inr(r.amount)} · ${age(r)}`}</Text>
          </View>
        ))}
      </View>

      <BidStepper
        amount={inr(max)}
        style={{ position: 'absolute', left: 24, right: 24, top: y(578) }}
        minusDisabled={running || max <= minMax}
        plusDisabled={running || max >= PRACTICE.maxCeiling}
        onMinus={() => setMax((m) => Math.max(minMax, m - PRACTICE.step))}
        onPlus={() => setMax((m) => Math.min(PRACTICE.maxCeiling, m + PRACTICE.step))}
      />

      <View style={{ position: 'absolute', left: 24, top: y(690), flexDirection: 'row', gap: 10 }}>
        <Icon name="sparkle" size={20} color={colors.iconBrand} />
        <Text variant="bodySmall" color="textSecondary" style={{ width: 320 }}>
          Vingo bids for you, only as much as it takes to stay on top, never above your max.
        </Text>
      </View>

      <BottomBlock bottomEdge={824}>
        <Button
          label={running ? `Bidding for you up to ${inr(max)}` : `Set max bid ${inr(max)}`}
          variant="Primary" fullWidth disabled={running}
          onPress={() => { setElapsed(0); setRunning(true); }}
        />
      </BottomBlock>
    </ScreenFrame>
  );
}
