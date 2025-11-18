import React, { useState } from 'react';
import { BrowserRouter as Router, Routes, Route } from 'react-router-dom';
import Home from './pages/Home';
import Header from './components/Header';
import CsvUploadModal from './components/CsvUploadModal';

function App() {
  const [isModalOpen, setIsModalOpen] = useState(false);

  return (
    <Router>
      <Header onUploadClick={() => setIsModalOpen(true)} />
      <main>
        <Routes>
          <Route path="/" element={<Home />} />
        </Routes>
      </main>
      <CsvUploadModal isOpen={isModalOpen} onClose={() => setIsModalOpen(false)} />
    </Router>
  );
}

export default App;
