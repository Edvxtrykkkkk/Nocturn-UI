import React, { useEffect, useMemo, useRef, useState } from 'react';
import { NocturnIcon } from '../nocturn/icons';
import { NocturnTheme } from '../nocturn/theme';

export interface DropdownAnchor {
  x: number;
  y: number;
  width: number;
  height: number;
}

interface DropdownCardProps {
  isOpen: boolean;
  anchor: DropdownAnchor | null;
  options: string[];
  multi: boolean;
  selectedSingle?: string | null;
  selectedMulti?: string[];
  onSelectSingle?: (value: string) => void;
  onToggleMulti?: (value: string) => void;
  onClose: () => void;
}

const CARD_WIDTH = 156;
const MAX_VISIBLE_OPTIONS = 4;
const SEARCH_HEADER_HEIGHT = 27;

export const DropdownCard: React.FC<DropdownCardProps> = ({
  isOpen,
  anchor,
  options,
  multi,
  selectedSingle,
  selectedMulti = [],
  onSelectSingle,
  onToggleMulti,
  onClose,
}) => {
  const [query, setQuery] = useState('');
  const searchInputRef = useRef<HTMLInputElement>(null);

  useEffect(() => {
    if (isOpen) {
      setQuery('');
      requestAnimationFrame(() => {
        searchInputRef.current?.focus();
      });
    }
  }, [isOpen]);

  const filteredOptions = useMemo(() => {
    const trimmed = query.trim().toLowerCase();
    if (!trimmed) return options;
    return options.filter((opt) => opt.toLowerCase().includes(trimmed));
  }, [options, query]);

  if (!isOpen || !anchor || options.length === 0) {
    return null;
  }

  const visibleCount =
    filteredOptions.length === 0
      ? 1
      : Math.min(filteredOptions.length, MAX_VISIBLE_OPTIONS);
  const targetH =
    SEARCH_HEADER_HEIGHT + visibleCount * NocturnTheme.DropdownOptionHeight;

  const relRight = anchor.x + anchor.width;
  const cardX = Math.min(
    NocturnTheme.WindowWidth - CARD_WIDTH - 10,
    Math.max(10, relRight - CARD_WIDTH)
  );
  const belowY = anchor.y + anchor.height + 4;
  const aboveY = anchor.y - targetH - 4;
  const maxBottom = NocturnTheme.WindowHeight - NocturnTheme.BottombarHeight - 4;
  const cardY =
    belowY + targetH > maxBottom && aboveY >= NocturnTheme.TrackHeight + 4
      ? aboveY
      : belowY;

  const isSelected = (opt: string) =>
    multi ? selectedMulti.includes(opt) : selectedSingle === opt;

  return (
    <>
      <button
        type="button"
        aria-label="Close dropdown"
        onClick={onClose}
        className="absolute inset-0 z-20 cursor-default bg-transparent"
      />
      <div
        className="absolute z-30 overflow-hidden"
        style={{
          left: cardX,
          top: cardY,
          width: CARD_WIDTH,
          height: targetH,
          backgroundColor: NocturnTheme.DropdownCard,
          borderRadius: NocturnTheme.CornerCard,
          border: `1px solid ${NocturnTheme.DropdownCardStroke}`,
          boxShadow: '0 8px 20px rgba(0, 0, 0, 0.55)',
        }}
      >
        <div
          className="relative flex items-center"
          style={{
            height: SEARCH_HEADER_HEIGHT - 1,
            backgroundColor: NocturnTheme.DropdownCard,
            padding: '4px 6px',
          }}
        >
          <div
            className="flex h-[18px] w-full items-center gap-1.5 px-1.5"
            style={{
              backgroundColor: NocturnTheme.ControlBg,
              borderRadius: 4,
              border: `1px solid ${NocturnTheme.Stroke}`,
            }}
          >
            <NocturnIcon
              name="search"
              size={10}
              color={NocturnTheme.TextDim}
              opacity={0.75}
            />
            <input
              ref={searchInputRef}
              type="text"
              value={query}
              onChange={(e) => setQuery(e.target.value)}
              placeholder="Search..."
              className="w-full bg-transparent text-[10px] outline-none"
              style={{
                color: NocturnTheme.Text,
              }}
            />
          </div>
        </div>
        <div
          style={{
            height: 1,
            width: CARD_WIDTH,
            backgroundColor: NocturnTheme.Line,
          }}
        />
        <div
          className="nocturn-scroll-hidden overflow-y-auto"
          style={{
            height: targetH - SEARCH_HEADER_HEIGHT,
          }}
        >
          {filteredOptions.length === 0 ? (
            <div
              className="flex items-center justify-center text-[11px]"
              style={{
                height: NocturnTheme.DropdownOptionHeight,
                color: NocturnTheme.TextDim,
                opacity: 0.65,
              }}
            >
              No results
            </div>
          ) : (
            filteredOptions.map((opt, idx) => {
              const selected = isSelected(opt);
              const isLast = idx === filteredOptions.length - 1;
              return (
                <div key={opt} className="relative">
                  <button
                    type="button"
                    onClick={() => {
                      if (multi) {
                        onToggleMulti?.(opt);
                      } else {
                        onSelectSingle?.(opt);
                        onClose();
                      }
                    }}
                    className="flex w-full items-center justify-between px-3 text-left transition-colors duration-100"
                    style={{
                      height: NocturnTheme.DropdownOptionHeight,
                      backgroundColor: selected
                        ? NocturnTheme.ControlBg
                        : NocturnTheme.DropdownCard,
                      color: selected ? NocturnTheme.Text : NocturnTheme.TextDim,
                      fontWeight: selected ? 500 : 400,
                      fontSize: NocturnTheme.InputSize,
                      borderBottomLeftRadius: isLast ? NocturnTheme.CornerCard : 0,
                      borderBottomRightRadius: isLast ? NocturnTheme.CornerCard : 0,
                    }}
                    onMouseEnter={(e) => {
                      if (!selected) {
                        e.currentTarget.style.backgroundColor = NocturnTheme.RowHover;
                      }
                    }}
                    onMouseLeave={(e) => {
                      e.currentTarget.style.backgroundColor = selected
                        ? NocturnTheme.ControlBg
                        : NocturnTheme.DropdownCard;
                    }}
                  >
                    <span className="truncate pr-2">{opt}</span>
                    {selected && (
                      <NocturnIcon
                        name="check"
                        size={11}
                        color={NocturnTheme.Accent}
                      />
                    )}
                  </button>
                  {!isLast && (
                    <div
                      className="mx-2"
                      style={{
                        height: 1,
                        backgroundColor: NocturnTheme.Line,
                      }}
                    />
                  )}
                </div>
              );
            })
          )}
        </div>
      </div>
    </>
  );
};
