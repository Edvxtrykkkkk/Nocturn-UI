import type { NotifyConfig } from './types';

export type NotifyHandler = (config: NotifyConfig) => void;

class NocturnNotifyBridge {
  private handler: NotifyHandler | null = null;
  private defaults: Partial<NotifyConfig> = {
    Title: 'Notification Title',
    Desc: 'Notification Description',
    Type: 'Info',
    Duration: 5,
  };

  setNotify = (arg?: NotifyHandler | Partial<NotifyConfig> | null) => {
    if (typeof arg === 'function') {
      this.handler = arg;
      return this;
    }
    if (arg && typeof arg === 'object') {
      if ('Title' in arg || 'Desc' in arg || 'Description' in arg) {
        this.notify(arg);
        return this;
      }
      this.defaults = { ...this.defaults, ...arg };
      return this;
    }
    if (arg === null) {
      this.handler = null;
    }
    return this;
  };

  notify = (config: NotifyConfig | string) => {
    const normalized: NotifyConfig =
      typeof config === 'string'
        ? { ...this.defaults, Title: config }
        : { ...this.defaults, ...config };
    this.handler?.(normalized);
  };
}

export const nocturnNotify = new NocturnNotifyBridge();
