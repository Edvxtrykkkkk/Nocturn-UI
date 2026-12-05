import React, { useCallback, useEffect, useRef, useState } from 'react';
import { NocturnIcon } from '../nocturn/icons';
import { nocturnNotify } from '../nocturn/notify';
import type { ActiveNotification, NotifyConfig, NotifyType } from '../nocturn/types';

const TYPE_STYLES: Record<NotifyType, { color: string; icon: string }> = {
  Info: {
    color: 'rgb(158, 198, 255)',
    icon: 'info',
  },
  Error: {
    color: 'rgb(255, 82, 82)',
    icon: 'circle-x',
  },
  Success: {
    color: 'rgb(145, 255, 128)',
    icon: 'circle-check',
  },
  Warn: {
    color: 'rgb(255, 225, 117)',
    icon: 'triangle-alert',
  },
};

export const NotifyOverlay: React.FC = () => {
  const [notifications, setNotifications] = useState<ActiveNotification[]>([]);
  const timersRef = useRef<Map<string, number>>(new Map());

  const removeNotification = useCallback((id: string) => {
    const existingTimer = timersRef.current.get(id);
    if (existingTimer) {
      window.clearTimeout(existingTimer);
      timersRef.current.delete(id);
    }
    setNotifications((prev) => prev.filter((n) => n.id !== id));
  }, []);

  const triggerClose = useCallback(
    (id: string, forcedByButton: boolean) => {
      const existingTimer = timersRef.current.get(id);
      if (existingTimer) {
        window.clearTimeout(existingTimer);
        timersRef.current.delete(id);
      }

      setNotifications((prev) =>
        prev.map((n) =>
          n.id === id ? { ...n, closing: true, forcedClose: forcedByButton } : n
        )
      );

      const exitDelay = forcedByButton ? 950 : 600;
      window.setTimeout(() => {
        removeNotification(id);
      }, exitDelay);
    },
    [removeNotification]
  );

  const pushNotification = useCallback(
    (config: NotifyConfig) => {
      const id = `${Date.now()}-${Math.random().toString(36).slice(2, 8)}`;
      const type: NotifyType =
        config.Type && config.Type in TYPE_STYLES ? config.Type : 'Info';
      const duration =
        typeof config.Duration === 'number' && config.Duration > 0
          ? config.Duration
          : 5;

      const entry: ActiveNotification = {
        id,
        title: config.Title || 'Notification Title',
        desc: config.Desc || config.Description || 'Notification Description',
        type,
        duration,
        icon: config.Icon,
        closing: false,
        forcedClose: false,
      };

      setNotifications((prev) => [...prev, entry]);

      const timer = window.setTimeout(() => {
        triggerClose(id, false);
      }, (duration + 0.6) * 1000);
      timersRef.current.set(id, timer);
    },
    [triggerClose]
  );

  useEffect(() => {
    nocturnNotify.setNotify(pushNotification);
    return () => {
      nocturnNotify.setNotify(null);
      timersRef.current.forEach((timer) => window.clearTimeout(timer));
      timersRef.current.clear();
    };
  }, [pushNotification]);

  return (
    <div
      aria-live="polite"
      className="pointer-events-none fixed inset-0 z-50 overflow-hidden"
    >
      {notifications.map((notif, idx) => {
        const preset = TYPE_STYLES[notif.type];
        const bottomOffset = 28 + (notifications.length - 1 - idx) * 72.5;
        const iconName = notif.icon ?? preset.icon;

        return (
          <div
            key={notif.id}
            className="pointer-events-auto fixed right-6 transition-all duration-[600ms] ease-in-out"
            style={{
              bottom: bottomOffset,
              width: 200,
              height: 55,
              transform: notif.closing ? 'translateX(260px)' : 'translateX(0px)',
              opacity: notif.closing && !notif.forcedClose ? 0 : 1,
            }}
          >
            {/* Outer subtle glow */}
            <div
              className="pointer-events-none absolute -inset-4 -z-10 rounded-2xl opacity-45 blur-xl"
              style={{ backgroundColor: '#000000' }}
            />

            {/* TypeEffect left accent bar */}
            <div
              className="absolute -left-[3px] top-0 -z-0 rounded-[8px]"
              style={{
                width: 20,
                height: 55,
                backgroundColor: preset.color,
              }}
            />

            {/* MainFrame */}
            <div
              className="relative h-[55px] w-[200px] overflow-hidden rounded-[8px] bg-black"
              style={{
                boxShadow: '0 6px 20px rgba(0,0,0,0.65)',
              }}
            >
              {/* FrameEffect bottom sheen */}
              <div
                className="pointer-events-none absolute left-0 top-[35px] h-[20px] w-[200px] rounded-[8px]"
                style={{ backgroundColor: 'rgba(255, 255, 255, 0.15)' }}
              >
                <div className="h-[12px] w-[200px] bg-black" />
              </div>

              {/* TypeIcon */}
              <div className="absolute left-[3px] top-[3px] flex h-[15px] w-[15px] items-center justify-center">
                <NocturnIcon name={iconName} size={13} color={preset.color} />
              </div>

              {/* NotificationTitle with gradient */}
              <div
                className="absolute left-[20px] top-0 flex h-[20px] w-[148px] items-center truncate font-semibold"
                style={{
                  fontSize: 13,
                  backgroundImage: `linear-gradient(90deg, ${preset.color} 0%, #ffffff 100%)`,
                  WebkitBackgroundClip: 'text',
                  WebkitTextFillColor: 'transparent',
                }}
              >
                {notif.title}
              </div>

              {/* CloseButton */}
              <button
                type="button"
                aria-label="Dismiss notification"
                onClick={() => triggerClose(notif.id, true)}
                className="absolute left-[170px] top-0 flex h-[20px] w-[20px] items-center justify-center text-[15px] font-bold transition-all duration-500"
                style={{
                  color: notif.forcedClose ? 'rgb(255, 82, 82)' : '#ffffff',
                  transform: notif.forcedClose ? 'rotate(360deg)' : 'rotate(0deg)',
                  opacity: notif.forcedClose ? 0 : 1,
                }}
              >
                ×
              </button>

              {/* NotificationDescription */}
              <div
                className="absolute left-[10px] top-[18px] h-[28px] w-[180px] overflow-hidden text-left leading-[13px]"
                style={{
                  fontSize: 10,
                  color: 'rgba(255, 255, 255, 0.6)',
                }}
              >
                {notif.desc}
              </div>
            </div>

            {/* DurationFrame progress bar */}
            <div
              className="absolute left-[25px] top-[60px] h-[5px] overflow-hidden rounded-full"
              style={{
                width: notif.forcedClose ? 0 : 150,
                backgroundColor: notif.forcedClose
                  ? 'rgb(255, 82, 82)'
                  : 'rgba(255, 255, 255, 0.3)',
                transition: notif.forcedClose
                  ? 'width 0.5s ease-out, background-color 0.5s ease-out'
                  : undefined,
                animation: !notif.forcedClose
                  ? `notify-progress ${notif.duration}s linear 0.6s forwards`
                  : undefined,
              }}
            />
          </div>
        );
      })}
    </div>
  );
};
