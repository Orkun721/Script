import { useEffect } from 'react';
import { useUI, type Screen } from './lib/store';
import { closeUI } from './components/ui';
import CookMenu from './screens/CookMenu';
import PackageMenu from './screens/PackageMenu';
import Register from './screens/Register';
import Bill, { respondBill } from './screens/Bill';
import Boss from './screens/Boss';
import Creator from './screens/Creator';

interface NuiMessage {
  action: 'init' | 'open' | 'update' | 'close';
  screen?: Screen;
  data?: any;
}

export default function App() {
  const { visible, screen, openId } = useUI();

  useEffect(() => {
    const onMessage = (e: MessageEvent<NuiMessage>) => {
      const msg = e.data;
      if (!msg || typeof msg !== 'object') return;
      const ui = useUI.getState();
      switch (msg.action) {
        case 'init':
          ui.init(msg.data ?? {});
          break;
        case 'open':
          if (msg.screen) ui.open(msg.screen, msg.data);
          break;
        case 'update':
          if (!msg.screen || msg.screen === ui.screen) ui.update(msg.data);
          break;
        case 'close':
          ui.close();
          break;
      }
    };

    const onKey = (e: KeyboardEvent) => {
      if (e.key !== 'Escape') return;
      const ui = useUI.getState();
      if (!ui.visible) return;
      // Fatura ekranında ESC = reddet
      if (ui.screen === 'bill' && ui.data) return respondBill(ui.data.id, null);
      closeUI();
    };

    window.addEventListener('message', onMessage);
    window.addEventListener('keydown', onKey);
    return () => {
      window.removeEventListener('message', onMessage);
      window.removeEventListener('keydown', onKey);
    };
  }, []);

  if (!visible || !screen) return null;

  return (
    <div key={openId} className="backdrop fixed inset-0 animate-fade">
      {screen === 'cook' && <CookMenu />}
      {screen === 'package' && <PackageMenu />}
      {screen === 'register' && <Register />}
      {screen === 'bill' && <Bill />}
      {screen === 'boss' && <Boss />}
      {screen === 'creator' && <Creator />}
    </div>
  );
}
