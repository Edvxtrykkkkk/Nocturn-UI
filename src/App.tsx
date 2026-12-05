import { useCallback, useState } from 'react';
import { NocturnWindow } from './components/NocturnWindow';
import { NotifyOverlay } from './components/NotifyOverlay';
import {
  INITIAL_HOME_CUSTOM_ITEMS,
  createInitialTabs,
} from './nocturn/demoConfig';
import { NocturnTheme } from './nocturn/theme';
import type { NocturnItem, NocturnTab } from './nocturn/types';

export function App() {
  const [destroyed, setDestroyed] = useState(false);
  const [visible, setVisible] = useState(true);
  const [tabs, setTabs] = useState<NocturnTab[]>(() =>
    createInitialTabs({
      onDestroyWindow: () => setDestroyed(true),
    })
  );

  const resetWindow = useCallback(() => {
    setTabs(
      createInitialTabs({
        onDestroyWindow: () => setDestroyed(true),
      })
    );
    setDestroyed(false);
    setVisible(true);
  }, []);

  const handleUpdateItem = useCallback(
    (id: string, updater: (prev: NocturnItem) => NocturnItem) => {
      setTabs((prevTabs) =>
        prevTabs.map((tab) => ({
          ...tab,
          sections: tab.sections.map((section) => ({
            ...section,
            items: section.items.map((item) =>
              item.id === id ? updater(item) : item
            ),
          })),
        }))
      );
    },
    []
  );

  return (
    <main className="relative flex h-screen w-screen items-center justify-center overflow-hidden bg-[#050506]">
      {!destroyed ? (
        <NocturnWindow
          title={NocturnTheme.DefaultTitle}
          tabs={tabs}
          homeCustomItems={INITIAL_HOME_CUSTOM_ITEMS}
          visible={visible}
          onToggleVisible={() => setVisible((v) => !v)}
          onUpdateItem={handleUpdateItem}
        />
      ) : (
        <button
          type="button"
          onClick={resetWindow}
          className="rounded-lg border border-[#202024] bg-[#0e0e0e] px-4 py-2 text-xs font-medium text-[#d4d4d4] transition-colors hover:bg-[#181818] hover:text-white"
        >
          Recreate Nocturn Window
        </button>
      )}

      {!destroyed && !visible && (
        <button
          type="button"
          onClick={() => setVisible(true)}
          className="rounded-lg border border-[#202024] bg-[#0e0e0e] px-3.5 py-2 text-xs font-medium text-[#d4d4d4] transition-colors hover:bg-[#181818] hover:text-white"
        >
          Show Nocturn (RightShift)
        </button>
      )}

      <NotifyOverlay />
    </main>
  );
}

export default App;
