import React, { useCallback, useEffect, useMemo, useRef, useState } from 'react';
import { NocturnIcon } from '../nocturn/icons';
import {
  NocturnTheme,
  getCornerRadiusStyle,
  getCornerRole,
} from '../nocturn/theme';
import type { CustomItem, NocturnItem, NocturnTab } from '../nocturn/types';
import { type DropdownAnchor, DropdownCard } from './DropdownCard';
import { ComponentRow } from './NocturnComponents';

interface NocturnWindowProps {
  title: string;
  tabs: NocturnTab[];
  homeCustomItems?: CustomItem[];
  visible: boolean;
  onToggleVisible: () => void;
  onUpdateItem: (id: string, updater: (prev: NocturnItem) => NocturnItem) => void;
}

export const NocturnWindow: React.FC<NocturnWindowProps> = ({
  title,
  tabs,
  homeCustomItems = [],
  visible,
  onToggleVisible,
  onUpdateItem,
}) => {
  const windowRef = useRef<HTMLDivElement>(null);
  const contentScrollRef = useRef<HTMLDivElement>(null);

  const [history, setHistory] = useState<string[]>(['Home']);
  const currentPage = history[history.length - 1] ?? 'Home';
  const [lastActiveTab, setLastActiveTab] = useState<string | null>(null);

  const [searchQuery, setSearchQuery] = useState('');
  const [searchFocused, setSearchFocused] = useState(false);

  const [activeDropdown, setActiveDropdown] = useState<{
    id: string;
    anchor: DropdownAnchor;
  } | null>(null);

  const [offset, setOffset] = useState<{ x: number; y: number }>({ x: 0, y: 0 });
  const dragStateRef = useRef<{
    dragging: boolean;
    startX: number;
    startY: number;
    origX: number;
    origY: number;
  }>({
    dragging: false,
    startX: 0,
    startY: 0,
    origX: 0,
    origY: 0,
  });

  const touchGestureRef = useRef<{
    startTime: number;
    count: number;
    invalid: boolean;
    startsOutside: boolean;
  }>({
    startTime: 0,
    count: 0,
    invalid: false,
    startsOutside: false,
  });

  const closeDropdown = useCallback(() => {
    setActiveDropdown(null);
  }, []);

  const navigate = useCallback(
    (name: string) => {
      if (name === currentPage) return;
      closeDropdown();
      setHistory((prev) => [...prev, name]);
      if (name !== 'Home') setLastActiveTab(name);
      setSearchQuery('');
      if (contentScrollRef.current) {
        contentScrollRef.current.scrollTop = 0;
      }
    },
    [closeDropdown, currentPage]
  );

  const goBack = useCallback(() => {
    if (history.length <= 1) return;
    closeDropdown();
    const target = history[history.length - 2];
    setHistory((prev) => prev.slice(0, -1));
    if (target !== 'Home') setLastActiveTab(target);
    setSearchQuery('');
    if (contentScrollRef.current) {
      contentScrollRef.current.scrollTop = 0;
    }
  }, [closeDropdown, history]);

  useEffect(() => {
    const handleKeyDown = (e: KeyboardEvent) => {
      if (e.code !== 'ShiftRight') return;
      const activeEl = document.activeElement;
      if (
        activeEl &&
        (activeEl.tagName === 'INPUT' ||
          activeEl.tagName === 'TEXTAREA' ||
          (activeEl as HTMLElement).isContentEditable)
      ) {
        return;
      }
      e.preventDefault();
      closeDropdown();
      onToggleVisible();
    };
    window.addEventListener('keydown', handleKeyDown);
    return () => window.removeEventListener('keydown', handleKeyDown);
  }, [closeDropdown, onToggleVisible]);

  useEffect(() => {
    const handleTouchStart = (e: TouchEvent) => {
      if (e.touches.length === 2) {
        const winRect = windowRef.current?.getBoundingClientRect();
        const outside = Array.from(e.touches).every((t) => {
          if (!winRect) return true;
          return (
            t.clientX < winRect.left ||
            t.clientX > winRect.right ||
            t.clientY < winRect.top ||
            t.clientY > winRect.bottom
          );
        });
        touchGestureRef.current = {
          startTime: performance.now(),
          count: 2,
          invalid: false,
          startsOutside: outside,
        };
      } else if (e.touches.length > 2) {
        touchGestureRef.current.invalid = true;
      }
    };

    const handleTouchEnd = (e: TouchEvent) => {
      const g = touchGestureRef.current;
      if (
        e.touches.length === 0 &&
        g.count === 2 &&
        !g.invalid &&
        performance.now() - g.startTime <= 350
      ) {
        if (!visible || g.startsOutside) {
          onToggleVisible();
        }
        g.count = 0;
      }
    };

    window.addEventListener('touchstart', handleTouchStart, { passive: true });
    window.addEventListener('touchend', handleTouchEnd, { passive: true });
    return () => {
      window.removeEventListener('touchstart', handleTouchStart);
      window.removeEventListener('touchend', handleTouchEnd);
    };
  }, [onToggleVisible, visible]);

  useEffect(() => {
    const handlePointerMove = (e: PointerEvent) => {
      if (!dragStateRef.current.dragging) return;
      const dx = e.clientX - dragStateRef.current.startX;
      const dy = e.clientY - dragStateRef.current.startY;
      const maxX = Math.max(0, (window.innerWidth - NocturnTheme.WindowWidth) / 2);
      const maxY = Math.max(0, (window.innerHeight - NocturnTheme.WindowHeight) / 2);
      const clampedX = Math.min(maxX, Math.max(-maxX, dragStateRef.current.origX + dx));
      const clampedY = Math.min(maxY, Math.max(-maxY, dragStateRef.current.origY + dy));
      setOffset({ x: clampedX, y: clampedY });
    };

    const handlePointerUp = () => {
      dragStateRef.current.dragging = false;
    };

    window.addEventListener('pointermove', handlePointerMove);
    window.addEventListener('pointerup', handlePointerUp);
    return () => {
      window.removeEventListener('pointermove', handlePointerMove);
      window.removeEventListener('pointerup', handlePointerUp);
    };
  }, []);

  const normalizedQuery = searchQuery.trim().toLowerCase();

  const filteredTabs = useMemo(() => {
    if (!normalizedQuery) return tabs;
    return tabs.filter((t) => t.name.toLowerCase().includes(normalizedQuery));
  }, [normalizedQuery, tabs]);

  const filteredHomeCustom = useMemo(() => {
    const baseVisible = homeCustomItems.filter((item) => item.visible);
    if (!normalizedQuery) return baseVisible;
    return baseVisible.filter((item) =>
      item.name.toLowerCase().includes(normalizedQuery)
    );
  }, [homeCustomItems, normalizedQuery]);

  const displayedTabName =
    currentPage !== 'Home' ? currentPage : lastActiveTab ?? tabs[0]?.name ?? '';
  const activeTab = tabs.find((t) => t.name === displayedTabName);

  const openDropdownItem = useMemo(() => {
    if (!activeDropdown || !activeTab) return null;
    for (const sec of activeTab.sections) {
      const found = sec.items.find((i) => i.id === activeDropdown.id);
      if (found && (found.type === 'Dropdown' || found.type === 'MultiDropdown')) {
        return found;
      }
    }
    return null;
  }, [activeDropdown, activeTab]);

  const isHome = currentPage === 'Home';
  const offscreenY = window.innerHeight / 2 + NocturnTheme.WindowHeight / 2 + 40;

  return (
    <div
      ref={windowRef}
      role="dialog"
      aria-label={title}
      aria-hidden={!visible}
      className="fixed left-1/2 top-1/2 select-none overflow-hidden"
      style={{
        width: NocturnTheme.WindowWidth,
        height: NocturnTheme.WindowHeight,
        backgroundColor: NocturnTheme.Background,
        borderRadius: NocturnTheme.CornerWindow,
        boxShadow: '0 4px 24px rgba(0, 0, 0, 0.75), 0 0 0 1px rgba(255, 255, 255, 0.04)',
        transform: visible
          ? `translate(calc(-50% + ${offset.x}px), calc(-50% + ${offset.y}px))`
          : `translate(calc(-50% + ${offset.x}px), calc(-50% + ${offscreenY}px))`,
        opacity: visible ? 1 : 0,
        pointerEvents: visible ? 'auto' : 'none',
        transition: visible
          ? `transform ${NocturnTheme.WindowOpenDurationMs}ms cubic-bezier(0.22, 1, 0.36, 1), opacity ${NocturnTheme.WindowOpenDurationMs}ms ease`
          : `transform ${NocturnTheme.WindowCloseDurationMs}ms cubic-bezier(0.22, 1, 0.36, 1), opacity ${NocturnTheme.WindowCloseDurationMs}ms ease`,
      }}
    >
      <div
        onPointerDown={(e) => {
          if (!visible) return;
          e.preventDefault();
          dragStateRef.current = {
            dragging: true,
            startX: e.clientX,
            startY: e.clientY,
            origX: offset.x,
            origY: offset.y,
          };
        }}
        className="relative z-10 flex w-full cursor-grab items-center justify-center active:cursor-grabbing"
        style={{
          height: NocturnTheme.TrackHeight,
          backgroundColor: NocturnTheme.Track,
          borderTopLeftRadius: NocturnTheme.CornerTrack,
          borderTopRightRadius: NocturnTheme.CornerTrack,
        }}
      >
        <div
          style={{
            width: 45,
            height: 4,
            borderRadius: NocturnTheme.CornerDrag,
            backgroundColor: NocturnTheme.Handle,
          }}
        />
      </div>

      <div
        className="relative overflow-hidden"
        style={{
          width: NocturnTheme.WindowWidth,
          height: NocturnTheme.PageHeight,
        }}
      >
        <div
          className="absolute left-0 top-0"
          style={{
            width: NocturnTheme.WindowWidth,
            height: NocturnTheme.PageHeight,
            transform: isHome
              ? 'translateX(0px)'
              : `translateX(-${NocturnTheme.WindowWidth}px)`,
            transition: `transform ${NocturnTheme.NavHomeDurationMs}ms cubic-bezier(0.22, 1, 0.36, 1)`,
            pointerEvents: isHome ? 'auto' : 'none',
          }}
        >
          <div
            className="absolute font-normal leading-[14px]"
            style={{
              left: 12,
              top: 10,
              fontSize: NocturnTheme.TitleSize,
              color: NocturnTheme.Text,
            }}
          >
            {title}
          </div>

          <div
            className="nocturn-scroll-hidden absolute left-0 flex flex-col gap-[5px] overflow-y-auto px-[10px] pb-[50px]"
            style={{
              top: 38,
              width: NocturnTheme.WindowWidth,
              height: 266,
            }}
          >
            {filteredHomeCustom.length > 0 && (
              <div
                className="w-full overflow-hidden"
                style={{
                  width: NocturnTheme.CardWidth,
                  backgroundColor: NocturnTheme.Card,
                  borderRadius: NocturnTheme.CornerCard,
                }}
              >
                {filteredHomeCustom.map((item, idx) => (
                  <React.Fragment key={item.id}>
                    <ComponentRow
                      item={item}
                      cornerRole={getCornerRole(idx, filteredHomeCustom.length)}
                      windowRef={windowRef}
                      activeDropdownId={activeDropdown?.id ?? null}
                      onUpdateItem={onUpdateItem}
                      onOpenDropdown={(id, anchor) => setActiveDropdown({ id, anchor })}
                      onCloseDropdown={closeDropdown}
                    />
                    {idx < filteredHomeCustom.length - 1 && (
                      <div
                        className="mx-[10px]"
                        style={{
                          width: NocturnTheme.LineWidth,
                          height: 1,
                          backgroundColor: NocturnTheme.Line,
                        }}
                      />
                    )}
                  </React.Fragment>
                ))}
              </div>
            )}

            {filteredTabs.length > 0 && (
              <div
                className="w-full overflow-hidden"
                style={{
                  width: NocturnTheme.CardWidth,
                  backgroundColor: NocturnTheme.Card,
                  borderRadius: NocturnTheme.CornerCard,
                }}
              >
                {filteredTabs.map((tab, idx) => {
                  const role = getCornerRole(idx, filteredTabs.length);
                  const radius = getCornerRadiusStyle(role, NocturnTheme.CornerCard);
                  return (
                    <React.Fragment key={tab.name}>
                      <button
                        type="button"
                        onClick={() => navigate(tab.name)}
                        className="flex w-full items-center justify-between px-[14px] text-left transition-colors duration-100"
                        style={{
                          height: NocturnTheme.RowHeight,
                          backgroundColor: NocturnTheme.Card,
                          borderRadius: radius,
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
                        <div className="flex items-center gap-[8px] overflow-hidden">
                          <NocturnIcon
                            name={tab.icon ?? 'component'}
                            size={14}
                            color={NocturnTheme.TextDim}
                            opacity={0.9}
                          />
                          <span
                            className="truncate font-medium"
                            style={{
                              fontSize: NocturnTheme.TextSize,
                              color: NocturnTheme.Text,
                            }}
                          >
                            {tab.name}
                          </span>
                        </div>
                        <NocturnIcon
                          name="chevronRight"
                          size={14}
                          color={NocturnTheme.TextDim}
                          opacity={0.85}
                        />
                      </button>
                      {idx < filteredTabs.length - 1 && (
                        <div
                          className="mx-[10px]"
                          style={{
                            width: NocturnTheme.LineWidth,
                            height: 1,
                            backgroundColor: NocturnTheme.Line,
                          }}
                        />
                      )}
                    </React.Fragment>
                  );
                })}
              </div>
            )}
          </div>
        </div>

        <div
          className="absolute left-0 top-0"
          style={{
            width: NocturnTheme.WindowWidth,
            height: NocturnTheme.PageHeight,
            transform: isHome
              ? `translateX(${NocturnTheme.WindowWidth}px)`
              : 'translateX(0px)',
            transition: `transform ${NocturnTheme.NavHomeDurationMs}ms cubic-bezier(0.22, 1, 0.36, 1)`,
            pointerEvents: isHome ? 'none' : 'auto',
          }}
        >
          <button
            type="button"
            aria-label="Back"
            onClick={goBack}
            className="absolute flex items-center justify-center transition-colors duration-100"
            style={{
              left: 10,
              top: 10,
              width: 24,
              height: 24,
              backgroundColor: NocturnTheme.Card,
              borderRadius: NocturnTheme.CornerBack,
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
            <NocturnIcon name="chevronLeft" size={12} color={NocturnTheme.Text} />
          </button>

          <div
            className="absolute flex items-center font-normal"
            style={{
              left: 42,
              top: 10,
              height: 24,
              fontSize: NocturnTheme.TitleSize,
              color: NocturnTheme.Text,
            }}
          >
            {activeTab?.name ?? ''}
          </div>

          <div
            ref={contentScrollRef}
            onScroll={closeDropdown}
            className="nocturn-scroll-hidden absolute left-0 flex flex-col gap-[5px] overflow-y-auto px-[10px] pb-[54px]"
            style={{
              top: 44,
              width: NocturnTheme.WindowWidth,
              height: 260,
            }}
          >
            {activeTab?.sections.map((section) => {
              const visibleItems = section.items.filter((item) => {
                if (!item.visible) return false;
                if (!normalizedQuery) return true;
                return item.name.toLowerCase().includes(normalizedQuery);
              });

              if (visibleItems.length === 0) return null;

              return (
                <div
                  key={section.id}
                  className="flex flex-col gap-[4px]"
                  style={{ width: NocturnTheme.CardWidth }}
                >
                  {section.title && (
                    <div
                      className="flex items-center font-medium"
                      style={{
                        height: 16,
                        fontSize: NocturnTheme.InputSize,
                        color: NocturnTheme.HintHeading,
                      }}
                    >
                      {section.title}
                    </div>
                  )}
                  <div
                    className="w-full overflow-hidden"
                    style={{
                      width: NocturnTheme.CardWidth,
                      backgroundColor: NocturnTheme.Card,
                      borderRadius: NocturnTheme.CornerCard,
                    }}
                  >
                    {visibleItems.map((item, idx) => {
                      const nextItem = visibleItems[idx + 1];
                      const showSeparator =
                        idx < visibleItems.length - 1 &&
                        item.type !== 'Divider' &&
                        nextItem?.type !== 'Divider';

                      return (
                        <React.Fragment key={item.id}>
                          <ComponentRow
                            item={item}
                            cornerRole={getCornerRole(idx, visibleItems.length)}
                            windowRef={windowRef}
                            activeDropdownId={activeDropdown?.id ?? null}
                            onUpdateItem={onUpdateItem}
                            onOpenDropdown={(id, anchor) =>
                              setActiveDropdown({ id, anchor })
                            }
                            onCloseDropdown={closeDropdown}
                          />
                          {showSeparator && (
                            <div
                              className="mx-[10px]"
                              style={{
                                width: NocturnTheme.LineWidth,
                                height: 1,
                                backgroundColor: NocturnTheme.Line,
                              }}
                            />
                          )}
                        </React.Fragment>
                      );
                    })}
                  </div>
                </div>
              );
            })}
          </div>
        </div>
      </div>

      <div
        className="pointer-events-none absolute bottom-0 left-0 z-10 flex items-end justify-center pb-[10px]"
        style={{
          width: NocturnTheme.WindowWidth,
          height: NocturnTheme.BottombarHeight,
          background:
            'linear-gradient(180deg, rgba(0, 0, 0, 0) 0%, rgba(0, 0, 0, 0.65) 42%, rgba(0, 0, 0, 1) 100%)',
          borderBottomLeftRadius: NocturnTheme.CornerWindow,
          borderBottomRightRadius: NocturnTheme.CornerWindow,
        }}
      >
        <div
          className="pointer-events-auto relative flex items-center transition-colors duration-100"
          style={{
            width: 260,
            height: 24,
            backgroundColor: searchFocused
              ? NocturnTheme.InputFocusBg
              : NocturnTheme.SearchBox,
            borderRadius: NocturnTheme.CornerSearch,
            border: `1px solid ${
              searchFocused ? NocturnTheme.StrokeFocus : NocturnTheme.Stroke
            }`,
            boxShadow: '0 4px 12px rgba(0, 0, 0, 0.5)',
          }}
        >
          <div className="pointer-events-none absolute left-[6px] flex items-center">
            <NocturnIcon
              name="search"
              size={14}
              color={NocturnTheme.Text}
              opacity={0.5}
            />
          </div>
          <input
            type="text"
            value={searchQuery}
            onFocus={() => setSearchFocused(true)}
            onBlur={() => setSearchFocused(false)}
            onChange={(e) => {
              closeDropdown();
              setSearchQuery(e.target.value);
            }}
            placeholder="Enter search...."
            className="h-full w-full bg-transparent pl-[24px] pr-[10px] font-medium outline-none placeholder:text-[#414141]"
            style={{
              fontSize: NocturnTheme.SearchSize,
              color: NocturnTheme.TextDim,
            }}
          />
        </div>
      </div>

      {openDropdownItem && (
        <DropdownCard
          isOpen={Boolean(activeDropdown)}
          anchor={activeDropdown?.anchor ?? null}
          options={openDropdownItem.options}
          multi={openDropdownItem.type === 'MultiDropdown'}
          selectedSingle={
            openDropdownItem.type === 'Dropdown' ? openDropdownItem.value : null
          }
          selectedMulti={
            openDropdownItem.type === 'MultiDropdown' ? openDropdownItem.value : []
          }
          onSelectSingle={(val) => {
            if (openDropdownItem.type !== 'Dropdown') return;
            onUpdateItem(openDropdownItem.id, (prev) =>
              prev.type === 'Dropdown' ? { ...prev, value: val } : prev
            );
            openDropdownItem.onChange?.(val);
          }}
          onToggleMulti={(val) => {
            if (openDropdownItem.type !== 'MultiDropdown') return;
            const exists = openDropdownItem.value.includes(val);
            const nextValues = openDropdownItem.options.filter((opt) =>
              opt === val ? !exists : openDropdownItem.value.includes(opt)
            );
            onUpdateItem(openDropdownItem.id, (prev) =>
              prev.type === 'MultiDropdown' ? { ...prev, value: nextValues } : prev
            );
            openDropdownItem.onChange?.(nextValues);
          }}
          onClose={closeDropdown}
        />
      )}
    </div>
  );
};
