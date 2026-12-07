import React from 'react';
import ReactDOM from 'react-dom/client';
import '@fontsource-variable/outfit';
import './index.css';
import App from './App';
import { isBrowser } from './lib/nui';

if (import.meta.env.DEV && isBrowser) {
  import('./dev/mock').then((m) => m.setupMocks());
}

ReactDOM.createRoot(document.getElementById('root')!).render(
  <React.StrictMode>
    <App />
  </React.StrictMode>,
);
