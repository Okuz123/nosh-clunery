import React from 'react';
import { createRoot } from 'react-dom/client';
import App from './App.jsx';
import './styles.css';
import './admin-console.css';
import './control-centre-v2.css';
createRoot(document.getElementById('root')).render(<React.StrictMode><App /></React.StrictMode>);
