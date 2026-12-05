import React from 'react';
import {
  AlertTriangle,
  ArrowDown,
  ArrowLeft,
  ArrowRight,
  ArrowUp,
  Bell,
  Check,
  CheckCircle2,
  ChevronDown,
  ChevronLeft,
  ChevronRight,
  ChevronUp,
  Component,
  Copy,
  EllipsisVertical,
  Eraser,
  Globe,
  Info,
  Maximize2,
  MessageSquare,
  Minus,
  MinusCircle,
  MousePointerClick,
  PlusCircle,
  Power,
  Search,
  Sparkles,
  UserRoundPen,
  X,
  XCircle,
} from 'lucide-react';
import { LUCIDE_ICON_ASSETS } from './lucideIconsData';

export const ICON_ASSET_MAP: Record<string, string> = LUCIDE_ICON_ASSETS;

const ASSET_ID_TO_NAME: Record<string, string> = Object.fromEntries(
  Object.entries(ICON_ASSET_MAP).map(([name, id]) => [id, name])
);

function toKebabCase(value: string): string {
  return value
    .replace(/([a-z0-9])([A-Z])/g, '$1-$2')
    .replace(/[_\s]+/g, '-')
    .toLowerCase();
}

export function resolveIconAsset(value?: string): string {
  if (!value) return ICON_ASSET_MAP.component;
  if (value.startsWith('rbxassetid://')) return value;
  if (ICON_ASSET_MAP[value]) return ICON_ASSET_MAP[value];
  const kebab = toKebabCase(value);
  if (ICON_ASSET_MAP[kebab]) return ICON_ASSET_MAP[kebab];
  return ICON_ASSET_MAP.component;
}

export function resolveIconName(value?: string): string {
  if (!value) return 'component';
  if (value.startsWith('rbxassetid://')) {
    return ASSET_ID_TO_NAME[value] ?? 'component';
  }
  if (value in ICON_ASSET_MAP) return value;
  const kebab = toKebabCase(value);
  if (kebab in ICON_ASSET_MAP) return kebab;
  return 'component';
}

interface NocturnIconProps {
  name?: string;
  size?: number;
  color?: string;
  opacity?: number;
  className?: string;
}

export const NocturnIcon: React.FC<NocturnIconProps> = ({
  name,
  size = 14,
  color = 'currentColor',
  opacity = 1,
  className = '',
}) => {
  const resolved = toKebabCase(resolveIconName(name));
  const style: React.CSSProperties = {
    width: size,
    height: size,
    color,
    opacity,
    flexShrink: 0,
  };

  const commonProps = {
    size,
    strokeWidth: 2,
    style,
    className,
    'aria-hidden': true as const,
  };

  switch (resolved) {
    case 'arrow-left':
      return <ArrowLeft {...commonProps} />;
    case 'arrow-right':
      return <ArrowRight {...commonProps} />;
    case 'arrow-up':
      return <ArrowUp {...commonProps} />;
    case 'arrow-down':
      return <ArrowDown {...commonProps} />;
    case 'minimal':
    case 'minus':
      return <Minus {...commonProps} />;
    case 'maximize':
    case 'maximize-2':
      return <Maximize2 {...commonProps} />;
    case 'search':
      return <Search {...commonProps} />;
    case 'clear':
    case 'eraser':
      return <Eraser {...commonProps} />;
    case 'copy':
      return <Copy {...commonProps} />;
    case 'click':
    case 'mouse-pointer-click':
      return <MousePointerClick {...commonProps} />;
    case 'check':
      return <Check {...commonProps} />;
    case 'power':
      return <Power {...commonProps} />;
    case 'chevron-up':
      return <ChevronUp {...commonProps} />;
    case 'chevron-down':
      return <ChevronDown {...commonProps} />;
    case 'chevron-left':
      return <ChevronLeft {...commonProps} />;
    case 'chevron-right':
      return <ChevronRight {...commonProps} />;
    case 'x':
      return <X {...commonProps} />;
    case 'globe':
      return <Globe {...commonProps} />;
    case 'user-round-pen':
      return <UserRoundPen {...commonProps} />;
    case 'ellipsis-vertical':
      return <EllipsisVertical {...commonProps} />;
    case 'discord':
    case 'message-square':
      return <MessageSquare {...commonProps} />;
    case 'decrease':
    case 'circle-minus':
      return <MinusCircle {...commonProps} />;
    case 'increase':
    case 'circle-plus':
      return <PlusCircle {...commonProps} />;
    case 'bell':
      return <Bell {...commonProps} />;
    case 'info':
      return <Info {...commonProps} />;
    case 'circle-check':
    case 'check-circle-2':
      return <CheckCircle2 {...commonProps} />;
    case 'triangle-alert':
      return <AlertTriangle {...commonProps} />;
    case 'circle-x':
      return <XCircle {...commonProps} />;
    case 'sparkles':
      return <Sparkles {...commonProps} />;
    case 'component':
    default:
      return <Component {...commonProps} />;
  }
};
