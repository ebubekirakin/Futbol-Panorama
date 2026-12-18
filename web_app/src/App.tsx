import React from 'react';
import { BrowserRouter as Router, Routes, Route, Navigate } from 'react-router-dom';
import { AuthProvider, useAuth } from './contexts/AuthContext';
import MainLayout from './layouts/MainLayout';
import Home from './pages/Home';
import Login from './pages/auth/Login';
import Signup from './pages/auth/Signup';
import CreateAnalysis from './pages/CreateAnalysis';
import Leaderboard from './pages/Leaderboard';
import AnalysisDetail from './pages/AnalysisDetail';
import Profile from './pages/Profile';

// Auth gerektiren sayfalar için Guard
const PrivateRoute: React.FC<{ children: React.ReactNode }> = ({ children }) => {
  const { user, isLoading } = useAuth();
  if (isLoading) return (
    <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'center', height: '100vh' }}>
      <div className="spinner" />
    </div>
  );
  return user ? <>{children}</> : <Navigate to="/login" replace />;
};

// Giriş yapılmışsa ana sayfaya yönlendir
const PublicRoute: React.FC<{ children: React.ReactNode }> = ({ children }) => {
  const { user, isLoading } = useAuth();
  if (isLoading) return null;
  return user ? <Navigate to="/" replace /> : <>{children}</>;
};

function AppRoutes() {
  return (
    <Routes>
      <Route path="/login" element={<PublicRoute><Login /></PublicRoute>} />
      <Route path="/signup" element={<PublicRoute><Signup /></PublicRoute>} />

      <Route path="/" element={<PrivateRoute><MainLayout /></PrivateRoute>}>
        <Route index element={<Home />} />
        <Route path="create-analysis" element={<CreateAnalysis />} />
        <Route path="leaderboard" element={<Leaderboard />} />
        <Route path="analysis/:id" element={<AnalysisDetail />} />
        <Route path="profile" element={<Profile />} />
      </Route>

      {/* Bilinmeyen rotalar → login */}
      <Route path="*" element={<Navigate to="/login" replace />} />
    </Routes>
  );
}

function App() {
  return (
    <AuthProvider>
      <Router>
        <AppRoutes />
      </Router>
    </AuthProvider>
  );
}

export default App;