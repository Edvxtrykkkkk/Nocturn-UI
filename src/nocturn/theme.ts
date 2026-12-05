// Nocturn UI | Core Theme & Utility Helpers (ported from core/Theme.lua & core/Utilities.lua)

export const NocturnTheme = {
  Background: '#000000',
  Track: '#181818',
  SearchBox: '#181818',
  ControlBg: '#181818',
  RowHover: '#131315',
  InputFocusBg: '#1e1e20',
  Card: '#0e0e0e',
  DropdownCard: '#101012',
  DropdownCardStroke: '#202024',
  Line: '#121212',
  Stroke: '#111112',
  StrokeFocus: '#3a3a40',
  Text: '#ffffff',
  TextDim: '#d4d4d4',
  Placeholder: '#414141',
  Handle: '#545454',
  HintHeading: '#a5a5aa',
  Accent: '#ffffff',
  CheckboxColor: '#c3c3c8',
  ToggleOffTrack: '#1c1c1e',
  ToggleActiveTrack: '#545454',
  SliderTrackBg: '#141416',
  SliderFill: '#444448',
  SliderFillActive: '#73737a',
  SliderTick: '#26262a',
  SliderKnobBg: '#101012',
  PageBg: '#2d2d30',
  ScrollBg: '#232323',

  TitleSize: 14,
  TextSize: 12,
  DescSize: 10,
  InputSize: 11,
  SearchSize: 12,

  WindowWidth: 440,
  WindowHeight: 320,
  TrackHeight: 16,
  PageHeight: 304,
  BottombarHeight: 52,
  CardWidth: 420,
  LineWidth: 400,
  RowHeight: 40,
  FeatureRowHeight: 42,
  FeatureDescRowHeight: 46,
  DropdownOptionHeight: 30,

  CornerWindow: 12,
  CornerTrack: 12,
  CornerDrag: 2,
  CornerSearch: 12,
  CornerBack: 12,
  CornerCard: 8,
  CornerControl: 5,
  CornerCheckbox: 5,

  NavHomeDurationMs: 250,
  NavTabDurationMs: 150,
  ControlDurationMs: 150,
  WindowOpenDurationMs: 300,
  WindowCloseDurationMs: 250,

  DefaultTitle: 'Nocturn',
} as const;

export type CornerRole = 'single' | 'top' | 'middle' | 'bottom';

export function getCornerRole(idx: number, count: number): CornerRole {
  if (count <= 1) return 'single';
  if (idx === 0) return 'top';
  if (idx === count - 1) return 'bottom';
  return 'middle';
}

export function getCornerRadiusStyle(
  role: CornerRole,
  radius: number = NocturnTheme.CornerCard
): string {
  switch (role) {
    case 'single':
      return `${radius}px`;
    case 'top':
      return `${radius}px ${radius}px 0 0`;
    case 'bottom':
      return `0 0 ${radius}px ${radius}px`;
    case 'middle':
    default:
      return '0px';
  }
}

export function formatNumber(value: number, increment: number): string {
  if (increment >= 1 && Math.floor(increment) === increment) {
    return String(Math.round(value));
  }
  const incStr = String(increment);
  const dotPos = incStr.indexOf('.');
  const decimals = dotPos >= 0 ? incStr.length - dotPos - 1 : 0;
  return value.toFixed(decimals);
}

export function snapNumber(
  raw: number,
  minVal: number,
  maxVal: number,
  inc: number
): number {
  const steps = Math.round((raw - minVal) / inc);
  const clamped = Math.min(maxVal, Math.max(minVal, minVal + steps * inc));
  const formatted = Number(formatNumber(clamped, inc));
  return Number.isNaN(formatted) ? clamped : formatted;
}
