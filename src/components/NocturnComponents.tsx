import React, { useEffect, useMemo, useRef, useState } from 'react';
import { NocturnIcon } from '../nocturn/icons';
import {
  type CornerRole,
  NocturnTheme,
  formatNumber,
  getCornerRadiusStyle,
  snapNumber,
} from '../nocturn/theme';
import type {
  ButtonItem,
  CheckboxItem,
  CustomItem,
  HeaderItem,
  InputItem,
  ListItem,
  NocturnItem,
  ParagraphItem,
  SliderItem,
  ToggleItem,
} from '../nocturn/types';
import type { DropdownAnchor } from './DropdownCard';

interface ComponentRowProps {
  item: NocturnItem;
  cornerRole: CornerRole;
  windowRef: React.RefObject<HTMLDivElement | null>;
  activeDropdownId: string | null;
  onUpdateItem: (id: string, updater: (prev: NocturnItem) => NocturnItem) => void;
  onOpenDropdown: (id: string, anchor: DropdownAnchor) => void;
  onCloseDropdown: () => void;
}

const FeatureText: React.FC<{
  name: string;
  description?: string;
  maxWidth: number;
}> = ({ name, description, maxWidth }) => (
  <div
    className="flex flex-col justify-center overflow-hidden"
    style={{ maxWidth }}
  >
    <span
      className="truncate font-medium leading-[14px]"
      style={{
        fontSize: NocturnTheme.TextSize,
        color: NocturnTheme.Text,
      }}
    >
      {name}
    </span>
    {description && (
      <span
        className="mt-[1px] truncate font-normal leading-[14px]"
        style={{
          fontSize: NocturnTheme.DescSize,
          color: NocturnTheme.TextDim,
          opacity: 0.55,
        }}
      >
        {description}
      </span>
    )}
  </div>
);

const ToggleRow: React.FC<{
  item: ToggleItem;
  borderRadius: string;
  onChange: (next: boolean) => void;
}> = ({ item, borderRadius, onChange }) => {
  const height = item.description
    ? NocturnTheme.FeatureDescRowHeight
    : NocturnTheme.FeatureRowHeight;

  return (
    <button
      type="button"
      onClick={() => onChange(!item.value)}
      className="flex w-full items-center justify-between px-[14px] text-left transition-colors duration-100"
      style={{
        height,
        backgroundColor: NocturnTheme.Card,
        borderRadius,
      }}
      onMouseEnter={(e) => {
        e.currentTarget.style.backgroundColor = NocturnTheme.RowHover;
      }}
      onMouseLeave={(e) => {
        e.currentTarget.style.backgroundColor = NocturnTheme.Card;
      }}
      onMouseDown={(e) => {
        e.currentTarget.style.backgroundColor = NocturnTheme.ControlBg;
      }}
      onMouseUp={(e) => {
        e.currentTarget.style.backgroundColor = NocturnTheme.RowHover;
      }}
    >
      <FeatureText
        name={item.name}
        description={item.description}
        maxWidth={340}
      />
      <div
        className="relative shrink-0 transition-colors duration-150"
        style={{
          width: 34,
          height: 18,
          borderRadius: 9,
          backgroundColor: item.value
            ? NocturnTheme.ToggleActiveTrack
            : NocturnTheme.ToggleOffTrack,
        }}
      >
        <div
          className="absolute top-1/2 -translate-y-1/2 transition-all duration-150"
          style={{
            width: 12,
            height: 12,
            borderRadius: 6,
            left: item.value ? 19 : 3,
            backgroundColor: item.value
              ? NocturnTheme.Accent
              : NocturnTheme.TextDim,
            opacity: item.value ? 1 : 0.75,
          }}
        />
      </div>
    </button>
  );
};

