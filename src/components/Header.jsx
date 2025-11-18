import React from 'react';
import './Header.css';

const Header = ({ onUploadClick }) => {
  return (
    <header className="app-header">
      <h1 className="app-title">Sales Dashboard</h1>
      <button onClick={onUploadClick} className="upload-button">
        Upload CSV
      </button>
    </header>
  );
};

export default Header;