const CheckboxRow: React.FC<{
  item: CheckboxItem;
  borderRadius: string;
  onChange: (next: boolean) => void;
}> = ({ item, borderRadius, onChange }) => {
  const height = item.description
    ? NocturnTheme.FeatureDescRowHeight
    : NocturnTheme.FeatureRowHeight;

  return (
    <button
      type="button"
      onClick={() => onChange(!item.value)}
      className="flex w-full items-center justify-between px-[14px] text-left transition-colors duration-100"
      style={{
        height,
        backgroundColor: NocturnTheme.Card,
        borderRadius,
      }}
      onMouseEnter={(e) => {
        e.currentTarget.style.backgroundColor = NocturnTheme.RowHover;
      }}
      onMouseLeave={(e) => {
        e.currentTarget.style.backgroundColor = NocturnTheme.Card;
      }}
      onMouseDown={(e) => {
        e.currentTarget.style.backgroundColor = NocturnTheme.ControlBg;
      }}
      onMouseUp={(e) => {
        e.currentTarget.style.backgroundColor = NocturnTheme.RowHover;
      }}
    >
      <FeatureText
        name={item.name}
        description={item.description}
        maxWidth={350}
      />
      <div
        className="flex shrink-0 items-center justify-center rounded-full transition-all duration-150"
        style={{
          width: 16,
          height: 16,
          border: `1px solid ${NocturnTheme.CheckboxColor}`,
          borderColor: item.value
            ? NocturnTheme.CheckboxColor
            : 'rgba(195, 195, 200, 0.25)',
        }}
      >
        <div
          className="rounded-full transition-all duration-150"
          style={{
            width: item.value ? 8 : 0,
            height: item.value ? 8 : 0,
            opacity: item.value ? 1 : 0,
            backgroundColor: NocturnTheme.CheckboxColor,
          }}
        />
      </div>
    </button>
  );
};

const ButtonRow: React.FC<{
  item: ButtonItem;
  borderRadius: string;
}> = ({ item, borderRadius }) => {
  const [flash, setFlash] = useState(false);
  const height = item.description
    ? NocturnTheme.FeatureDescRowHeight
    : NocturnTheme.FeatureRowHeight;

  return (
    <button
      type="button"
      onClick={() => {
        setFlash(true);
        setTimeout(() => setFlash(false), 160);
        item.onClick?.();
      }}
      className="flex w-full items-center justify-between px-[14px] text-left transition-colors duration-100"
      style={{
        height,
        backgroundColor: NocturnTheme.Card,
        borderRadius,
      }}
      onMouseEnter={(e) => {
        e.currentTarget.style.backgroundColor = NocturnTheme.RowHover;
      }}
      onMouseLeave={(e) => {
        e.currentTarget.style.backgroundColor = NocturnTheme.Card;
      }}
      onMouseDown={(e) => {
        e.currentTarget.style.backgroundColor = NocturnTheme.ControlBg;
      }}
      onMouseUp={(e) => {
        e.currentTarget.style.backgroundColor = NocturnTheme.RowHover;
      }}
    >
      <FeatureText
        name={item.name}
        description={item.description}
        maxWidth={352}
      />
      <NocturnIcon
        name="click"
        size={14}
        color={flash ? NocturnTheme.Accent : NocturnTheme.TextDim}
        opacity={flash ? 1 : 0.85}
      />
    </button>
  );
};

const InputRow: React.FC<{
  item: InputItem;
  borderRadius: string;
  onChange: (value: string, enterPressed: boolean) => void;
}> = ({ item, borderRadius, onChange }) => {
  const [draft, setDraft] = useState(item.value);
  const [focused, setFocused] = useState(false);

  useEffect(() => {
    setDraft(item.value);
  }, [item.value]);

  const height = item.description
    ? NocturnTheme.FeatureDescRowHeight
    : NocturnTheme.FeatureRowHeight;

  return (
    <div
      className="flex w-full items-center justify-between px-[14px] transition-colors duration-100"
      style={{
        height,
        backgroundColor: NocturnTheme.Card,
        borderRadius,
      }}
      onMouseEnter={(e) => {
        e.currentTarget.style.backgroundColor = NocturnTheme.RowHover;
      }}
      onMouseLeave={(e) => {
        e.currentTarget.style.backgroundColor = NocturnTheme.Card;
      }}
    >
      <FeatureText
        name={item.name}
        description={item.description}
        maxWidth={212}
      />
      <div
        className="flex shrink-0 items-center px-[9px] transition-colors duration-100"
        style={{
          width: 168,
          height: 25,
          backgroundColor: focused
            ? NocturnTheme.InputFocusBg
            : NocturnTheme.ControlBg,
          borderRadius: NocturnTheme.CornerControl,
          border: `1px solid ${
            focused ? NocturnTheme.StrokeFocus : NocturnTheme.Stroke
          }`,
        }}
      >
        <input
          type="text"
          value={draft}
          placeholder={item.placeholder ?? 'Enter text...'}
          onFocus={() => setFocused(true)}
          onBlur={() => {
            setFocused(false);
            onChange(draft, false);
          }}
          onKeyDown={(e) => {
            if (e.key === 'Enter') {
              onChange(draft, true);
              (e.currentTarget as HTMLInputElement).blur();
            }
          }}
          onChange={(e) => setDraft(e.target.value)}
          className="w-full bg-transparent font-medium outline-none placeholder:text-[#414141]"
          style={{
            fontSize: NocturnTheme.InputSize,
            color: NocturnTheme.Text,
          }}
        />
      </div>
    </div>
  );
};

const SliderRow: React.FC<{
  item: SliderItem;
  borderRadius: string;
  onChange: (value: number) => void;
}> = ({ item, borderRadius, onChange }) => {
  const trackRef = useRef<HTMLDivElement>(null);
  const [dragging, setDragging] = useState(false);

  const height = item.description ? 58 : 48;
  const trackWidth = 392;
  const thumbInset = 6;
  const alpha = Math.min(
    1,
    Math.max(0, (item.value - item.min) / (item.max - item.min))
  );

  const updateFromClientX = (clientX: number) => {
    const el = trackRef.current;
    if (!el) return;
    const rect = el.getBoundingClientRect();
    if (rect.width <= 0) return;
    const ratio = Math.min(1, Math.max(0, (clientX - rect.left) / rect.width));
    const raw = item.min + (item.max - item.min) * ratio;
    const snapped = snapNumber(raw, item.min, item.max, item.increment);
    if (snapped !== item.value) {
      onChange(snapped);
    }
  };

  useEffect(() => {
    if (!dragging) return;
    const handleMove = (e: PointerEvent) => {
      updateFromClientX(e.clientX);
    };
    const handleUp = () => {
      setDragging(false);
    };
    window.addEventListener('pointermove', handleMove);
    window.addEventListener('pointerup', handleUp);
    return () => {
      window.removeEventListener('pointermove', handleMove);
      window.removeEventListener('pointerup', handleUp);
    };
  });

  return (
    <div
      className="relative flex w-full flex-col justify-between px-[14px] py-[8px] transition-colors duration-100"
      style={{
        height,
        backgroundColor: NocturnTheme.Card,
        borderRadius,
      }}
      onMouseEnter={(e) => {
        e.currentTarget.style.backgroundColor = NocturnTheme.RowHover;
      }}
      onMouseLeave={(e) => {
        e.currentTarget.style.backgroundColor = NocturnTheme.Card;
      }}
    >
      <div className="flex items-start justify-between">
        <FeatureText
          name={item.name}
          description={item.description}
          maxWidth={324}
        />
        <span
          className="font-medium leading-[14px] transition-colors duration-100"
          style={{
            fontSize: NocturnTheme.InputSize,
            color: dragging ? NocturnTheme.Accent : NocturnTheme.TextDim,
          }}
        >
          {formatNumber(item.value, item.increment)}
        </span>
      </div>

      <div
        ref={trackRef}
        onPointerDown={(e) => {
          e.preventDefault();
          setDragging(true);
          updateFromClientX(e.clientX);
        }}
        className="relative flex cursor-pointer items-center select-none"
        style={{ width: trackWidth, height: 16 }}
      >
        <div
          className="relative w-full overflow-hidden"
          style={{
            height: 8,
            backgroundColor: NocturnTheme.SliderTrackBg,
            borderRadius: NocturnTheme.CornerControl,
            border: `1px solid ${NocturnTheme.Stroke}`,
          }}
        >
          {[0.25, 0.5, 0.75].map((frac) => (
            <div
              key={frac}
              className="absolute top-1/2 -translate-x-1/2 -translate-y-1/2"
              style={{
                left: `${frac * 100}%`,
                width: 1,
                height: 4,
                backgroundColor: NocturnTheme.SliderTick,
              }}
            />
          ))}
          <div
            className="h-full transition-colors duration-100"
            style={{
              width: `${alpha * 100}%`,
              backgroundColor: dragging
                ? NocturnTheme.SliderFillActive
                : NocturnTheme.SliderFill,
              borderRadius: NocturnTheme.CornerControl,
            }}
          />
        </div>
        <div
          className="pointer-events-none absolute top-1/2 -translate-x-1/2 -translate-y-1/2 rounded-full transition-all duration-75"
          style={{
            left: thumbInset + alpha * (trackWidth - thumbInset * 2),
            width: dragging ? 14 : 12,
            height: dragging ? 14 : 12,
            backgroundColor: NocturnTheme.SliderKnobBg,
            border: `1px solid ${
              dragging ? NocturnTheme.SliderFillActive : NocturnTheme.SliderFill
            }`,
          }}
        />
      </div>
    </div>
  );
};

const ListRow: React.FC<{
  item: ListItem;
  borderRadius: string;
  onSelect: (val: string) => void;
}> = ({ item, borderRadius, onSelect }) => {
  const [query, setQuery] = useState('');
  const [searchFocused, setSearchFocused] = useState(false);

  const filtered = useMemo(() => {
    const trimmed = query.trim().toLowerCase();
    if (!trimmed) return item.items;
    return item.items.filter((v) => v.toLowerCase().includes(trimmed));
  }, [item.items, query]);

  const listTopY = item.searchable ? 58 : 28;
  const listHeight = Math.max(30, item.height - listTopY - 10);

  return (
    <div
      className="relative w-full px-[14px] py-[8px] transition-colors duration-100"
      style={{
        height: item.height,
        backgroundColor: NocturnTheme.Card,
        borderRadius,
      }}
      onMouseEnter={(e) => {
        e.currentTarget.style.backgroundColor = NocturnTheme.RowHover;
      }}
      onMouseLeave={(e) => {
        e.currentTarget.style.backgroundColor = NocturnTheme.Card;
      }}
    >
      <div
        className="truncate font-medium leading-[14px]"
        style={{
          fontSize: NocturnTheme.TextSize,
          color: NocturnTheme.Text,
        }}
      >
        {item.name}
      </div>

      {item.searchable && (
        <div
          className="mt-[6px] flex items-center gap-[5px] px-[8px] transition-colors duration-100"
          style={{
            height: 24,
            backgroundColor: searchFocused
              ? NocturnTheme.InputFocusBg
              : NocturnTheme.ControlBg,
            borderRadius: NocturnTheme.CornerControl,
            border: `1px solid ${
              searchFocused ? NocturnTheme.StrokeFocus : NocturnTheme.Stroke
            }`,
          }}
        >
          <NocturnIcon
            name="search"
            size={12}
            color={NocturnTheme.TextDim}
            opacity={0.75}
          />
          <input
            type="text"
            value={query}
            onFocus={() => setSearchFocused(true)}
            onBlur={() => setSearchFocused(false)}
            onChange={(e) => setQuery(e.target.value)}
            placeholder="Search..."
            className="w-full bg-transparent text-[11px] outline-none placeholder:text-[#414141]"
            style={{ color: NocturnTheme.Text }}
          />
        </div>
      )}

      <div
        className="nocturn-list-scroll mt-[6px] overflow-y-auto overflow-x-hidden"
        style={{
          height: listHeight,
          backgroundColor: NocturnTheme.DropdownCard,
          borderRadius: NocturnTheme.CornerControl,
          border: `1px solid ${NocturnTheme.DropdownCardStroke}`,
        }}
      >
        {filtered.length === 0 ? (
          <div
            className="flex h-full items-center justify-center text-[11px]"
            style={{ color: NocturnTheme.TextDim, opacity: 0.65 }}
          >
            No results
          </div>
        ) : (
          filtered.map((val, idx) => {
            const selected = item.value === val;
            const isLast = idx === filtered.length - 1;
            return (
              <div key={val}>
                <button
                  type="button"
                  onClick={() => onSelect(val)}
                  className="flex w-full items-center justify-between px-[10px] text-left transition-colors duration-100"
                  style={{
                    height: 26,
                    backgroundColor: selected
                      ? NocturnTheme.ControlBg
                      : NocturnTheme.DropdownCard,
                    color: selected ? NocturnTheme.Text : NocturnTheme.TextDim,
                    fontWeight: selected ? 500 : 400,
                    fontSize: NocturnTheme.InputSize,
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
                  <span className="truncate pr-2">{val}</span>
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
  );
};

const CustomRow: React.FC<{
  item: CustomItem;
  borderRadius: string;
}> = ({ item, borderRadius }) => (
  <div
    className="relative w-full overflow-hidden transition-colors duration-100"
    style={{
      height: item.height,
      backgroundColor: NocturnTheme.Card,
      borderRadius,
    }}
    onMouseEnter={(e) => {
      e.currentTarget.style.backgroundColor = NocturnTheme.RowHover;
    }}
    onMouseLeave={(e) => {
      e.currentTarget.style.backgroundColor = NocturnTheme.Card;
    }}
  >
    {item.children?.map((child, i) => {
      if (child.type === 'Icon') {
        return (
          <div
            key={i}
            className="absolute flex items-center justify-center"
            style={{
              left: child.x,
              top: child.y,
              width: child.width,
              height: child.height,
            }}
          >
            <NocturnIcon
              name={child.icon}
              size={Math.min(child.width, child.height)}
              color={child.color ?? NocturnTheme.TextDim}
              opacity={1 - (child.transparency ?? 0)}
            />
          </div>
        );
      }
      return (
        <div
          key={i}
          className="absolute flex items-center truncate"
          style={{
            left: child.x,
            top: child.y,
            width: child.width,
            height: child.height,
            fontWeight: child.font === 'Medium' ? 500 : 400,
            fontSize: child.textSize ?? NocturnTheme.TextSize,
            color: child.color ?? NocturnTheme.Text,
            opacity: 1 - (child.transparency ?? 0),
          }}
        >
          {child.text}
        </div>
      );
    })}
    {item.rightBadge && (
      <div
        className="absolute right-[14px] top-1/2 -translate-y-1/2 font-medium"
        style={{
          fontSize: 10,
          color: NocturnTheme.TextDim,
          opacity: 0.55,
        }}
      >
        {item.rightBadge}
      </div>
    )}
  </div>
);

const HeaderRow: React.FC<{ item: HeaderItem; borderRadius: string }> = ({
  item,
  borderRadius,
}) => (
  <div
    className="flex w-full items-center px-[14px]"
    style={{
      height: 28,
      backgroundColor: NocturnTheme.Card,
      borderRadius,
    }}
  >
    <span
      className="truncate font-medium"
      style={{
        fontSize: item.textSize ?? NocturnTheme.InputSize,
        color: item.color ?? NocturnTheme.HintHeading,
      }}
    >
      {item.text}
    </span>
  </div>
);

const ParagraphRow: React.FC<{ item: ParagraphItem; borderRadius: string }> = ({
  item,
  borderRadius,
}) => (
  <div
    className="w-full px-[14px] py-[10px]"
    style={{
      minHeight: item.height,
      backgroundColor: NocturnTheme.Card,
      borderRadius,
    }}
  >
    {item.title && (
      <div
        className="mb-[4px] truncate font-medium leading-[15px]"
        style={{
          fontSize: NocturnTheme.TextSize,
          color: NocturnTheme.Text,
        }}
      >
        {item.title}
      </div>
    )}
    <div
      className={item.textWrapped === false ? 'truncate' : 'whitespace-pre-wrap'}
      style={{
        fontSize: item.textSize ?? NocturnTheme.DescSize + 1,
        lineHeight: `${(item.textSize ?? NocturnTheme.DescSize + 1) + 3}px`,
        color: item.color ?? NocturnTheme.TextDim,
        opacity: 0.85,
      }}
    >
      {item.text}
    </div>
  </div>
);

export const ComponentRow: React.FC<ComponentRowProps> = ({
  item,
  cornerRole,
  windowRef,
  activeDropdownId,
  onUpdateItem,
  onOpenDropdown,
  onCloseDropdown,
}) => {
  const triggerRef = useRef<HTMLButtonElement>(null);
  const borderRadius = getCornerRadiusStyle(cornerRole, NocturnTheme.CornerCard);

  switch (item.type) {
    case 'Toggle':
      return (
        <ToggleRow
          item={item}
          borderRadius={borderRadius}
          onChange={(next) => {
            onUpdateItem(item.id, (prev) =>
              prev.type === 'Toggle' ? { ...prev, value: next } : prev
            );
            item.onChange?.(next);
          }}
        />
      );
    case 'Checkbox':
      return (
        <CheckboxRow
          item={item}
          borderRadius={borderRadius}
          onChange={(next) => {
            onUpdateItem(item.id, (prev) =>
              prev.type === 'Checkbox' ? { ...prev, value: next } : prev
            );
            item.onChange?.(next);
          }}
        />
      );
    case 'Button':
      return <ButtonRow item={item} borderRadius={borderRadius} />;
    case 'Input':
      return (
        <InputRow
          item={item}
          borderRadius={borderRadius}
          onChange={(value, enterPressed) => {
            onUpdateItem(item.id, (prev) =>
              prev.type === 'Input' ? { ...prev, value } : prev
            );
            item.onChange?.(value, enterPressed);
          }}
        />
      );
    case 'Slider':
      return (
        <SliderRow
          item={item}
          borderRadius={borderRadius}
          onChange={(value) => {
            onUpdateItem(item.id, (prev) =>
              prev.type === 'Slider' ? { ...prev, value } : prev
            );
            item.onChange?.(value);
          }}
        />
      );
    case 'Dropdown':
    case 'MultiDropdown': {
      const isOpen = activeDropdownId === item.id;
      const height = item.description
        ? NocturnTheme.FeatureDescRowHeight
        : NocturnTheme.FeatureRowHeight;
      const summary =
        item.type === 'Dropdown'
          ? item.value ?? 'None'
          : item.value.length === 0
            ? 'None'
            : `${item.value.length} selected`;

      const handleToggleMenu = () => {
        if (isOpen) {
          onCloseDropdown();
          return;
        }
        const winEl = windowRef.current;
        const btnEl = triggerRef.current;
        if (!winEl || !btnEl) return;
        const winRect = winEl.getBoundingClientRect();
        const btnRect = btnEl.getBoundingClientRect();
        onOpenDropdown(item.id, {
          x: btnRect.left - winRect.left,
          y: btnRect.top - winRect.top,
          width: btnRect.width,
          height: btnRect.height,
        });
      };

      return (
        <div
          className="flex w-full items-center justify-between px-[14px] transition-colors duration-100"
          style={{
            height,
            backgroundColor: NocturnTheme.Card,
            borderRadius,
          }}
          onMouseEnter={(e) => {
            e.currentTarget.style.backgroundColor = NocturnTheme.RowHover;
          }}
          onMouseLeave={(e) => {
            e.currentTarget.style.backgroundColor = NocturnTheme.Card;
          }}
        >
          <FeatureText
            name={item.name}
            description={item.description}
            maxWidth={222}
          />
          <button
            ref={triggerRef}
            type="button"
            onClick={handleToggleMenu}
            className="flex shrink-0 items-center justify-between px-[9px] transition-colors duration-100"
            style={{
              width: 156,
              height: 24,
              backgroundColor: isOpen
                ? NocturnTheme.InputFocusBg
                : NocturnTheme.ControlBg,
              borderRadius: NocturnTheme.CornerControl,
              border: `1px solid ${NocturnTheme.Stroke}`,
            }}
            onMouseEnter={(e) => {
              if (!isOpen) {
                e.currentTarget.style.backgroundColor = NocturnTheme.InputFocusBg;
              }
            }}
            onMouseLeave={(e) => {
              if (!isOpen) {
                e.currentTarget.style.backgroundColor = NocturnTheme.ControlBg;
              }
            }}
          >
            <span
              className="truncate font-medium"
              style={{
                fontSize: NocturnTheme.InputSize,
                color: NocturnTheme.TextDim,
              }}
            >
              {summary}
            </span>
            <NocturnIcon
              name={isOpen ? 'chevronUp' : 'chevronDown'}
              size={12}
              color={NocturnTheme.TextDim}
            />
          </button>
        </div>
      );
    }
    case 'List':
      return (
        <ListRow
          item={item}
          borderRadius={borderRadius}
          onSelect={(val) => {
            onUpdateItem(item.id, (prev) =>
              prev.type === 'List' ? { ...prev, value: val } : prev
            );
            item.onChange?.(val);
          }}
        />
      );
    case 'Custom':
      return <CustomRow item={item} borderRadius={borderRadius} />;
    case 'Divider':
      return (
        <div
          className="flex w-full items-center justify-center"
          style={{
            height: 9,
            backgroundColor: NocturnTheme.Card,
            borderRadius,
          }}
        >
          <div
            style={{
              width: NocturnTheme.LineWidth,
              height: 1,
              backgroundColor: NocturnTheme.Line,
            }}
          />
        </div>
      );
    case 'Header':
      return <HeaderRow item={item} borderRadius={borderRadius} />;
    case 'Paragraph':
      return <ParagraphRow item={item} borderRadius={borderRadius} />;
  }
};
